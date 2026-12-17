--!strict
-- Plays when you try to meet Dex before your Smarts is rank 1. No time used.

local DexNotYet = {
	id = "DexNotYet",
	title = "Not yet",
	cast = { "Dex", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Dex",
			lines = {
				"The servo torque is too high, so if I swap the gear ratio... oh. Sorry. Were you saying something?",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"You nod like you understood that. You did not understand that.",
				"(Raise your Smarts to rank 1 to keep up with Dex.)",
			},
		},
	},
}

return DexNotYet
