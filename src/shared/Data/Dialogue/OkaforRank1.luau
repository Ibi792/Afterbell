--!strict
-- Ms. Okafor story beat at rank 1: the overdue book she keeps for a former student.

local OkaforRank1 = {
	id = "OkaforRank1",
	title = "The overdue book",
	cast = { "Okafor" },
	start = "book",
	nodes = {
		book = {
			speaker = "Okafor",
			lines = {
				"See this? A field guide to clouds. Overdue by twelve years.",
				"A student named Marcus never returned it. I keep it on my desk anyway.",
			},
			options = {
				{
					text = "Why keep it there?",
					next = "why",
					effects = { bond = { Okafor = 6 } },
				},
				{
					text = "Twelve years! What's the late fee on that?",
					next = "fee",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 3 } },
				},
				{
					text = "Maybe Marcus became a cloud.",
					next = "cloud",
					silly = true,
					effects = { bond = { Okafor = 4 } },
				},
			},
		},
		why = {
			speaker = "Okafor",
			lines = {
				"He came in every lunch. Said the library was the only quiet place in school.",
				"Then he graduated, and the book came back with a thank-you note. I never shelved it.",
			},
			next = "later",
		},
		fee = {
			speaker = "Okafor",
			lines = { "About forty dollars. I waived it. He sent a thank-you note instead. Fair trade." },
			next = "later",
		},
		cloud = {
			speaker = "Okafor",
			lines = { "Ha! Close. He's a weather reporter now. So, cloud adjacent." },
			next = "later",
		},
		later = {
			speaker = "Okafor",
			lines = { "I wonder if anyone today needs a quiet place like he did." },
			options = {
				{
					text = "I bet they do. They just don't know it's here.",
					effects = { bond = { Okafor = 5 } },
				},
				{
					text = "I do, sometimes.",
					effects = { stats = { Heart = 1 }, bond = { Okafor = 4 } },
				},
			},
		},
	},
}

return OkaforRank1
