--!strict
-- The six elements and how affinities scale damage.
-- Pure logic: no Roblox APIs, so it runs in Lune tests and in game.

local Elements = {}

export type Element = "Blaze" | "Frost" | "Volt" | "Gale" | "Radiant" | "Void" | "Physical"
export type Affinity = "weak" | "normal" | "resist" | "null"

Elements.List = { "Blaze", "Frost", "Volt", "Gale", "Radiant", "Void" } :: { Element }

Elements.Multiplier = {
	weak = 1.5,
	normal = 1,
	resist = 0.5,
	null = 0,
} :: { [Affinity]: number }

-- Looks up how a target takes an element. Anything unlisted is "normal".
function Elements.affinityOf(affinities: { [string]: Affinity }?, element: Element): Affinity
	if affinities == nil then
		return "normal"
	end
	return affinities[element] or "normal"
end

function Elements.isValid(element: string): boolean
	if element == "Physical" then
		return true
	end
	for _, e in Elements.List do
		if e == element then
			return true
		end
	end
	return false
end

return Elements
