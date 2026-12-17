--!strict
-- Rosa story beat at rank 2: a painting she finished when she was seven.

local RosaRank2 = {
	id = "RosaRank2",
	title = "The purple horse",
	cast = { "Rosa" },
	start = "photo",
	nodes = {
		photo = {
			speaker = "Rosa",
			lines = {
				"Okay, don't laugh. This is the last thing I ever finished.",
				"I was seven. It's a horse. It's purple. It has six legs.",
			},
			options = {
				{
					text = "Six legs means it's extra fast. I love it.",
					next = "fast",
					effects = { bond = { Rosa = 6 } },
				},
				{
					text = "The colors are really bold.",
					next = "bold",
					effects = { stats = { Style = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "Can it do a horse kick with all six?",
					next = "kick",
					silly = true,
					effects = { bond = { Rosa = 4 } },
				},
			},
		},
		fast = {
			speaker = "Rosa",
			lines = { "That's exactly what seven-year-old me said! Nobody else ever got it." },
			next = "fun",
		},
		bold = {
			speaker = "Rosa",
			lines = { "Yeah. I used every purple in the box. I didn't care if it matched." },
			next = "fun",
		},
		kick = {
			speaker = "Rosa",
			lines = { "A six-way kick. Devastating. Okay, now I'm laughing." },
			next = "fun",
		},
		fun = {
			speaker = "Rosa",
			lines = {
				"Back then I painted because it was fun. I didn't think about good or bad.",
				"When did that stop?",
			},
			options = {
				{
					text = "Maybe it can be fun again.",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 5 } },
				},
				{
					text = "Maybe when people started grading it?",
					effects = { stats = { Smarts = 1 }, bond = { Rosa = 4 } },
				},
			},
		},
	},
}

return RosaRank2
