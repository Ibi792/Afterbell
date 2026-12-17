--!strict
-- Plays when you try to meet Mrs. Lim before your Nerve is rank 1. No time used.

local LimNotYet = {
	id = "LimNotYet",
	title = "Not yet",
	cast = { "Lim", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Lim",
			lines = { "Next! Oh, are you in line, dear? No? Okay, okay." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"You want to say hi, but the line behind you is long and everyone's watching. You lose your nerve.",
				"(Raise your Nerve to rank 1 and you might speak up.)",
			},
		},
	},
}

return LimNotYet
