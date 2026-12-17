--!strict
-- The player's gear: which pieces they own and what's in the weapon and charm slots.
-- Pure logic: GearService saves it. Defs come from Data/Gear. You own one of each piece at most.

local Gear = {}

Gear.SLOTS = { "weapon", "charm" }

export type State = {
	owned: { [string]: boolean },
	weapon: string?,
	charm: string?,
}

export type Totals = {
	attack: number,
	maxHp: number,
	maxSp: number,
	speed: number,
}

function Gear.new(): State
	return { owned = {} }
end

local function copy(state: State): State
	return { owned = table.clone(state.owned), weapon = state.weapon, charm = state.charm }
end

function Gear.owns(state: State, id: string): boolean
	return state.owned[id] == true
end

-- Cleans a saved gear section. Unknown pieces are dropped, and a slot only keeps a piece
-- the player owns that fits that slot.
function Gear.fromSave(saved: any, defs: { [string]: any }): State
	local state = Gear.new()
	if type(saved) ~= "table" then
		return state
	end
	if type(saved.owned) == "table" then
		for id, has in saved.owned do
			if type(id) == "string" and defs[id] ~= nil and has == true then
				state.owned[id] = true
			end
		end
	end
	for _, slot in Gear.SLOTS do
		local id = saved[slot]
		if type(id) == "string" and state.owned[id] and defs[id].slot == slot then
			(state :: any)[slot] = id
		end
	end
	return state
end

-- Gives a piece. Returns the new state and whether it was new (false = already owned or unknown).
function Gear.give(state: State, defs: { [string]: any }, id: string): (State, boolean)
	if defs[id] == nil or Gear.owns(state, id) then
		return state, false
	end
	local result = copy(state)
	result.owned[id] = true
	return result, true
end

-- Puts an owned piece in its slot (replacing what was there). Returns nil if not owned or unknown.
function Gear.equip(state: State, defs: { [string]: any }, id: string): State?
	local def = defs[id]
	if def == nil or not Gear.owns(state, id) then
		return nil
	end
	local result = copy(state);
	(result :: any)[def.slot] = id
	return result
end

-- Empties a slot. Unknown slots change nothing.
function Gear.unequip(state: State, slot: string): State
	local result = copy(state)
	if slot == "weapon" then
		result.weapon = nil
	elseif slot == "charm" then
		result.charm = nil
	end
	return result
end

-- What the equipped pieces add to a fighter, all zero when nothing is equipped.
function Gear.totals(state: State, defs: { [string]: any }): Totals
	local totals: Totals = { attack = 0, maxHp = 0, maxSp = 0, speed = 0 }
	for _, slot in Gear.SLOTS do
		local id = (state :: any)[slot]
		local def = if id then defs[id] else nil
		if def then
			for stat, amount in def.bonus do
				if (totals :: any)[stat] ~= nil then
					(totals :: any)[stat] += amount
				end
			end
		end
	end
	return totals
end

-- The equip screen's tap: equips an owned piece, or takes it off if it's already on.
-- Returns nil if they don't own it.
function Gear.toggle(state: State, defs: { [string]: any }, id: string): State?
	local def = defs[id]
	if def == nil or not Gear.owns(state, id) then
		return nil
	end
	if (state :: any)[def.slot] == id then
		return Gear.unequip(state, def.slot)
	end
	return Gear.equip(state, defs, id)
end

-- Owned pieces as one sorted "A,B,C" string, for a player attribute (attributes can't hold tables).
function Gear.encode(state: State): string
	local ids = {}
	for id in state.owned do
		table.insert(ids, id)
	end
	table.sort(ids)
	return table.concat(ids, ",")
end

-- Reads an encoded attribute back into a set of ids. Anything odd gives an empty set.
function Gear.decode(raw: any): { [string]: boolean }
	local owned = {}
	if type(raw) == "string" then
		for id in string.gmatch(raw, "[^,]+") do
			owned[id] = true
		end
	end
	return owned
end

-- The section written to the save.
function Gear.toSave(state: State): any
	return { owned = table.clone(state.owned), weapon = state.weapon, charm = state.charm }
end

return Gear
