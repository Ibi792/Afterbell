--!strict
-- Plays when you try to meet Pip before your Heart is rank 1. No time used.

local PipNotYet = {
	id = "PipNotYet",
	title = "Not yet",
	cast = { "Pip", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Pip",
			lines = { "Um. Did you lose something? No? Okay. Cool. Bye." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"Pip shrinks into their hoodie. You might need to come across a little kinder.",
				"(Raise your Heart to rank 1 and Pip might open up.)",
			},
		},
	},
}

return PipNotYet
