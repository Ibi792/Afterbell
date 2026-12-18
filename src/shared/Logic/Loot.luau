--!strict
-- What a won fight drops: Marks from every enemy beaten, and sometimes a snack.
-- Pure logic: CombatService hands these out (WalletService, InventoryService).
--
-- Drops: each beaten enemy rolls once. It drops one item from its `drops` list (Data/Enemies) with its
-- `dropChance` (percent), or DROP_CHANCE if it doesn't set one. Bosses set 100 so they always drop.
--
-- Gear (Data/Gear): one roll per won fight, GEAR_CHANCE percent, for a non-rare piece you don't own yet.
-- The first time you beat a world boss you always get a rare piece you don't own (if any are left).
-- A rare piece with a `world` (the Golden Mic) only comes from that world's boss. That boss always gives it
-- when you don't have it yet, even if it isn't your first clear, so nobody can miss it.

local Loot = {}

Loot.DROP_CHANCE = 20 -- percent, per beaten enemy
Loot.GEAR_CHANCE = 8 -- percent, per won fight (about 1 in 12)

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

-- The world whose boss was in this fight, or nil if there was no boss.
function Loot.bossWorld(defeated: { string }, enemies: { [string]: any }): number?
	for _, id in defeated do
		local def = enemies[id]
		if def and def.boss then
			return def.world
		end
	end
	return nil
end

-- Gear ids, sorted so a seeded rng always picks the same piece. Side Bond gifts (`gift`) never drop.
-- `world`: only pieces that belong to that world (nil = pieces that don't belong to one).
local function unowned(
	gear: { [string]: any },
	owns: (string) -> boolean,
	rare: boolean,
	world: number?
): { string }
	local ids = {}
	for id, def in gear do
		if def.rare == rare and def.world == world and not def.gift and not owns(id) then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

-- The gear piece a won fight drops, or nil. `owns` says whether the player already has a piece.
-- `bossWorld`: the world of the boss just beaten (Loot.bossWorld), nil for a normal fight.
function Loot.gear(
	gear: { [string]: any },
	owns: (string) -> boolean,
	firstBossClear: boolean,
	rng: Rng,
	bossWorld: number?
): string?
	if bossWorld ~= nil then
		local own = unowned(gear, owns, true, bossWorld)
		if #own > 0 then
			return own[rng(1, #own)]
		end
	end
	if firstBossClear then
		local rares = unowned(gear, owns, true)
		if #rares > 0 then
			return rares[rng(1, #rares)]
		end
	end
	if rng(1, 100) > Loot.GEAR_CHANCE then
		return nil
	end
	local common = unowned(gear, owns, false)
	if #common == 0 then
		return nil
	end
	return common[rng(1, #common)]
end

return Loot
