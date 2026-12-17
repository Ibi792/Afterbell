--!strict
-- Meeting Dex. Needs Smarts rank 1.

local DexIntro = {
	id = "DexIntro",
	title = "Bolt",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = {
				"Oh! You understood the gear ratio thing? Nobody ever understands the gear ratio thing.",
				"I'm Dex. This is Bolt. He's a robot. Obviously. He's shy.",
			},
			options = {
				{
					text = "Hi, Bolt. Nice to meet you.",
					next = "hi",
					effects = { stats = { Heart = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Did you build him yourself?",
					next = "built",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Bolt, blink twice if Dex is keeping you here.",
					next = "blink",
					silly = true,
					effects = { bond = { Dex = 3 } },
				},
			},
		},
		hi = {
			speaker = "Dex",
			lines = { "He beeped! That means he likes you. Or he's low on battery. Probably likes you." },
			next = "mid",
		},
		built = {
			speaker = "Dex",
			lines = { "Every bolt. That's why he's named Bolt. I'm not good at names." },
			next = "mid",
		},
		blink = {
			speaker = "Dex",
			lines = {
				"He blinked three times. That's not a thing. You broke him. Just kidding, that's his laugh.",
			},
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = {
				"I build stuff in here after school. Alone. It's quieter. Nobody laughs at your ideas when nobody's here.",
			},
			options = {
				{
					text = "I wouldn't laugh. I want to hear them.",
					next = "hear",
					effects = { stats = { Heart = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Your ideas are clearly working. Look at Bolt.",
					next = "working",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "I'd only laugh if the idea was a robot that tells jokes.",
					next = "jokes",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 3 } },
				},
			},
		},
		hear = {
			speaker = "Dex",
			lines = { "Really? Okay. Come back sometime. I've got like a hundred." },
		},
		working = {
			speaker = "Dex",
			lines = { "Bolt only falls over twice a day now. That's huge progress." },
		},
		jokes = {
			speaker = "Dex",
			lines = { "That's literally idea number forty-seven. Come back, I'll show you." },
		},
	},
}

return DexIntro
