--!strict
-- Classmate Echo evolutions (Isaac: Mixtape becomes Side B, Drip becomes Flow).
-- Once a classmate is in your night party and your Bond with them reaches RANK, their breakthrough scene
-- plays after any talk (Data/Hangouts `breakthrough`). When it ends the flag is set, and from then on
-- they fight with their evolved Echo (Data/Classmates `evolvesTo`). Pure logic: HangoutService plays the
-- scene, CombatService picks the Echo with echoFor().

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local Bonds = if script then require(script.Parent.Bonds) else require("./Bonds")

local Evolution = {}

Evolution.RANK = Bonds.SLICE_MAX_RANK -- Isaac: evolve at Bond 5, the slice's top rank

-- The dialogue flag set when their breakthrough scene ends.
function Evolution.flag(classmateId: string): string
	return "evolved" .. classmateId
end

function Evolution.isEvolved(classmateId: string, flags: { [string]: boolean }): boolean
	return flags[Evolution.flag(classmateId)] == true
end

-- True when their breakthrough scene should play: they can evolve, they've joined, Bond is high enough,
-- and it hasn't happened yet.
function Evolution.ready(
	mate: any,
	joined: boolean,
	bondPoints: number,
	flags: { [string]: boolean }
): boolean
	return mate ~= nil
		and mate.evolvesTo ~= nil
		and joined
		and Bonds.rankFor(bondPoints, Bonds.SLICE_MAX_RANK) >= Evolution.RANK
		and not Evolution.isEvolved(mate.id, flags)
end

-- The Echo id they fight with right now.
function Evolution.echoFor(mate: any, flags: { [string]: boolean }): string
	if mate.evolvesTo and Evolution.isEvolved(mate.id, flags) then
		return mate.evolvesTo
	end
	return mate.echo
end

-- Evolved classmate ids as one sorted "A,B" string, for the "Evolved" player attribute.
function Evolution.encode(classmates: { [string]: any }, flags: { [string]: boolean }): string
	local ids = {}
	for id, mate in classmates do
		if mate.evolvesTo and Evolution.isEvolved(id, flags) then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return table.concat(ids, ",")
end

-- Reads the attribute back. Anything odd gives an empty set.
function Evolution.decode(raw: any): { [string]: boolean }
	local out = {}
	if type(raw) == "string" then
		for id in string.gmatch(raw, "[^,]+") do
			out[Evolution.flag(id)] = true
		end
	end
	return out
end

return Evolution
