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

export type State = {
	active: string, -- the Echo in use
	order: { string }, -- every owned id, in the order they joined (the starter first)
	levels: { [string]: Levels.State },
}

function OwnedEchoes.new(starter: string, level: Levels.State?): State
	return {
		active = starter,
		order = { starter },
		levels = { [starter] = if level then table.clone(level) else Levels.new() },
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
	return { active = state.active, order = table.clone(state.order), levels = levels }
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
	return state
end

-- What goes in the save.
function OwnedEchoes.toSave(state: State): any
	return copy(state)
end

return OwnedEchoes
