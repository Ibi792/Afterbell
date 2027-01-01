--!strict
-- Data-driven conversations. Dialogue files live in Data/Dialogue/ and are plain tables (see JunoIntro).
-- Pure logic: the server runs a conversation with begin / choose / continue and applies the gains
-- they return. validate() is used by the Lune tests to catch broken links before they ship.
--
-- How a conversation works:
--   A node has a speaker and 1 to 4 lines. It then either shows 2 or 3 options, moves on to `next`,
--   or (no options and no next) ends the conversation.
--   Options and nodes can have effects: stat points, Bond points, and flags to set.
--   Options can be hidden unless a flag is set (ifFlag) or not set (ifNotFlag).
--   A node with `ifFlag` only plays when that flag is set (`ifNotFlag`: only when it isn't); otherwise the
--   talk passes straight on to its `next` (so a scene can have lines only some players see, like Saturday
--   night's shouts).
--   `starts` lets a dialogue open differently, e.g. a short "hey again" once you've met someone.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

local Dialogue = {}

Dialogue.MAX_LINE_LENGTH = 140 -- fits a phone speech box without scrolling
Dialogue.MAX_OPTION_LENGTH = 60 -- fits one big button
Dialogue.MAX_LINES = 4
Dialogue.MIN_OPTIONS = 2
Dialogue.MAX_OPTIONS = 3
Dialogue.MOODS = { normal = true, smirk = true, worried = true, shocked = true } -- portrait faces (Data/Portraits)

export type Flags = { [string]: boolean }

export type Effects = {
	stats: { [string]: number }?,
	bond: { [string]: number }?,
	setFlags: { string }?,
}

export type Option = {
	text: string,
	next: string?, -- nil = the conversation ends after this choice
	silly: boolean?,
	effects: Effects?,
	ifFlag: string?,
	ifNotFlag: string?,
}

export type Node = {
	speaker: string,
	mood: string?, -- the speaker's face for this node (Dialogue.MOODS); default "normal"
	lines: { string },
	options: { Option }?,
	next: string?,
	effects: Effects?, -- applied when the node is reached
	ifFlag: string?, -- only plays when this flag is set; skipped (straight to `next`) otherwise
	ifNotFlag: string?, -- only plays when this flag is NOT set; skipped otherwise
}

export type StartRule = {
	ifFlag: string,
	node: string,
}

export type Def = {
	id: string,
	title: string,
	cast: { string }, -- every speaker id used in this file
	start: string,
	starts: { StartRule }?, -- checked in order before `start`
	nodes: { [string]: Node },
}

export type Session = {
	dialogueId: string,
	node: string,
	done: boolean,
}

-- What one step produced. The server applies stats and bond, and keeps the new flags.
export type Step = {
	session: Session,
	flags: Flags,
	stats: { [string]: number },
	bond: { [string]: number },
}

export type VisibleOption = {
	index: number, -- position in the node's options list (stable, even if others are hidden)
	text: string,
	silly: boolean?, -- the UI marks the silly one
}

export type View = {
	dialogueId: string,
	speaker: string,
	mood: string, -- the speaker's face (Dialogue.MOODS)
	lines: { string },
	options: { VisibleOption }, -- empty = tap to continue (or to close, if isLast)
	isLast: boolean,
}

local FLAG_PATTERN = "^[%w_]+$"

local function hasFlag(flags: Flags, name: string?): boolean
	return name ~= nil and flags[name] == true
end

function Dialogue.isOptionVisible(option: Option, flags: Flags): boolean
	if option.ifFlag and not hasFlag(flags, option.ifFlag) then
		return false
	end
	if option.ifNotFlag and hasFlag(flags, option.ifNotFlag) then
		return false
	end
	return true
end

function Dialogue.visibleOptions(node: Node, flags: Flags): { VisibleOption }
	local result = {}
	for i, option in node.options or {} do
		if Dialogue.isOptionVisible(option, flags) then
			table.insert(result, { index = i, text = option.text, silly = option.silly == true })
		end
	end
	return result
end

local function newStep(session: Session, flags: Flags): Step
	return { session = session, flags = table.clone(flags), stats = {}, bond = {} }
end

local function addEffects(step: Step, effects: Effects?)
	if effects == nil then
		return
	end
	for stat, points in effects.stats or {} do
		step.stats[stat] = (step.stats[stat] or 0) + points
	end
	for who, points in effects.bond or {} do
		step.bond[who] = (step.bond[who] or 0) + points
	end
	for _, flag in effects.setFlags or {} do
		step.flags[flag] = true
	end
end

-- The node the talk really lands on: nodes whose `ifFlag` isn't set pass straight on to their `next`.
-- validate() makes sure every such node has a `next`; the cap is only a guard against broken data.
local function landing(def: Def, flags: Flags, nodeId: string): string
	local id = nodeId
	for _ = 1, 100 do
		local node = def.nodes[id]
		local skip = (node ~= nil and node.next ~= nil)
			and (
				(node.ifFlag ~= nil and not hasFlag(flags, node.ifFlag))
				or (node.ifNotFlag ~= nil and hasFlag(flags, node.ifNotFlag))
			)
		if not skip then
			return id
		end
		id = (node :: Node).next :: string
	end
	return id
end

local function enter(def: Def, step: Step, nodeId: string)
	nodeId = landing(def, step.flags, nodeId)
	step.session = { dialogueId = def.id, node = nodeId, done = false }
	addEffects(step, def.nodes[nodeId].effects)
end

local function finish(step: Step)
	step.session = { dialogueId = step.session.dialogueId, node = step.session.node, done = true }
end

-- Picks the opening node for these flags.
function Dialogue.startNode(def: Def, flags: Flags): string
	for _, rule in def.starts or {} do
		if hasFlag(flags, rule.ifFlag) then
			return rule.node
		end
	end
	return def.start
end

function Dialogue.begin(def: Def, flags: Flags): Step
	local step = newStep({ dialogueId = def.id, node = def.start, done = false }, flags)
	enter(def, step, Dialogue.startNode(def, flags))
	return step
end

-- Player picked option `index` (the stable index from View.options). Returns nil + reason if not allowed.
function Dialogue.choose(def: Def, session: Session, flags: Flags, index: any): (Step?, string?)
	if session.done then
		return nil, "Conversation is over"
	end
	local node = def.nodes[session.node]
	if node == nil or node.options == nil then
		return nil, "No options here"
	end
	if type(index) ~= "number" or index ~= math.floor(index) then
		return nil, "Bad option"
	end
	local option = node.options[index]
	if option == nil or not Dialogue.isOptionVisible(option, flags) then
		return nil, "Option not available"
	end
	local step = newStep(session, flags)
	addEffects(step, option.effects)
	if option.next then
		enter(def, step, option.next)
	else
		finish(step)
	end
	return step, nil
end

-- Player tapped through a node with no options. Moves to `next`, or ends the conversation.
function Dialogue.continue(def: Def, session: Session, flags: Flags): (Step?, string?)
	if session.done then
		return nil, "Conversation is over"
	end
	local node = def.nodes[session.node]
	if node == nil then
		return nil, "Unknown node"
	end
	if node.options ~= nil then
		return nil, "Pick an option"
	end
	local step = newStep(session, flags)
	if node.next then
		enter(def, step, node.next)
	else
		finish(step)
	end
	return step, nil
end

function Dialogue.view(def: Def, session: Session, flags: Flags): View
	local node = def.nodes[session.node]
	return {
		dialogueId = def.id,
		speaker = node.speaker,
		mood = node.mood or "normal",
		lines = table.clone(node.lines),
		options = Dialogue.visibleOptions(node, flags),
		isLast = node.options == nil and node.next == nil,
	}
end

-- Cleans saved flags: only string keys set to true survive.
function Dialogue.flagsFromSave(saved: any): Flags
	local flags: Flags = {}
	if type(saved) == "table" then
		for name, value in saved do
			if type(name) == "string" and string.match(name, FLAG_PATTERN) and value == true then
				flags[name] = true
			end
		end
	end
	return flags
end

-- Share of options marked silly (design target: about 1 in 4).
function Dialogue.sillyShare(def: Def): number
	local total, silly = 0, 0
	for _, node in def.nodes do
		for _, option in node.options or {} do
			total += 1
			if option.silly then
				silly += 1
			end
		end
	end
	return if total == 0 then 0 else silly / total
end

-- Checks a dialogue file. `bondTargets` is the set of ids that can receive Bond points (the classmates).
-- Returns a list of problems; empty means the file is good.
function Dialogue.validate(def: any, bondTargets: { [string]: any }): { string }
	local problems: { string } = {}
	local function problem(fmt: string, ...: any)
		table.insert(problems, string.format("%s: " .. fmt, tostring(def and def.id), ...))
	end

	if type(def) ~= "table" then
		return { "dialogue is not a table" }
	end
	if type(def.id) ~= "string" or def.id == "" then
		problem("missing id")
	end
	if type(def.title) ~= "string" or def.title == "" then
		problem("missing title")
	end
	if type(def.nodes) ~= "table" then
		problem("missing nodes")
		return problems
	end

	local cast: { [string]: boolean } = {}
	for _, who in def.cast or {} do
		cast[who] = true
	end
	if next(cast) == nil then
		problem("cast is empty")
	end

	local function checkLink(target: any, where: string)
		if target ~= nil and (type(target) ~= "string" or def.nodes[target] == nil) then
			problem("%s points to missing node '%s'", where, tostring(target))
		end
	end

	local function checkFlag(name: any, where: string)
		if name ~= nil and (type(name) ~= "string" or not string.match(name, FLAG_PATTERN)) then
			problem("%s has a bad flag name '%s'", where, tostring(name))
		end
	end

	local function checkPoints(points: any, where: string)
		if type(points) ~= "number" or points <= 0 or points ~= math.floor(points) then
			problem("%s needs a whole number above 0", where)
		end
	end

	local function checkEffects(effects: any, where: string)
		if effects == nil then
			return
		end
		for stat, points in effects.stats or {} do
			if not Stats.isValid(stat) then
				problem("%s gives unknown stat '%s'", where, tostring(stat))
			end
			checkPoints(points, where .. " stat " .. tostring(stat))
		end
		for who, points in effects.bond or {} do
			if bondTargets[who] == nil then
				problem("%s gives Bond to unknown classmate '%s'", where, tostring(who))
			end
			checkPoints(points, where .. " bond " .. tostring(who))
		end
		for _, flag in effects.setFlags or {} do
			checkFlag(flag, where)
		end
	end

	checkLink(def.start, "start")
	if def.start == nil then
		problem("missing start")
	end
	for i, rule in def.starts or {} do
		checkLink(rule.node, "starts[" .. i .. "]")
		checkFlag(rule.ifFlag, "starts[" .. i .. "]")
		if rule.ifFlag == nil then
			problem("starts[%d] needs an ifFlag", i)
		end
	end

	for nodeId, node in def.nodes do
		local where = "node '" .. tostring(nodeId) .. "'"
		if node.mood ~= nil and not Dialogue.MOODS[node.mood] then
			problem("%s has unknown mood '%s'", where, tostring(node.mood))
		end
		if not cast[node.speaker] then
			problem("%s speaker '%s' is not in the cast", where, tostring(node.speaker))
		end
		if type(node.lines) ~= "table" or #node.lines < 1 or #node.lines > Dialogue.MAX_LINES then
			problem("%s needs 1 to %d lines", where, Dialogue.MAX_LINES)
		else
			for i, line in node.lines do
				if type(line) ~= "string" or line == "" then
					problem("%s line %d is empty", where, i)
				elseif #line > Dialogue.MAX_LINE_LENGTH then
					problem("%s line %d is too long for a phone (%d chars)", where, i, #line)
				end
			end
		end
		checkEffects(node.effects, where)
		checkLink(node.next, where .. " next")
		checkFlag(node.ifFlag, where)
		checkFlag(node.ifNotFlag, where)
		if (node.ifFlag ~= nil or node.ifNotFlag ~= nil) and (node.next == nil or node.options ~= nil) then
			problem("%s can be skipped, so it needs a next (and no options) to skip to", where)
		end

		if node.options ~= nil then
			if node.next ~= nil then
				problem("%s has both options and next", where)
			end
			local count = #node.options
			if count < Dialogue.MIN_OPTIONS or count > Dialogue.MAX_OPTIONS then
				problem(
					"%s needs %d to %d options, has %d",
					where,
					Dialogue.MIN_OPTIONS,
					Dialogue.MAX_OPTIONS,
					count
				)
			end
			local alwaysShown = 0
			for i, option in node.options do
				local owhere = where .. " option " .. i
				if type(option.text) ~= "string" or option.text == "" then
					problem("%s has no text", owhere)
				elseif #option.text > Dialogue.MAX_OPTION_LENGTH then
					problem("%s text is too long for a button (%d chars)", owhere, #option.text)
				end
				checkLink(option.next, owhere)
				checkFlag(option.ifFlag, owhere)
				checkFlag(option.ifNotFlag, owhere)
				checkEffects(option.effects, owhere)
				if option.ifFlag == nil and option.ifNotFlag == nil then
					alwaysShown += 1
				end
			end
			if alwaysShown == 0 then
				problem("%s has no option that is always shown, so a player could get stuck", where)
			end
		end
	end

	if #problems > 0 then
		return problems -- reachability checks need working links
	end

	-- Every node must be reachable from an opening node.
	local reached: { [string]: boolean } = {}
	local queue = { def.start }
	for _, rule in def.starts or {} do
		table.insert(queue, rule.node)
	end
	while #queue > 0 do
		local id = table.remove(queue) :: string
		if not reached[id] then
			reached[id] = true
			local node = def.nodes[id]
			if node.next then
				table.insert(queue, node.next)
			end
			for _, option in node.options or {} do
				if option.next then
					table.insert(queue, option.next)
				end
			end
		end
	end
	for nodeId in def.nodes do
		if not reached[nodeId] then
			problem("node '%s' can never be reached", nodeId)
		end
	end

	-- Every node must be able to reach an ending (no loops you can't leave).
	local canEnd: { [string]: boolean } = {}
	local changed = true
	while changed do
		changed = false
		for nodeId, node in def.nodes do
			if not canEnd[nodeId] then
				local ends = false
				if node.options == nil then
					ends = node.next == nil or canEnd[node.next] == true
				else
					for _, option in node.options do
						if option.next == nil or canEnd[option.next] then
							ends = true
						end
					end
				end
				if ends then
					canEnd[nodeId] = true
					changed = true
				end
			end
		end
	end
	for nodeId in def.nodes do
		if not canEnd[nodeId] then
			problem("node '%s' can never reach an ending", nodeId)
		end
	end

	return problems
end

return Dialogue
