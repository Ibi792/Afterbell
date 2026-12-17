--!strict
-- The Underside worlds, in unlock order. World 1 is always open; each next one opens once you've beaten
-- the boss of the one before (Isaac). `pieces` is the Data/FloorPieces set its floors are built from.
-- Names are placeholders until Isaac names them.

export type World = {
	id: number,
	name: string,
	from: string, -- whose problem it's built from (a Data/Classmates id)
	pieces: string,
}

local Worlds: { World } = {
	{ id = 1, name = "The After-Party", from = "Juno", pieces = "World1" },
	{ id = 2, name = "The Endless Exam", from = "Priya", pieces = "World2" },
	{ id = 3, name = "The Big Stage", from = "Theo", pieces = "World3" },
}

return Worlds
