--!strict
-- Quiet looping sounds placed around the hub. They get quieter the farther you are, and are silent past
-- `range` studs. Positions are in hub studs (see Data/HubLayout's map). Sounds are in Data/Sounds.

export type Spot = {
	sound: string,
	pos: { number }, -- x, y, z
	range: number,
}

local Ambience: { Spot } = {
	-- Birds in the trees around the school and along the street.
	{ sound = "amb_birds", pos = { 0, 8, -50 }, range = 60 },
	{ sound = "amb_birds", pos = { -20, 8, 20 }, range = 55 },
	{ sound = "amb_birds", pos = { 120, 8, 22 }, range = 55 },
	-- Bleeps from the arcade's door.
	{ sound = "amb_arcade", pos = { 92, 4, -6 }, range = 32 },
	-- Wind up on the rooftop.
	{ sound = "amb_wind", pos = { -112, 21, 0 }, range = 40 },
}

return Ambience
