--!strict
-- Dex casual hangout: tinkering together.

local DexTinker = {
	id = "DexTinker",
	title = "Tinkering",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = { "Hand me the tiny screwdriver? No, the TINY one. Smaller. Smaller. Yes!" },
			options = {
				{
					text = "Here you go.",
					next = "here",
					effects = { stats = { Heart = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "What are we fixing?",
					next = "what",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "That's not a screwdriver. That's a toothpick.",
					next = "toothpick",
					silly = true,
					effects = { bond = { Dex = 3 } },
				},
			},
		},
		here = {
			speaker = "Dex",
			lines = { "Perfect. You'd make a great lab assistant." },
			next = "mid",
		},
		what = {
			speaker = "Dex",
			lines = { "Bolt's left wheel. He keeps turning in circles. He says it's dancing." },
			next = "mid",
		},
		toothpick = {
			speaker = "Dex",
			lines = { "...It IS a toothpick. Huh. It works though." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = { "Tinkering's better with company. The quiet used to be nice. Now it's just quiet." },
			options = {
				{
					text = "I'll come by more often.",
					next = "often",
					effects = { stats = { Heart = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Next time I'll bring snacks.",
					next = "snacks",
					effects = { stats = { Nerve = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Bolt can be the DJ. Beep music.",
					next = "dj",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 3 } },
				},
			},
		},
		often = {
			speaker = "Dex",
			lines = { "Promise? Bolt's recording that." },
		},
		snacks = {
			speaker = "Dex",
			lines = { "Nothing sticky. Bolt has had a bad experience with jam." },
		},
		dj = {
			speaker = "Dex",
			lines = { "He only knows one song. It's beeps. He's very proud of it." },
		},
	},
}

return DexTinker
