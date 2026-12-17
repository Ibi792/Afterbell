--!strict
-- Ms. Okafor casual hangout: her riddle of the day.

local OkaforRiddle = {
	id = "OkaforRiddle",
	title = "Riddle of the day",
	cast = { "Okafor" },
	start = "riddle",
	nodes = {
		riddle = {
			speaker = "Okafor",
			lines = {
				"Riddle of the day: I have pages but I'm not a book, and I have a spine but I'm not you. What am I?",
			},
			options = {
				{
					text = "A notebook?",
					next = "close",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 4 } },
				},
				{
					text = "A really flat dinosaur.",
					next = "dino",
					silly = true,
					effects = { bond = { Okafor = 5 } },
				},
				{
					text = "I give up. What is it?",
					next = "answer",
					effects = { stats = { Heart = 1 }, bond = { Okafor = 4 } },
				},
			},
		},
		close = {
			speaker = "Okafor",
			lines = { "Very close! It's a zine. Pages, a stapled spine, and no library card needed." },
		},
		dino = {
			speaker = "Okafor",
			lines = { "Wrong, but I'd check that dinosaur out immediately." },
		},
		answer = {
			speaker = "Okafor",
			lines = { "A zine! Giving up is allowed here. Asking is how you learn things." },
		},
	},
}

return OkaforRiddle
