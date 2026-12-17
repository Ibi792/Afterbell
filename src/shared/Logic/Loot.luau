--!strict
-- What a won fight drops: Marks from every enemy beaten, and sometimes a snack.
-- Pure logic: CombatService hands these out (WalletService, InventoryService).
--
-- Drops: each beaten enemy rolls once. It drops one item from its `drops` list (Data/Enemies) with its
-- `dropChance` (percent), or DROP_CHANCE if it doesn't set one. Bosses set 100 so they always drop.

local Loot = {}

Loot.DROP_CHANCE = 20 -- percent, per beaten enemy

export type Rng = (min: number, max: number) -> number -- like math.random(min, max)

-- Total Marks for the beaten enemies (Data/Enemies ids, repeats count).
function Loot.marks(defeated: { string }, enemies: { [string]: any }): number
	local total = 0
	for _, id in defeated do
		local def = enemies[id]
		if def and type(def.marks) == "number" then
			total += def.marks
		end
	end
	return total
end

-- `amount` plus `percent` more, rounded (side Bond XP and Marks perks).
function Loot.withBonus(amount: number, percent: number?): number
	if percent == nil or percent <= 0 then
		return amount
	end
	return math.floor(amount * (1 + percent / 100) + 0.5)
end

-- The items that drop (item ids, maybe repeats, maybe none). `bonus` adds percentage points to every
-- roll (side Bond perk), never past 100.
function Loot.drops(defeated: { string }, enemies: { [string]: any }, rng: Rng, bonus: number?): { string }
	local out = {}
	for _, id in defeated do
		local def = enemies[id]
		local list = if def then def.drops else nil
		if type(list) == "table" and #list > 0 then
			local chance = if type(def.dropChance) == "number" then def.dropChance else Loot.DROP_CHANCE
			chance = math.min(100, chance + (bonus or 0))
			if rng(1, 100) <= chance then
				table.insert(out, list[rng(1, #list)])
			end
		end
	end
	return out
end

return Loot
