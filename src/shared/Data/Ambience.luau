--!strict
-- Quiet looping sounds placed around the hub. They get quieter the farther you are, and are silent past
-- `range` studs. Positions are in Data/HubBase's raw numbers, spread like the rest of the hub (Logic/HubSpread).
-- Sounds are in Data/Sounds.

-- selene: allow(incorrect_standard_library_use)
local HubSpread = if script
	then require(script.Parent.Parent.Logic.HubSpread)
	else require("../Logic/HubSpread")
-- selene: allow(incorrect_standard_library_use)
local HubBase = if script then require(script.Parent.HubBase) else require("./HubBase")

export type Spot = {
	sound: string,
	pos: { number }, -- x, y, z
	range: number,
	quietAfter: string?, -- a Story beat id: goes silent for players once it has happened
	lightWorld: number?, -- a world id: plays again once its boss is beaten
}

local Ambience: { Spot } = {
	-- Birds in the trees around the school and along the street.
	{ sound = "amb_birds", pos = { 0, 8, -50 }, range = 60 },
	{ sound = "amb_birds", pos = { -20, 8, 20 }, range = 55 },
	{ sound = "amb_birds", pos = { 120, 8, 22 }, range = 55 },
	-- Bleeps from the arcade's door.
	-- Quiet in Act 2 until The Dark Arcade (world 4) is beaten.
	{ sound = "amb_arcade", pos = { 92, 4, -6 }, range = 32, quietAfter = "storyArcade", lightWorld = 4 },
	-- Wind up on the rooftop.
	{ sound = "amb_wind", pos = { -112, 21, 0 }, range = 40 },
}

-- Spread out with the hub, and a little more range to match.
for _, spot in Ambience do
	local x, z = HubSpread.point(HubBase, nil, spot.pos[1], spot.pos[3])
	spot.pos = { x, spot.pos[2], z }
	spot.range *= HubSpread.SCALE
end

return Ambience
