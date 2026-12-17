--!strict
-- Plays at rank 3 with Dex until your Smarts is rank 2. No time used.

local DexNotYetClub = {
	id = "DexNotYetClub",
	title = "Not yet",
	cast = { "Dex", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Dex",
			lines = {
				"I want to show my robot at the science club. But what if they ask questions I can't answer?",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"He needs a study buddy who can help him prep. You're not quite ready yet.",
				"(Raise your Smarts to rank 2 to help him get ready.)",
			},
		},
	},
}

return DexNotYetClub
