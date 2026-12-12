--!strict
-- Picks which enemies show up in a fight. Pure logic: pass in the rng (like math.random(min, max)).

local Encounters = {}

Encounters.PRACTICE_SIZE = 2

-- Enemy ids from a world, sorted so the same rng gives the same pick everywhere.
function Encounters.pool(enemies: { [string]: any }, world: number): { string }
	local ids = {}
	for id, def in enemies do
		if def.world == world then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

-- `count` random enemies from a world. Repeats are allowed (two Party Poppers is fine).
function Encounters.roll(
	enemies: { [string]: any },
	world: number,
	count: number,
	rng: (number, number) -> number
): { string }
	local pool = Encounters.pool(enemies, world)
	assert(#pool > 0, "No enemies in world " .. world)
	local out = {}
	for _ = 1, count do
		table.insert(out, pool[rng(1, #pool)])
	end
	return out
end

return Encounters
