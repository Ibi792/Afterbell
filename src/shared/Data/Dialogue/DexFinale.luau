--!strict
-- Dex's finale (rank 5): the science fair, and best friends.

local DexFinale = {
	id = "DexFinale",
	title = "Version two",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = {
				"Version two won second place at the science fair! It high-fives AND fist bumps!",
				"A judge said it was the most joyful robot she'd ever seen. JOYFUL.",
			},
			options = {
				{
					text = "Second place is huge, Dex!",
					next = "huge",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Joyful. That's the best review a robot can get.",
					next = "joyful",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Who won first? I'll fight them. Politely.",
					next = "fight",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Dex = 5 } },
				},
			},
		},
		huge = {
			speaker = "Dex",
			lines = { "It's huge! I have a ribbon! Bolt is wearing it!" },
			next = "mid",
		},
		joyful = {
			speaker = "Dex",
			lines = { "Joyful. I'm putting it on the next version's box." },
			next = "mid",
		},
		fight = {
			speaker = "Dex",
			lines = { "A girl with a volcano. It was a really good volcano. We're friends now." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = {
				"You were the first person I showed an idea to without being scared. That changed everything.",
				"You're my best friend. Bolt says you're his best friend too. He's very sure.",
			},
			options = {
				{
					text = "Best friends. Beep boop.",
					next = "beep",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "What's version three going to do?",
					next = "v3",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Can Bolt be the best man at my future wedding?",
					next = "wedding",
					silly = true,
					effects = { bond = { Dex = 5 } },
				},
			},
		},
		beep = {
			speaker = "Dex",
			lines = { "Beep boop! That means best friends. I programmed it." },
		},
		v3 = {
			speaker = "Dex",
			lines = { "Hugs. Very gentle ones. Tested on a pillow first." },
		},
		wedding = {
			speaker = "Dex",
			lines = { "He'd wear a tiny bow tie. Yes. Absolutely yes." },
		},
	},
}

return DexFinale
