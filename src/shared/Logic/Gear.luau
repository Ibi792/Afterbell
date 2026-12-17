--!strict
-- The player's gear: which pieces they own and what's in the weapon and charm slots.
-- Pure logic: GearService saves it. Defs come from Data/Gear. You own one of each piece at most.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local Wallet = if script then require(script.Parent.Wallet) else require("./Wallet")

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

-- Pieces sold at the hub gear stand (they have a `price`), cheapest first, then by name.
function Gear.forSale(defs: { [string]: any }): { any }
	local out = {}
	for _, def in defs do
		if type(def.price) == "number" and not def.rare and not def.gift then
			table.insert(out, def)
		end
	end
	table.sort(out, function(a, b)
		if a.price ~= b.price then
			return a.price < b.price
		end
		return a.name < b.name
	end)
	return out
end

-- Buys a piece at the gear stand. Returns ok, the new Marks and gear (unchanged if not ok), and a
-- reason when it fails: "not for sale", "owned" or "not enough Marks".
function Gear.buy(
	marks: number,
	state: State,
	defs: { [string]: any },
	id: string
): (boolean, number, State, string?)
	local def = defs[id]
	if def == nil or type(def.price) ~= "number" or def.rare or def.gift then
		return false, marks, state, "not for sale"
	end
	if Gear.owns(state, id) then
		return false, marks, state, "owned"
	end
	local after = Wallet.spend(marks, def.price)
	if after == nil then
		return false, marks, state, "not enough Marks"
	end
	local newState = Gear.give(state, defs, id)
	return true, after, newState, nil
end

-- The section written to the save.
function Gear.toSave(state: State): any
	return { owned = table.clone(state.owned), weapon = state.weapon, charm = state.charm }
end

return Gear
