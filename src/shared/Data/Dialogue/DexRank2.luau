--!strict
-- Dex, rank 2 story beat. Building the high-five robot together.

local DexRank2 = {
	id = "DexRank2",
	title = "High five",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = { "Okay, high-five robot, version one! Hold your hand up. Ready?" },
			options = {
				{
					text = "Ready!",
					next = "ready",
					effects = { stats = { Nerve = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Wait, how hard does it high-five?",
					next = "hard",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Can I wear oven mitts? For safety.",
					next = "mitts",
					silly = true,
					effects = { bond = { Dex = 4 } },
				},
			},
		},
		ready = {
			speaker = "Dex",
			lines = { "Three, two, one... SLAP. It worked! It actually worked!" },
			next = "mid",
		},
		hard = {
			speaker = "Dex",
			lines = { "Good question. Very gently. I tested it on a pillow. The pillow is fine." },
			next = "mid",
		},
		mitts = {
			speaker = "Dex",
			lines = { "Safety first! Okay. Three, two, one... SLAP. Perfect. Very fluffy high-five." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = { "That's the first time I built something WITH somebody. It was way more fun." },
			options = {
				{
					text = "We make a good team.",
					next = "team",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Version two next week?",
					next = "v2",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Next, a robot that does a secret handshake.",
					next = "handshake",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 4 } },
				},
			},
		},
		team = {
			speaker = "Dex",
			lines = { "We do! Bolt agrees. He's beeping in a team way." },
		},
		v2 = {
			speaker = "Dex",
			lines = { "Version two! With fist bumps! I'm writing it down." },
		},
		handshake = {
			speaker = "Dex",
			lines = { "Idea number one hundred and one. You're on the team now." },
		},
	},
}

return DexRank2
