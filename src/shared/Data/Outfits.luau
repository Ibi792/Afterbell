--!strict
-- Cosmetic outfits (Isaac: unlocked by side Bonds, cosmetic only, never sold). Placeholder look: a scarf
-- piece in the outfit's colors on your avatar, until Isaac's outfit art replaces it.
-- `from` + `rank`: the side Bond (Data/SideBonds id) and the rank that unlocks it.

export type Outfit = {
	id: string,
	name: string,
	blurb: string,
	from: string,
	rank: number,
	color: { number }, -- main color { r, g, b }
	trim: { number }, -- stripe color
}

local Outfits: { Outfit } = {
	{
		id = "PaintSplatter",
		name = "Paint Splatter Scarf",
		blurb = "From Rosa. Every stripe is a color she finished a painting with.",
		from = "Rosa",
		rank = 4,
		color = { 250, 240, 230 },
		trim = { 230, 80, 140 },
	},
	{
		id = "LibraryKnit",
		name = "Library Knit Scarf",
		blurb = "From Ms. Okafor. Cozy enough for a whole afternoon of reading.",
		from = "Okafor",
		rank = 5,
		color = { 120, 60, 50 },
		trim = { 230, 200, 120 },
	},
	{
		id = "TeamStripes",
		name = "Team Stripes Scarf",
		blurb = "From Coach Dale. Team colors. He made one for everybody.",
		from = "Dale",
		rank = 5,
		color = { 220, 50, 50 },
		trim = { 250, 250, 250 },
	},
	{
		id = "FoundIt",
		name = "Found It Scarf",
		blurb = "From Pip. Pieced together from the lost and found. Very lucky.",
		from = "Pip",
		rank = 5,
		color = { 90, 170, 230 },
		trim = { 250, 210, 70 },
	},
	{
		id = "HighScore",
		name = "High Score Scarf",
		blurb = "From Mr. Hollis. Blinks like an arcade cabinet. Okay, it doesn't. But it should.",
		from = "Hollis",
		rank = 5,
		color = { 40, 40, 60 },
		trim = { 80, 240, 200 },
	},
	{
		id = "Checkered",
		name = "Checkered Scarf",
		blurb = "From Mrs. Lim. Same pattern as her noodle stand's tablecloths.",
		from = "Lim",
		rank = 5,
		color = { 250, 250, 245 },
		trim = { 220, 70, 60 },
	},
	{
		id = "SafetyOrange",
		name = "Safety Orange Scarf",
		blurb = "From Grandpa Joe. Bright enough that every car slows down to say hi.",
		from = "Joe",
		rank = 5,
		color = { 255, 140, 30 },
		trim = { 240, 240, 200 },
	},
	{
		id = "Circuit",
		name = "Circuit Scarf",
		blurb = "From Dex. He sewed little copper lines on it. Doesn't do anything. Looks amazing.",
		from = "Dex",
		rank = 5,
		color = { 30, 70, 60 },
		trim = { 230, 160, 60 },
	},
}

return Outfits
