--!strict
-- The Echoes the main character holds (Swap). Only the player collects Echoes; classmates keep their one.
-- Each Echo keeps its own level and XP. Pure logic: state goes in, new state comes out.
--
-- XP split (Isaac's proposed default, easy to change): the Echo in use gets the full XP, the others get
-- BENCH_SHARE of it so they don't fall too far behind. A new Echo joins at its enemy's level.

-- selene: allow(incorrect_standard_library_use)
local Levels = if script then require(script.Parent.Levels) else require("./Levels")

local OwnedEchoes = {}

OwnedEchoes.BENCH_SHARE = 0.5
-- Worlds that were playable before their boss had an Echo. Saves from back then get the sure ask next win.
OwnedEchoes.LATE_BOSS_ECHOES = { ["3"] = true }

export type State = {
	active: string, -- the Echo in use
	order: { string }, -- every owned id, in the order they joined (the starter first)
	levels: { [string]: Levels.State },
	-- Worlds whose boss this player has beaten, keyed by world number as a string ("1") so the save
	-- stays a plain JSON object.
	bossClears: { [string]: boolean },
	-- Worlds whose boss has had its sure ask (EchoJoin.roll), same keys. Usually set with the first clear,
	-- but a boss beaten before its Echo existed still owes one (see LATE_BOSS_ECHOES).
	bossAsks: { [string]: boolean },
}

function OwnedEchoes.new(starter: string, level: Levels.State?): State
	return {
		active = starter,
		order = { starter },
		levels = { [starter] = if level then table.clone(level) else Levels.new() },
		bossClears = {},
		bossAsks = {},
	}
end

function OwnedEchoes.has(state: State, id: string): boolean
	return state.levels[id] ~= nil
end

function OwnedEchoes.count(state: State): number
	return #state.order
end

function OwnedEchoes.levelOf(state: State, id: string): Levels.State?
	return state.levels[id]
end

function OwnedEchoes.activeLevel(state: State): Levels.State
	return state.levels[state.active]
end

local function copy(state: State): State
	local levels = {}
	for id, lv in state.levels do
		levels[id] = table.clone(lv)
	end
	return {
		active = state.active,
		order = table.clone(state.order),
		levels = levels,
		bossClears = table.clone(state.bossClears),
		bossAsks = table.clone(state.bossAsks),
	}
end

-- True if this player has beaten the boss of `world` before.
function OwnedEchoes.hasClearedBoss(state: State, world: number): boolean
	return state.bossClears[tostring(world)] == true
end

-- Call after a won fight with the Data/Enemies ids beaten. Marks the worlds of any bosses in it.
-- Returns whether this was the first clear of one of those bosses, and whether a boss owes its sure ask
-- (pass that one to EchoJoin.roll).
function OwnedEchoes.recordWin(
	state: State,
	defeated: { string },
	enemies: { [string]: any }
): (State, boolean, boolean)
	local new = copy(state)
	local first, ask = false, false
	for _, enemyId in defeated do
		local def = enemies[enemyId]
		if def and def.boss and type(def.world) == "number" then
			local key = tostring(def.world)
			if not new.bossClears[key] then
				new.bossClears[key] = true
				first = true
			end
			if not new.bossAsks[key] then
				new.bossAsks[key] = true
				ask = true
			end
		end
	end
	return new, first, ask
end

-- Adds a won Echo at `level` (its enemy's level). Returns false if it's already owned or unknown.
function OwnedEchoes.add(state: State, echoes: { [string]: any }, id: string, level: number): (State, boolean)
	if OwnedEchoes.has(state, id) or echoes[id] == nil then
		return state, false
	end
	local new = copy(state)
	table.insert(new.order, id)
	new.levels[id] = Levels.fromSave({ level = level, xp = 0 })
	return new, true
end

-- Switches the Echo in use. Only to one you own.
function OwnedEchoes.setActive(state: State, id: any): (State, boolean)
	if type(id) ~= "string" or not OwnedEchoes.has(state, id) then
		return state, false
	end
	local new = copy(state)
	new.active = id
	return new, true
end

-- XP from a won fight. Returns each Echo's gain so the Victory screen can show level-ups.
function OwnedEchoes.addXp(state: State, amount: number): (State, { [string]: Levels.Gain })
	local new = copy(state)
	local gains = {}
	local full = if type(amount) == "number" and amount == amount then math.max(0, math.floor(amount)) else 0
	for _, id in new.order do
		local share = if id == new.active then full else math.floor(full * OwnedEchoes.BENCH_SHARE)
		local lv, gain = Levels.add(new.levels[id], share)
		new.levels[id] = lv
		gains[id] = gain
	end
	return new, gains
end

-- Cleans the saved section. Old saves have no section yet: they start with just the day 1 pick
-- (`starter`) at the old single `level`. Returns nil if there's no starter yet (pick screen first).
function OwnedEchoes.fromSave(raw: any, echoes: { [string]: any }, starter: string?, oldLevel: any?): State?
	if starter == nil then
		return nil
	end
	local state = OwnedEchoes.new(starter, Levels.fromSave(oldLevel))
	if type(raw) ~= "table" then
		return state
	end
	local rawLevels = if type(raw.levels) == "table" then raw.levels else {}
	if rawLevels[starter] ~= nil then
		state.levels[starter] = Levels.fromSave(rawLevels[starter])
	end
	if type(raw.order) == "table" then
		for _, id in raw.order do
			local echo = if type(id) == "string" then echoes[id] else nil
			-- Only Echoes you can win come back from a save; classmate and other starter Echoes can't sneak in.
			if echo ~= nil and echo.joinsFrom ~= nil and not OwnedEchoes.has(state, id) then
				table.insert(state.order, id)
				state.levels[id] = Levels.fromSave(rawLevels[id])
			end
		end
	end
	if type(raw.active) == "string" and OwnedEchoes.has(state, raw.active) then
		state.active = raw.active
	end
	if type(raw.bossClears) == "table" then
		for world, cleared in raw.bossClears do
			if type(world) == "string" and cleared == true then
				state.bossClears[world] = true
				-- Saves from before bossAsks: the ask came with the first clear, unless the Echo came later.
				if type(raw.bossAsks) ~= "table" and not OwnedEchoes.LATE_BOSS_ECHOES[world] then
					state.bossAsks[world] = true
				end
			end
		end
	end
	if type(raw.bossAsks) == "table" then
		for world, asked in raw.bossAsks do
			if type(world) == "string" and asked == true then
				state.bossAsks[world] = true
			end
		end
	end
	return state
end

-- What goes in the save.
function OwnedEchoes.toSave(state: State): any
	return copy(state)
end

return OwnedEchoes
