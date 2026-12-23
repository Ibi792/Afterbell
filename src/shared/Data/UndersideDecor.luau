--!strict
-- What dresses up each world's Underside rooms (Logic/UndersideDecor). Kits live in Data/Kits.
-- corners: floor kits, one in each corner of a room, picked in turn so neighbors differ.
--   GreyJars in every world is a story hint (docs/STORY.md): someone is bottling feelings down here.
-- walls: wall kits, one on each wall to one side of the door gap. `y` is the height of their middle.
-- accents: colors handed to kits that take one (balloons, curtains, seats...).
-- Placeholder art. Isaac owns the final look.

export type Dressing = {
	corners: { string },
	walls: { { kit: string, y: number } },
	accents: { { number } },
}

local UndersideDecor: { [number]: Dressing } = {
	-- World 1, the After-Party: the party nobody wanted to leave early from.
	[1] = {
		corners = { "BalloonBunch", "SpeakerStack", "PartyTable", "GiftPile", "GreyJars" },
		walls = {
			{ kit = "Bunting", y = 9 },
			{ kit = "DiscoLight", y = 9 },
			{ kit = "PartySign", y = 6 },
		},
		accents = { { 255, 90, 170 }, { 120, 200, 255 }, { 190, 150, 250 }, { 250, 220, 90 } },
	},
	-- World 2, the Endless Exam: a school where every room is a test.
	[2] = {
		corners = { "DeskStack", "GiantPencil", "PaperPile", "BookTower", "GreyJars" },
		walls = {
			{ kit = "MiniBoard", y = 6 },
			{ kit = "WallClock", y = 8 },
			{ kit = "StarPoster", y = 5.5 },
			{ kit = "QuietSign", y = 8 },
		},
		accents = { { 250, 230, 140 }, { 190, 230, 170 }, { 170, 210, 255 } },
	},
	-- World 3, the Big Stage: a theater where every room has an audience.
	[3] = {
		corners = { "SpotlightStand", "CostumeRack", "PropTrunk", "TheaterSeats", "GreyJars" },
		walls = {
			{ kit = "WallCurtain", y = 5.5 },
			{ kit = "ShowPoster", y = 5.5 },
			{ kit = "DressingStar", y = 7 },
		},
		accents = { { 170, 30, 50 }, { 140, 30, 90 }, { 190, 60, 40 } },
	},
}

return UndersideDecor
