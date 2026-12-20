--!strict
-- The player's items: a map of item id -> count. Pure logic: InventoryService saves it.
-- Battles get a copy and hand back what's left.

local Inventory = {}

export type State = { [string]: number }

-- What a brand new save starts with, so the first fights have something in the bag.
Inventory.STARTER = { JuiceBox = 3, FizzyPop = 2, TrailMix = 1 } :: State

function Inventory.count(state: State, id: string): number
	return state[id] or 0
end

-- Adds items, capped at the item's maxStack. Returns the new state and how many actually fit.
function Inventory.add(state: State, defs: { [string]: any }, id: string, amount: number): (State, number)
	local def = defs[id]
	if def == nil or amount <= 0 then
		return state, 0
	end
	local now = Inventory.count(state, id)
	local after = math.min(def.maxStack, now + math.floor(amount))
	local result = table.clone(state)
	result[id] = after
	return result, after - now
end

-- Item ids there's still room for, in a stable order.
function Inventory.fitting(state: State, defs: { [string]: any }): { string }
	local out = {}
	for id, def in defs do
		if Inventory.count(state, id) < def.maxStack then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return out
end

-- Removes one. Returns the new state, or nil if there wasn't one to remove.
function Inventory.takeOne(state: State, id: string): State?
	local now = Inventory.count(state, id)
	if now <= 0 then
		return nil
	end
	local result = table.clone(state)
	result[id] = if now == 1 then nil else now - 1
	return result
end

-- Cleans a saved inventory. A save with no inventory section gets the starter kit.
function Inventory.fromSave(saved: any, defs: { [string]: any }): State
	if saved == nil then
		return table.clone(Inventory.STARTER)
	end
	local result: State = {}
	if type(saved) == "table" then
		for id, count in saved do
			local def = if type(id) == "string" then defs[id] else nil
			if def and type(count) == "number" and count == count and count >= 1 then
				result[id] = math.min(def.maxStack, math.floor(count))
			end
		end
	end
	return result
end

return Inventory
