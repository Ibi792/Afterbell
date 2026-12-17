--!strict
-- Grandpa Joe, rank 2 story beat. He's learning to send emojis.

local JoeRank2 = {
	id = "JoeRank2",
	title = "Smiley faces",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Kiddo, help. Mia sent me a little yellow face with hearts for eyes. What does it MEAN?",
			},
			options = {
				{
					text = "It means she loves something. Maybe you.",
					next = "means",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Send one back! Let's pick one.",
					next = "send",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "It means she wants a pony. Every emoji means that.",
					next = "pony",
					silly = true,
					effects = { bond = { Joe = 4 } },
				},
			},
		},
		means = {
			speaker = "Joe",
			lines = { "Loves me? From one little face? Well, I'll be." },
			next = "mid",
		},
		send = {
			speaker = "Joe",
			lines = { "Okay. Okay. Which one is a thumbs up? This one? That's a fist. Oh no." },
			next = "mid",
		},
		pony = {
			speaker = "Joe",
			lines = { "She does want a pony. You might be right." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"There. I sent a thumbs up and a sun. And a... what's this one? An eggplant? I meant the sun.",
			},
			options = {
				{
					text = "That's okay. She'll think it's funny.",
					next = "funny",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Let's make you a cheat sheet of the good ones.",
					next = "cheat",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Eggplant is a great vegetable. Bold choice.",
					next = "bold",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 4 } },
				},
			},
		},
		funny = {
			speaker = "Joe",
			lines = { "She sent back fifteen laughing faces. I think that's good?" },
		},
		cheat = {
			speaker = "Joe",
			lines = { "A cheat sheet! I'll laminate it. I laminate everything." },
		},
		bold = {
			speaker = "Joe",
			lines = { "I'm a bold man. Always have been." },
		},
	},
}

return JoeRank2
