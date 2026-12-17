--!strict
-- Plays after a hangout with Priya when your Bond is high enough for her to join, but you haven't beaten
-- the world 1 boss yet (Isaac: she joins after the Lonely Jukebox). A hint, no choices, no points.

local PriyaNotYet = {
	id = "PriyaNotYet",
	title = "Something's waiting",
	cast = { "Priya", "Narrator" },
	start = "buzz",
	nodes = {
		buzz = {
			speaker = "Narrator",
			lines = {
				"Priya's clipboard flickers with a faint gold light, then goes still.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			lines = {
				"Did my clipboard just glow? Weird. It's been doing that lately.",
				"Like something's waiting for me. Just... not yet.",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = { "Maybe she'll be ready once the song in the Underside finally stops." },
		},
	},
}

return PriyaNotYet
