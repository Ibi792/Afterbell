--!strict
-- First talk with Theo Banks. Loud, funny, and a little too quick with a joke.
-- Meeting him sets "metTheo". After that he opens with a short "catch me after school" chat with no gains.

local TheoIntro = {
	id = "TheoIntro",
	title = "Best jokes in school",
	cast = { "Theo" },
	start = "hello",
	starts = {
		{ ifFlag = "metTheo", node = "hiAgain" },
	},
	nodes = {
		hello = {
			speaker = "Theo",
			lines = {
				"Yo! New kid! Theo Banks. Best jokes in school, ask anyone.",
				"Okay, don't actually ask anyone.",
			},
			options = {
				{
					text = "Nice to meet you, Theo.",
					next = "joke",
					effects = { stats = { Heart = 1 }, bond = { Theo = 2 } },
				},
				{
					text = "Prove it. Tell me your best joke.",
					next = "joke",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 2 } },
				},
				{
					text = "I only laugh at knock-knock jokes. House rules.",
					next = "knock",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		knock = {
			speaker = "Theo",
			lines = {
				"Knock knock.",
				"...Wait, you're supposed to say who's there. You know what, I'll work on it.",
			},
			next = "bye",
		},
		joke = {
			speaker = "Theo",
			lines = {
				"Why did the scarecrow win an award? He was outstanding in his field.",
				"...That one usually kills. Tough crowd.",
			},
			options = {
				{
					text = "It was good! I'm just slow today.",
					next = "bye",
					effects = { stats = { Heart = 1 }, bond = { Theo = 2 } },
				},
				{
					text = "Honestly? Kind of an old one.",
					next = "honest",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 2 } },
				},
				{
					text = "I'm out standing in MY field right now.",
					next = "bye",
					silly = true,
					effects = { bond = { Theo = 2 } },
				},
			},
		},
		honest = {
			speaker = "Theo",
			lines = { "Ouch. Okay. Fair.", "Nobody ever tells me that. It's kind of nice, weirdly." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = { "Catch me after school sometime. I'm working on new material." },
			effects = { bond = { Theo = 2 }, setFlags = { "metTheo" } },
		},

		hiAgain = {
			speaker = "Theo",
			lines = { "My favorite audience! Come find me after school. Right now I'm busy looking cool." },
			options = {
				{ text = "See you then.", next = nil },
				{ text = "You're doing great at it.", next = "cool" },
				{ text = "Teach me to look cool. Start with my eyebrows.", next = "brows", silly = true },
			},
		},
		cool = {
			speaker = "Theo",
			lines = { "I know. I mean, thanks." },
		},
		brows = {
			speaker = "Theo",
			lines = { "Your eyebrows are already a ten. Don't touch them." },
		},
	},
}

return TheoIntro
