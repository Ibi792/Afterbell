--!strict
-- Pip story beat at rank 2: the box of unclaimed treasures.

local PipRank2 = {
	id = "PipRank2",
	title = "Unclaimed treasures",
	cast = { "Pip" },
	start = "box",
	nodes = {
		box = {
			speaker = "Pip",
			lines = {
				"Okay, I've never shown anyone this. The box of unclaimed treasures.",
				"Stuff nobody came back for. I made up a story for every single one.",
			},
			options = {
				{
					text = "Tell me the stories. All of them.",
					next = "stories",
					effects = { bond = { Pip = 6 } },
				},
				{
					text = "You remember where each one was found?",
					next = "memory",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Is there a sword in there? Please say sword.",
					next = "sword",
					silly = true,
					effects = { bond = { Pip = 4 } },
				},
			},
		},
		stories = {
			speaker = "Pip",
			lines = {
				"This glove belonged to a knight who only needed one hand. This spoon? Retired astronaut.",
				"Nobody ever asked before. I talk too fast, sorry.",
			},
			next = "why",
		},
		memory = {
			speaker = "Pip",
			lines = { "Every one. Gym, Tuesday. Library, raining. Cafeteria, under the taco table." },
			next = "why",
		},
		sword = {
			speaker = "Pip",
			lines = { "No sword. But there's a plastic trumpet. I call it the Sword of Noise." },
			next = "why",
		},
		why = {
			speaker = "Pip",
			lines = { "I guess I like that they're waiting for someone. Like they still matter." },
			options = {
				{
					text = "They matter because you look after them.",
					effects = { stats = { Heart = 1 }, bond = { Pip = 5 } },
				},
				{
					text = "Kind of like you, waiting at the desk.",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 4 } },
				},
			},
		},
	},
}

return PipRank2
