--!strict
-- The Underside worlds, in unlock order. World 1 is always open; each next one opens once you've beaten
-- the boss of the one before (Isaac). `pieces` is the Data/FloorPieces set its floors are built from.
-- `clearedText` is the notice everyone gets on the way home after beating the boss.
-- `town`: built from a townsperson's problem (a Data/SideBonds id in `from`, see Story.TOWNSFOLK, or a
-- Data/StoryCast id for someone with no Bond, like Ms. Hale) instead of a crewmate's, so it doesn't grey
-- out anyone in the crew.

export type World = {
	id: number,
	name: string,
	from: string, -- whose problem it's built from (a Data/Classmates id, or Data/SideBonds / StoryCast if `town`)
	pieces: string,
	clearedText: string,
	town: boolean?,
	needs: string?, -- a story beat (Logic/Story.BEATS id) that has to have happened too, like storySaturday
	windows: boolean?, -- every rallied friend (Story.rallied) shows up as a lit window (UndersideDecor.windows)
	helper: string?, -- a story helper (Data/SideBonds id) who patches the crew up after each won fight (Underside.HELPER_HP)
}

local Worlds: { World } = {
	{
		id = 1,
		name = "The After-Party",
		from = "Juno",
		pieces = "World1",
		clearedText = "You beat the Lonely Jukebox! The music finally stops. You head home.",
	},
	{
		id = 2,
		name = "The Endless Exam",
		from = "Priya",
		pieces = "World2",
		clearedText = "You beat The Final Exam! Pencils down, for real this time. You head home.",
	},
	{
		id = 3,
		name = "The Big Stage",
		from = "Theo",
		pieces = "World3",
		clearedText = "You beat The Critic! The curtain comes down, and a grey suit in the wings drops something as it fades. You head home.",
	},
	{
		id = 4,
		name = "The Dark Arcade",
		from = "Hollis",
		town = true,
		pieces = "World4",
		clearedText = "You beat Closing Time! Every screen flickers back on at once. Somewhere up in town, a cabinet bleeps. You head home.",
	},
	{
		id = 5,
		name = "The Library Archive",
		from = "Okafor",
		town = true,
		pieces = "World5",
		clearedText = "You beat The Big Hush! Every book in the archive falls open at once, and the whole place starts whispering. You head home.",
	},
	{
		id = 6,
		name = "The Still Lake",
		from = "Lim",
		town = true,
		pieces = "World6",
		clearedText = "You beat Last Lakeday! The Ferris wheel lurches, every lantern on the lake lights up at once, and the water starts to ripple. You head home.",
	},
	{
		id = 7,
		name = "The Blank Canvas",
		from = "Hale",
		town = true,
		pieces = "World7",
		clearedText = "You beat Office Hours! The drawer pops open, teal paint splashes up every grey wall, and the whole room is an art room again. You head home.",
	},
	{
		id = 8,
		name = "The Silent City",
		from = "Pale",
		town = true,
		needs = "storySaturday", -- opens after Saturday night at the lake, not just after Office Hours
		windows = true,
		helper = "Okafor", -- story-only helper for now (Isaac's call (a) on the Act 3 pitch)
		pieces = "World8",
		clearedText = "You beat The Quiet Architect! Its pencil snaps, every window in the city lights up at once, and somewhere in the middle a desk lamp clicks on. You head home.",
	},
}

return Worlds
