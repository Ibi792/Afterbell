--!strict
-- Picks which enemies show up in a fight. Pure logic: pass in the rng (like math.random(min, max)).

local Encounters = {}

Encounters.PRACTICE_SIZE = 2

-- Enemy ids from a world, sorted so the same rng gives the same pick everywhere. Bosses are left out.
function Encounters.pool(enemies: { [string]: any }, world: number): { string }
	local ids = {}
	for id, def in enemies do
		if def.world == world and not def.boss then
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
		-- The world's boss id, or nil if it has none.
		function Encounters.boss(enemies: { [string]: any }, world: number): string?
			local found = nil
			for id, def in enemies do
				if def.world == world and def.boss and (found == nil or id < found) then
					found = id
				end
			end
			return found
		end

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
	local found = nil
	for id, def in enemies do
		if def.world == world and def.boss and (found == nil or id < found) then
			found = id
		end
	end
	return found
end

return Encounters
