--!strict
-- Mrs. Lim's finale (rank 5): the fair stall is a hit. Best friends.

local LimFinale = {
	id = "LimFinale",
	title = "Lim's Noodles",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = {
				"The line went all the way past the gym! We sold out in an hour!",
				"A first-year cried because the soup tasted like his grandma's. I almost cried too. Okay, I did cry.",
			},
			options = {
				{
					text = "I knew they'd love it.",
					next = "knew",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Your grandmother would be so proud.",
					next = "grandma",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Did the dancing noodle show up?",
					next = "noodle",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 5 } },
				},
			},
		},
		knew = {
			speaker = "Lim",
			lines = { "You did know. You knew before I did." },
			next = "mid",
		},
		grandma = {
			speaker = "Lim",
			lines = { "She'd say the broth needed more ginger. But yes. She'd be proud." },
			next = "mid",
		},
		noodle = {
			speaker = "Lim",
			lines = { "It was you in a yellow raincoat. Don't think I didn't notice." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = {
				"It's not too late. It was never too late. I just needed someone to walk me to the sign-up sheet.",
				"Thank you, sweetie. You're my best customer and my best friend.",
			},
			options = {
				{
					text = "Best friends. And best noodles.",
					next = "best",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "What's next? A real stand by the river?",
					next = "next",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Can I get a lifetime noodle pass?",
					next = "pass",
					silly = true,
					effects = { bond = { Lim = 5 } },
				},
			},
		},
		best = {
			speaker = "Lim",
			lines = { "Best friends and best noodles. I'm putting that on the sign." },
		},
		next = {
			speaker = "Lim",
			lines = { "By the river. Like grandma. Maybe someday. For real this time." },
		},
		pass = {
			speaker = "Lim",
			lines = { "Lifetime pass. Laminated. With your name on it." },
		},
	},
}

return LimFinale
