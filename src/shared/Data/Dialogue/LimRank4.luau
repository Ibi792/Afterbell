--!strict
-- Mrs. Lim, rank 4 story beat. Needs Nerve rank 2. You walk her to the fair sign-up sheet.

local LimRank4 = {
	id = "LimRank4",
	title = "The sign-up sheet",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = {
				"Okay. The sign-up sheet. It's right there. I've walked past it nine times.",
				"Walk with me? My knees are shaking. And not because of the knees.",
			},
			options = {
				{
					text = "I've got you. One step at a time.",
					next = "step",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Just write your name. That's all it is.",
					next = "name",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "I'll do a drumroll. Brrrrrr.",
					next = "drum",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 4 } },
				},
			},
		},
		step = {
			speaker = "Lim",
			lines = { "One step. Two steps. Oh, look at that. We're here." },
			next = "mid",
		},
		name = {
			speaker = "Lim",
			lines = { "Just my name. M. R. S. ... L. I. M. There. I did it." },
			next = "mid",
		},
		drum = {
			speaker = "Lim",
			lines = { "Okay, the drumroll is helping. Keep going. Louder." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = {
				"I signed it. I actually signed it! 'Lim's Noodles.' It looks real when it's written down.",
			},
			options = {
				{
					text = "It IS real. You did it.",
					next = "real",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Now we need a menu. Let's plan it.",
					next = "menu",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Can the stall have a mascot? A dancing noodle?",
					next = "mascot",
					silly = true,
					effects = { bond = { Lim = 4 } },
				},
			},
		},
		real = {
			speaker = "Lim",
			lines = { "I did it. I can't stop smiling. My face hurts." },
		},
		menu = {
			speaker = "Lim",
			lines = { "A menu! Three dishes. No, four. No, three. Help me decide later, okay?" },
		},
		mascot = {
			speaker = "Lim",
			lines = { "A dancing noodle. You're hired. Unpaid, but there's soup." },
		},
	},
}

return LimRank4
