--!strict
-- Story beat (Logic/Story, StoryService): back in the hub after Last Lakeday (world 6) falls. The
-- LAKEDAY FAIR CANCELLED sign is gone, the pier is the town's again, and Mrs. Lim has her color back.
-- She opens her stand for real, and Ms. Okafor asks to come along next time. Sets "storyLakeBack" at the end.

local LakedayIsBack = {
	id = "LakedayIsBack",
	title = "Lakeday Is Back On",
	cast = { "Juno", "Lim", "Okafor", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"Back in the hallway, the pale sign by the lunch counter is gone.",
				"Through the window, the lake is moving again. Little waves. A duck. Somebody yelling about a dropped sandwich.",
				"And at the lunch counter, a red banner hangs right across the front: LIM'S NOODLES.",
			},
			next = "lim",
		},
		lim = {
			speaker = "Lim",
			mood = "shocked",
			lines = {
				"There you are! Taste this. No, don't ask what it is. Taste it.",
				"The town got the pier back this morning. Everybody signed a letter. Lakeday is back on, and I have a stand. My first one!",
			},
			options = {
				{
					text = "It's amazing. You should've done this years ago.",
					next = "years",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "What happened to the Stillwater deal?",
					next = "deal",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can I be your official taste tester? Forever?",
					next = "tester",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		tester = {
			speaker = "Lim",
			mood = "smirk",
			lines = {
				"Forever is a long time, dear. You can start with Saturday and see how your stomach holds up.",
			},
			next = "deal",
		},
		years = {
			speaker = "Lim",
			mood = "normal",
			lines = {
				"Maybe. But I think I needed somebody to tell me the soup was good. Out loud. More than once.",
			},
			next = "deal",
		},
		deal = {
			speaker = "Lim",
			mood = "normal",
			lines = {
				"Mr. Hollis and Ms. Okafor went to the town council with half the town behind them.",
				"Turns out Stillwater's papers said 'calm waters', and nobody had ever asked the lake what it wanted.",
				"I kept the notebook, though. Every recipe in it is going on the menu.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"The arcade, the library, and now the pier. That's three. Stillwater is losing, like, a lot.",
			},
			options = {
				{
					text = "They'll be back. They always come back.",
					next = "okafor",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "We did it together, Juno.",
					next = "okafor",
					effects = { bond = { Juno = 1 } },
				},
			},
		},
		okafor = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"You two. A word. I went down there once, a long time ago, and I ran away from that lake.",
				"Last night I watched the water start moving again from my window, and I thought, I should have been there.",
				"So. Next time the bell rings, I'd like to come along. I'm sensible, I'm stubborn, and I know where every book in this town is.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Lim",
			mood = "smirk",
			lines = {
				"Lakeday is Saturday. All of you come, and bring your appetites.",
				"And if that bell rings while you're out there, you eat first. Nobody saves the town on an empty stomach.",
			},
			effects = { setFlags = { "storyLakeBack" } },
		},
	},
}

return LakedayIsBack
