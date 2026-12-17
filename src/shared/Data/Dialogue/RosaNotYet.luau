--!strict
-- Plays when you try to meet Rosa before your Style is rank 1. No time used.

local RosaNotYet = {
	id = "RosaNotYet",
	title = "Not yet",
	cast = { "Rosa", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Rosa",
			lines = { "Mm-hm. Cool. Sorry, I'm in the zone." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"Rosa flips her sketchbook shut. She doesn't think you'd get it.",
				"(Raise your Style to rank 1 and she might open up.)",
			},
		},
	},
}

return RosaNotYet
