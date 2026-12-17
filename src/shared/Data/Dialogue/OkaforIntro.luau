--!strict
-- Meeting Ms. Okafor (side Bond, rank 1). The librarian, retiring at the end of the year.

local OkaforIntro = {
	id = "OkaforIntro",
	title = "The librarian",
	cast = { "Okafor", "Narrator" },
	start = "notice",
	nodes = {
		notice = {
			speaker = "Narrator",
			lines = {
				"The librarian is shelving books by the hallway. She's humming and talking to them.",
				'"Back you go. Nobody read you this year either, did they?"',
			},
			options = {
				{
					text = "Need a hand with those?",
					next = "help",
					effects = { bond = { Okafor = 4 } },
				},
				{
					text = "Which one's the most interesting?",
					next = "fact",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 3 } },
				},
				{
					text = "Do the books ever talk back?",
					next = "talk",
					silly = true,
					effects = { bond = { Okafor = 3 } },
				},
			},
		},
		help = {
			speaker = "Okafor",
			lines = { "Oh! A volunteer. Rare as a first edition. Here, you take the H through M." },
			next = "name",
		},
		fact = {
			speaker = "Okafor",
			lines = { "This one says octopuses have three hearts. I'd need all three to finish this cart." },
			next = "name",
		},
		talk = {
			speaker = "Okafor",
			lines = { "Only the dictionaries. And they never let you finish a sentence." },
			next = "name",
		},
		name = {
			speaker = "Okafor",
			lines = {
				"I'm Ms. Okafor. Librarian here for thirty-one years. Retiring this spring.",
				"I just hope somebody still visits once I'm gone.",
			},
			options = {
				{
					text = "I'll visit. I like it here.",
					next = "bye",
					effects = { stats = { Heart = 1 }, bond = { Okafor = 4 } },
				},
				{
					text = "Maybe we can get more kids to come.",
					next = "more",
					effects = { stats = { Nerve = 1 }, bond = { Okafor = 4 } },
				},
			},
		},
		bye = {
			speaker = "Okafor",
			lines = { "Well. That's the nicest overdue notice I've ever gotten. Come by anytime." },
		},
		more = {
			speaker = "Okafor",
			lines = { "Ambitious. I like ambitious. Come back after school and we'll talk strategy." },
		},
	},
}

return OkaforIntro
