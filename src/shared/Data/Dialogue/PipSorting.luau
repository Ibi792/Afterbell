--!strict
-- Pip casual hangout: sorting the weirdest lost items. Plays between story beats and after the finale.

local PipSorting = {
	id = "PipSorting",
	title = "Weird stuff bin",
	cast = { "Pip" },
	start = "bin",
	nodes = {
		bin = {
			speaker = "Pip",
			lines = {
				"Sorting day! Today's weirdest find: one single rubber duck. Which pile does it go in?",
			},
			options = {
				{
					text = "Bath supplies, obviously.",
					next = "bath",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Its own pile. It's special.",
					next = "special",
					effects = { stats = { Heart = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Give it a tiny hat and make it desk manager.",
					next = "manager",
					silly = true,
					effects = { bond = { Pip = 5 } },
				},
			},
		},
		bath = {
			speaker = "Pip",
			lines = { "Logical. But there are no other bath supplies. So it's a pile of one. Lonely duck." },
		},
		special = {
			speaker = "Pip",
			lines = { "Its own pile. I love that. I'm labeling it 'VIP: Very Important Duck.'" },
		},
		manager = {
			speaker = "Pip",
			lines = { "Desk Manager Duck. He's already doing a better job than the vice principal." },
		},
	},
}

return PipSorting
