--!strict
-- Coach Dale story beat at rank 4: planning a just-for-fun field day.

local DaleRank4 = {
	id = "DaleRank4",
	title = "Field day plans",
	cast = { "Dale" },
	start = "plan",
	nodes = {
		plan = {
			speaker = "Dale",
			lines = {
				"Big idea. A field day. No scores. No laps. Just games. For fun!",
				"I drew up the plans. Forty-two arrows. I need a co-captain.",
			},
			options = {
				{
					text = "I'm in! What do you need?",
					next = "joinIn",
					effects = { bond = { Dale = 7 } },
				},
				{
					text = "Maybe fewer arrows? Keep it simple.",
					next = "simple",
					effects = { stats = { Smarts = 1 }, bond = { Dale = 5 } },
				},
				{
					text = "Can there be a backwards sack race?",
					next = "sack",
					silly = true,
					effects = { bond = { Dale = 5 } },
				},
			},
		},
		joinIn = {
			speaker = "Dale",
			lines = { "That's my co-captain! Okay, step one: posters. Step two: snacks. Step three: fun." },
			next = "nervous",
		},
		simple = {
			speaker = "Dale",
			lines = { "...Fair. I'll cut it down to thirty arrows. Okay, twenty. Okay, five." },
			next = "nervous",
		},
		sack = {
			speaker = "Dale",
			lines = { "A backwards sack race. You're a genius. It's going on the clipboard right now." },
			next = "nervous",
		},
		nervous = {
			speaker = "Dale",
			lines = { "What if nobody shows up, though? What if they still think I'm the yelling coach?" },
			options = {
				{
					text = "Then we tell everyone you changed. I'll help.",
					next = "tell",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 5 } },
				},
				{
					text = "They'll come. Fun is hard to say no to.",
					next = "fun",
					effects = { bond = { Dale = 6 } },
				},
			},
		},
		tell = {
			speaker = "Dale",
			lines = { "You'd do that? Okay. Okay! Field day is ON. Hands in! On three: FUN!" },
		},
		fun = {
			speaker = "Dale",
			lines = { "Fun is hard to say no to. Put that on a poster. Field day is ON!" },
		},
	},
}

return DaleRank4
