--!strict
-- Plays when you try to meet Ms. Okafor before your Smarts is rank 1. No time used.

local OkaforNotYet = {
	id = "OkaforNotYet",
	title = "Not yet",
	cast = { "Okafor", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Okafor",
			lines = { "Looking for something, dear? The comics are on the left. Mind the cart." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"She's polite, but she's already back to her returns.",
				"(Raise your Smarts to rank 1 and she might want to chat.)",
			},
		},
	},
}

return OkaforNotYet
