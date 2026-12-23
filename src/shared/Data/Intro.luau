--!strict
-- The opening cinematic (docs/STORY.md, "The cinematic intro"). Plays once for a new player, before the
-- Echo pick. Skippable. IntroController runs it; Logic/Intro checks it (tests) and lays out the timeline.
--
-- Each shot lasts `duration` seconds.
--   camera: where the camera starts (`from`, looking `at`) and, if given, where it glides to (`to`,
--     `atTo`). Hub coordinates (the spread-out hub; Data/HubLayout). No camera: it stays where it was.
--   black: the screen is black (camera hidden). screen: a full-screen picture drawn in UI instead of the
--     world ("underside", "hollow", "spark"). flicker: the lights stutter during this shot.
--   evening: sunset light. music: a Data/Sounds music loop to switch to, or "none" for quiet.
--   cues: things that happen `at` seconds into the shot: words (`text` in a `style`) and/or a `sound`.
--   words: for the "underside" screen, the buried thoughts that drift past.
-- Text styles: "slam" (huge, center, hits hard), "caption" (lower left, quick), "card" (center, calm),
-- "title" (the game's name, biggest of all).
-- Day 1 spots (Data/HubLayout): Juno on the Rooftop, Theo in the Courtyard, Priya at the Council table,
-- Mr. Hollis at the Arcade counter. NPCs stand 3 studs north of their spot.

export type Vec = { number }

export type Camera = { from: Vec, at: Vec, to: Vec?, atTo: Vec?, fov: number? }

export type Cue = { at: number, text: string?, style: string?, sound: string? }

export type Shot = {
	id: string,
	duration: number,
	camera: Camera?,
	black: boolean?,
	screen: string?,
	flicker: boolean?,
	evening: boolean?,
	music: string?,
	cues: { Cue }?,
	words: { string }?, -- "underside": the buried words drifting past
}

local Intro: { Shot } = {
	{
		id = "black",
		duration = 6,
		black = true,
		music = "none",
		cues = {
			{ at = 0.3, sound = "bell_school" },
			{ at = 1.2, text = "EVERYONE IN KESSLER", style = "slam" },
			{ at = 2.6, text = "HAS SOMETHING THEY DON'T SAY.", style = "slam" },
		},
	},
	{
		id = "hallway",
		duration = 3.5,
		music = "music_day",
		camera = { from = { -70, 6, 0 }, to = { -25, 6, 0 }, at = { 60, 4, 0 } },
		cues = { { at = 0.4, text = "Kessler. A loud little lake town.", style = "caption" } },
	},
	{
		id = "juno",
		duration = 3,
		camera = { from = { -146, 20, 2 }, to = { -149, 19.5, 5 }, at = { -156.8, 19, 12.4 } },
		cues = { { at = 0.3, text = "Juno always leaves first.", style = "caption" } },
	},
	{
		id = "theo",
		duration = 3,
		camera = { from = { 114, 6, -1 }, to = { 110, 5.5, 2 }, at = { 100.8, 4.5, 11 } },
		cues = { { at = 0.3, text = "Theo smiles for everyone. Almost.", style = "caption" } },
	},
	{
		id = "priya",
		duration = 3,
		camera = { from = { -8, 7, -38 }, to = { -12, 6.5, -42 }, at = { -23.8, 4, -52 } },
		cues = { { at = 0.3, text = "Priya has to be the best. At all of it.", style = "caption" } },
	},
	{
		id = "arcade",
		duration = 3,
		camera = { from = { 152, 6, 8 }, to = { 148, 5.5, 5 }, at = { 140, 4, -8 } },
		cues = { { at = 0.3, text = "The arcade gets quieter every week.", style = "caption" } },
	},
	{
		id = "billboard",
		duration = 4,
		camera = {
			from = { 130, 8, 16 },
			to = { 135, 7, 10 },
			at = { 140, 24, -42 },
			atTo = { 140, 27, -42 },
		},
		cues = { { at = 0.4, text = "And somebody new just moved in.", style = "caption" } },
	},
	{
		id = "frontDoor",
		duration = 5,
		camera = { from = { 120, 6, 0 }, to = { 98, 5.5, 0 }, at = { 84, 5, 0 } },
		cues = { { at = 1, text = "DAY 1. KESSLER ACADEMY.", style = "card" } },
	},
	{
		id = "classroom",
		duration = 9,
		evening = true,
		music = "none",
		camera = { from = { 0, 6, -22 }, to = { 0, 8, -42 }, at = { 0, 9, -55 }, atTo = { 0, 10.7, -55 } },
		cues = {
			{ at = 0.5, text = "5:59 PM. Everyone's gone home.", style = "caption" },
			{ at = 3.5, sound = "bell_after" },
			{ at = 4.5, text = "But you look up.", style = "caption" },
			{ at = 6.5, text = "AFTERBELL", style = "title" },
		},
		flicker = true,
	},
	{
		id = "drop",
		duration = 8,
		screen = "underside",
		music = "music_underside",
		words = {
			"don't leave",
			"not good enough",
			"just stay quiet",
			"I'm fine",
			"they'll laugh",
			"smile anyway",
			"don't make it weird",
			"try harder",
		},
		cues = {
			{ at = 0.1, sound = "drop" },
			{ at = 2.5, text = "Under the school, everything people bury", style = "card" },
			{ at = 4.5, text = "builds a world of its own.", style = "card" },
		},
	},
	{
		id = "hollow",
		duration = 7,
		screen = "hollow",
		music = "music_boss",
		cues = {
			{ at = 3, text = "And some of it grows teeth.", style = "card" },
		},
	},
	{
		id = "spark",
		duration = 7,
		screen = "spark",
		music = "none",
		cues = {
			{ at = 1.2, text = "WHO ARE YOU,", style = "slam" },
			{ at = 2.8, text = "WHEN NOBODY'S WATCHING?", style = "slam" },
		},
	},
}

return Intro
