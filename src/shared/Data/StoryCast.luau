--!strict
-- People who talk in story scenes but aren't classmates or side Bonds: no Bond, no hangouts, no hub
-- figure. Dialogue files can put them in their cast like anyone else. `name` is what the name stamp
-- shows (Logic/Names), `color` is their plain portrait color if Data/Portraits has no drawing for them.

export type Person = {
	name: string,
	color: { number },
}

local StoryCast: { [string]: Person } = {
	-- The vice principal. Stillwater's person at the school (docs/STORY.md), and once, the art teacher.
	Hale = { name = "Ms. Hale", color = { 96, 104, 124 } },
	-- Augustin Pale, Stillwater's founder (docs/STORY.md). The quiet kid who drew silent cities. His Hollow
	-- is world 8, The Silent City.
	Pale = { name = "Augustin Pale", color = { 170, 176, 186 } },
}

return StoryCast
