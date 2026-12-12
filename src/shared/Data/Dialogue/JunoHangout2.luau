--!strict
-- Juno's second after school hangout. She opens up about always leaving first.
-- Repeats after this until more hangout scenes are written.

local JunoHangout2 = {
	id = "JunoHangout2",
	title = "Leaving first",
	cast = { "Juno" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Juno",
			lines = { "Hey. You came back.", "Most people don't. Come back, I mean." },
			options = {
				{
					text = "Of course I came back.",
					next = "talk",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "You're stuck with me now.",
					next = "talk",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Is this spot haunted? Spots are often haunted.",
					next = "haunted",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		haunted = {
			speaker = "Juno",
			lines = { "Only by me. Boo." },
			next = "talk",
		},
		talk = {
			speaker = "Juno",
			lines = {
				"Can I tell you something? I've switched schools twice before this one.",
				"Every time, I left before anyone could miss me. Saved them the trouble.",
			},
			options = {
				{
					text = "Moving around sounds really hard.",
					next = "hard",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "I'd notice if you left.",
					next = "notice",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "I'd make a missing poster. With glitter.",
					next = "poster",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Juno = 3 } },
				},
			},
		},
		hard = {
			speaker = "Juno",
			lines = { "Yeah. It's tiring, starting over every time." },
			next = "bye",
		},
		notice = {
			speaker = "Juno",
			lines = { "...You would, wouldn't you." },
			next = "bye",
		},
		poster = {
			speaker = "Juno",
			lines = { "Glitter. Of course. You're ridiculous.", "Thanks, though. Really." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "Okay, enough feelings for one day.", "Same spot next time. I mean it." },
			effects = { bond = { Juno = 2 } },
		},
	},
}

return JunoHangout2
