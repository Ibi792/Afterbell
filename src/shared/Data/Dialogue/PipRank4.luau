--!strict
-- Pip story beat at rank 4: the "Found it!" board, and someone says thanks by name.

local PipRank4 = {
	id = "PipRank4",
	title = "Found it!",
	cast = { "Pip", "Narrator" },
	start = "board",
	nodes = {
		board = {
			speaker = "Pip",
			lines = {
				"Okay. We made it. The Found It! board. Every lost thing gets a photo and a fun fact.",
				"Do you think anyone will even look at it?",
			},
			options = {
				{
					text = "It's the best board in the whole school.",
					next = "best",
					effects = { bond = { Pip = 7 } },
				},
				{
					text = "The fun facts are genius. People love fun facts.",
					next = "facts",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 5 } },
				},
				{
					text = "The rubber duck photo is a masterpiece.",
					next = "duck",
					silly = true,
					effects = { bond = { Pip = 5 } },
				},
			},
		},
		best = {
			speaker = "Pip",
			lines = { "The BEST board? Okay, I'm gonna be smiling all day now. Great. Thanks." },
			next = "visitor",
		},
		facts = {
			speaker = "Pip",
			lines = { "The spoon's fun fact is that it's been to space. That one's made up. Don't tell." },
			next = "visitor",
		},
		duck = {
			speaker = "Pip",
			lines = { "I took eleven photos of the duck. He has a good side. Both sides." },
			next = "visitor",
		},
		visitor = {
			speaker = "Narrator",
			lines = {
				"A kid stops at the board and gasps. 'My headphones! I've been looking everywhere!'",
				"They grab them and turn around. 'Thanks, Pip!'",
			},
			next = "name",
		},
		name = {
			speaker = "Pip",
			lines = { "They said my name. They said my NAME. Did you hear that? You heard that, right?" },
			options = {
				{
					text = "I heard it! You did that, Pip.",
					effects = { stats = { Heart = 1 }, bond = { Pip = 6 } },
				},
				{
					text = "Get used to it. Everyone's gonna know you now.",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 5 } },
				},
			},
		},
	},
}

return PipRank4
