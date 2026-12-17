--!strict
-- The wardrobe: which outfits (Data/Outfits) you've unlocked through side Bonds, and which one you wear.
-- Pure logic: OutfitService saves the worn outfit as the "outfit" section and puts it on your avatar.
-- Unlocks aren't saved; they come from your side Bond ranks, so they can never get out of sync.

local Wardrobe = {}

-- Outfit ids unlocked by these side Bond ranks (side Bond id -> rank), in Data/Outfits order.
function Wardrobe.unlocked(outfits: { any }, ranks: { [string]: number }): { string }
	local out = {}
	for _, o in outfits do
		if (ranks[o.from] or 0) >= o.rank then
			table.insert(out, o.id)
		end
	end
	return out
end

function Wardrobe.find(outfits: { any }, id: any): any?
	for _, o in outfits do
		if o.id == id then
			return o
		end
	end
	return nil
end

-- What you're wearing: the saved id if it's a real outfit you've unlocked, otherwise nothing.
function Wardrobe.worn(outfits: { any }, ranks: { [string]: number }, saved: any): string?
	if type(saved) ~= "string" then
		return nil
	end
	return if table.find(Wardrobe.unlocked(outfits, ranks), saved) then saved else nil
end

-- The wardrobe screen's tap: wear an unlocked outfit, or take it off if it's already on.
-- Returns ok and what you're wearing after.
function Wardrobe.tap(
	outfits: { any },
	ranks: { [string]: number },
	current: string?,
	id: any
): (boolean, string?)
	if type(id) ~= "string" or table.find(Wardrobe.unlocked(outfits, ranks), id) == nil then
		return false, current
	end
	if current == id then
		return true, nil
	end
	return true, id
end

return Wardrobe
