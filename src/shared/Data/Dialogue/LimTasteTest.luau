--!strict
-- Mrs. Lim casual hangout: another taste test.

local LimTasteTest = {
	id = "LimTasteTest",
	title = "Another taste test",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = { "Quick! Taste this before it gets cold. Dumplings. Try one." },
			options = {
				{
					text = "Delicious. What's in them?",
					next = "what",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "These would sell out in minutes.",
					next = "sell",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "One? I thought you said 'try ten.'",
					next = "ten",
					silly = true,
					effects = { bond = { Lim = 3 } },
				},
			},
		},
		what = {
			speaker = "Lim",
			lines = { "Cabbage, ginger, and a secret. The secret is patience." },
			next = "mid",
		},
		sell = {
			speaker = "Lim",
			lines = { "You think so? You always think so. I'm starting to believe you." },
			next = "mid",
		},
		ten = {
			speaker = "Lim",
			lines = { "Ten! Fine. But you're washing the plate." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = { "You know, it's nice having someone to cook for again." },
			options = {
				{
					text = "It's nice having someone cook for me.",
					next = "nice",
					effects = { stats = { Heart = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Same time tomorrow?",
					next = "tomorrow",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "I'll bring my appetite. It's very big.",
					next = "appetite",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 3 } },
				},
			},
		},
		nice = {
			speaker = "Lim",
			lines = { "Then we both win." },
		},
		tomorrow = {
			speaker = "Lim",
			lines = { "Same time tomorrow. I'll make something new." },
		},
		appetite = {
			speaker = "Lim",
			lines = { "I've seen it. It's enormous." },
		},
	},
}

return LimTasteTest
