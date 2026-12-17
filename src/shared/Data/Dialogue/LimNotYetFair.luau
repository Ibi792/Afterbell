--!strict
-- Plays at rank 3 with Mrs. Lim until your Nerve is rank 2. No time used.

local LimNotYetFair = {
	id = "LimNotYetFair",
	title = "Not yet",
	cast = { "Lim", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Lim",
			lines = { "The school fair sign-up sheet is right there. I keep walking past it. Twice today." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"She needs someone brave enough to walk her up to it. You're not quite there yet.",
				"(Raise your Nerve to rank 2 to help her.)",
			},
		},
	},
}

return LimNotYetFair
