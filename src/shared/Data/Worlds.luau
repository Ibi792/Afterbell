--!strict
-- The Underside worlds, in unlock order. World 1 is always open; each next one opens once you've beaten
-- the boss of the one before (Isaac). `pieces` is the Data/FloorPieces set its floors are built from.
-- `clearedText` is the notice everyone gets on the way home after beating the boss.

export type World = {
	id: number,
	name: string,
	from: string, -- whose problem it's built from (a Data/Classmates id)
	pieces: string,
	clearedText: string,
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
}

return Worlds
