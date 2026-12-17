--!strict
-- Meeting Mrs. Lim. Needs Nerve rank 1. Sets the seen flag (met) when it ends.

local LimIntro = {
	id = "LimIntro",
	title = "The lunch lady",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = {
				"Oh! A student at my counter after school? That never happens.",
				"Here, try this. It's a noodle soup I've been working on. Don't tell the principal.",
			},
			options = {
				{
					text = "Wow. This is really good.",
					next = "good",
					effects = { stats = { Heart = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Why are you cooking after school?",
					next = "why",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Can I get a large? And a second large?",
					next = "large",
					silly = true,
					effects = { bond = { Lim = 3 } },
				},
			},
		},
		good = {
			speaker = "Lim",
			lines = {
				"Really? You're not just being nice? Kids usually say the tater tots are the best thing here.",
			},
			next = "mid",
		},
		why = {
			speaker = "Lim",
			lines = { "Practice. For... nothing. Just a silly dream. Never mind." },
			next = "mid",
		},
		large = {
			speaker = "Lim",
			lines = { "Ha! Growing kid. Okay, okay. One more ladle." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = {
				"I'm Mrs. Lim. Twenty years at this counter. You're the transfer student, right? Everybody's talking.",
			},
			options = {
				{
					text = "Twenty years? You must know everyone.",
					next = "everyone",
					effects = { stats = { Heart = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "What's the silly dream?",
					next = "dream",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Everybody's talking? Is it about my hair?",
					next = "hair",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 3 } },
				},
			},
		},
		everyone = {
			speaker = "Lim",
			lines = {
				"Everyone's favorite snack. Not everyone's name. Funny how that goes. Come back sometime.",
			},
		},
		dream = {
			speaker = "Lim",
			lines = { "Maybe I'll tell you another day. If you come back. You'll come back?" },
		},
		hair = {
			speaker = "Lim",
			lines = { "It's about your hair. Just kidding. Come back tomorrow, I'll make dumplings." },
		},
	},
}

return LimIntro
