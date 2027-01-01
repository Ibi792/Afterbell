--!strict
-- Picks which enemies show up in a fight. Pure logic: pass in the rng (like math.random(min, max)).

local Encounters = {}

Encounters.PRACTICE_SIZE = 2
Encounters.RARE_ODDS = 12 -- each enemy slot is a rare enemy (a Collector) 1 time in this many

-- Enemy ids from a world, sorted so the same rng gives the same pick everywhere. Bosses and rare
-- enemies are left out.
function Encounters.pool(enemies: { [string]: any }, world: number): { string }
	local ids = {}
	for id, def in enemies do
		if def.world == world and not def.boss and not def.rare then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

-- A world's rare enemies (Collectors), sorted.
function Encounters.rarePool(enemies: { [string]: any }, world: number): { string }
	local ids = {}
	for id, def in enemies do
		if def.world == world and def.rare and not def.boss then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

-- `count` random enemies from a world. Repeats are allowed (two Party Poppers is fine).
-- Each slot has a 1 in RARE_ODDS chance to be one of the world's rare enemies instead. A rare enemy with
-- `pair` (the Silent City's Collectors) brings a second one into the next slot, if there is a next slot.
function Encounters.roll(
	enemies: { [string]: any },
	world: number,
	count: number,
	rng: (number, number) -> number
): { string }
	local pool = Encounters.pool(enemies, world)
	assert(#pool > 0, "No enemies in world " .. world)
	local rare = Encounters.rarePool(enemies, world)
	local out = {}
	while #out < count do
		if #rare > 0 and rng(1, Encounters.RARE_ODDS) == 1 then
			local id = rare[rng(1, #rare)]
			table.insert(out, id)
			if enemies[id].pair and #out < count then
				table.insert(out, id)
			end
		else
			table.insert(out, pool[rng(1, #pool)])
		end
	end
	return out
end

-- Ids of a world's enemies that are weak to an element.
function Encounters.weakTo(enemies: { [string]: any }, world: number, element: string): { string }
	local out = {}
	for _, id in Encounters.pool(enemies, world) do
		local affinities = enemies[id].affinities
		if affinities and affinities[element] == "weak" then
			table.insert(out, id)
		end
	end
	return out
end

-- The practice dummy's pair: one enemy weak to your Echo's element, so you can find a weakness,
-- and half the time a second one just like it, so a Rush is possible solo. Otherwise a random one.
function Encounters.practice(
	enemies: { [string]: any },
	world: number,
	element: string,
	rng: (number, number) -> number
): { string }
	local weak = Encounters.weakTo(enemies, world, element)
	if #weak == 0 then
		return Encounters.roll(enemies, world, Encounters.PRACTICE_SIZE, rng)
	end
	local first = weak[rng(1, #weak)]
	if rng(1, 2) == 1 then
		return { first, first }
	end
	return { first, Encounters.roll(enemies, world, 1, rng)[1] }
end

-- The world's boss id, or nil if it has none.
function Encounters.boss(enemies: { [string]: any }, world: number): string?
	local found: string? = nil
	for id, def in enemies do
		if def.world == world and def.boss and (found == nil or id < found) then
			found = id
		end
	end
	return found
end

return Encounters
