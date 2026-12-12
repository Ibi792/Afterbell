--!strict
-- First talk with Juno Vale, wherever she is hanging out that day. She's friendly but always halfway out the door.
-- Meeting her sets the "metJuno" flag. After that she opens with a short "you again" chat
-- that gives no points, so it can't be farmed. Real Bond scenes are the hangouts (Data/Hangouts).

-- Format is documented in Logic/Dialogue.luau. The Lune tests check every link and effect.

local JunoIntro = {
	id = "JunoIntro",
	title = "The transfer kid",
	cast = { "Juno" },
	start = "hello",
	starts = {
		{ ifFlag = "metJuno", node = "hiAgain" },
	},
	nodes = {
		hello = {
			speaker = "Juno",
			lines = {
				"Oh. Hey. You're the transfer kid, right?",
				"Most people never find this spot. Or they find it and leave.",
			},
			options = {
				{
					text = "Sorry, I can go if you want.",
					next = "stay",
					effects = { stats = { Heart = 1 }, bond = { Juno = 2 } },
				},
				{
					text = "It's a nice view. Mind if I stay?",
					next = "stay",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 2 } },
				},
				{
					text = "I followed a pigeon here. Long story.",
					next = "pigeon",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		pigeon = {
			speaker = "Juno",
			lines = {
				"Ha. Okay, that was actually funny.",
				"Tell the pigeon I said hi.",
			},
			next = "stay",
		},
		stay = {
			speaker = "Juno",
			lines = {
				"It's fine. Stay. I was about to head out anyway.",
				"I usually leave before things get... you know. Awkward.",
			},
			options = {
				{
					text = "We could just skip the awkward part.",
					next = "skip",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "That's okay. Maybe stay a bit next time?",
					next = "nextTime",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Awkward is my middle name. Legally.",
					next = "middleName",
					silly = true,
					effects = { bond = { Juno = 2 } },
				},
			},
		},
		skip = {
			speaker = "Juno",
			lines = { "Huh. Nobody's ever offered that before." },
			next = "music",
		},
		nextTime = {
			speaker = "Juno",
			lines = { "Maybe. No promises." },
			next = "music",
		},
		middleName = {
			speaker = "Juno",
			lines = { "That's a terrible middle name.", "...I kind of love it." },
			next = "music",
		},
		music = {
			speaker = "Juno",
			lines = { "Okay, quick test. What do you listen to when your day is bad?" },
			options = {
				{
					text = "Something loud, so I can't think.",
					next = "loud",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Something slow. It helps me sort it out.",
					next = "slow",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "The microwave beeping. Favorite band.",
					next = "microwave",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		loud = {
			speaker = "Juno",
			lines = { "Same. Turn it up until everything else goes quiet." },
			effects = { bond = { Juno = 2 } },
			next = "bye",
		},
		slow = {
			speaker = "Juno",
			lines = { "Huh. I never thought about it like that." },
			effects = { bond = { Juno = 2 } },
			next = "bye",
		},
		microwave = {
			speaker = "Juno",
			lines = { "The microwave. Okay. You're weird.", "Good weird." },
			effects = { bond = { Juno = 2 } },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "I gotta go. The skate spot gets busy later.", "See you around, transfer kid." },
			effects = { setFlags = { "metJuno" } },
		},

		hiAgain = {
			speaker = "Juno",
			lines = { "Oh, you again. This spot's getting crowded.", "That was a joke. Mostly." },
			options = {
				{ text = "Want some company?", next = "company" },
				{ text = "I'll let you have this spot.", next = nil },
				{ text = "I'm here to see the pigeon.", next = "pigeonHi", silly = true },
			},
		},
		company = {
			speaker = "Juno",
			lines = { "Sure. Just for a minute." },
		},
		pigeonHi = {
			speaker = "Juno",
			lines = { "The pigeon says hi. Barely." },
		},
	},
}

return JunoIntro
