--!strict
-- Meeting Pip (side Bond, rank 1). A first-year who runs the lost and found and feels invisible.

local PipIntro = {
	id = "PipIntro",
	title = "The lost and found kid",
	cast = { "Pip", "Narrator" },
	start = "notice",
	nodes = {
		notice = {
			speaker = "Narrator",
			lines = {
				"A kid in a huge hoodie sits at the lost and found desk, checking items off a list.",
				"Three people walk right past. Nobody says hi.",
			},
			options = {
				{
					text = "Hey! Is this your desk?",
					next = "hi",
					effects = { bond = { Pip = 4 } },
				},
				{
					text = "Whoa, how many keychains are on that lanyard?",
					next = "keys",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 3 } },
				},
				{
					text = "I lost my will to do homework. Is it here?",
					next = "homework",
					silly = true,
					effects = { bond = { Pip = 3 } },
				},
			},
		},
		hi = {
			speaker = "Pip",
			lines = { "Oh! You're talking to me. Hi. Yes. It's my desk. Sort of. Nobody else wanted it." },
			next = "name",
		},
		keys = {
			speaker = "Pip",
			lines = { "Thirty-one. All unclaimed. I counted. Twice. Okay, four times." },
			next = "name",
		},
		homework = {
			speaker = "Pip",
			lines = { "Ha! Let me check the list. Nope. Lots of people are missing that one." },
			next = "name",
		},
		name = {
			speaker = "Pip",
			lines = {
				"I'm Pip. First-year. I run lost and found.",
				"People come get their stuff and leave. Most of them don't even look up.",
			},
			options = {
				{
					text = "Well, I'm looking up. Nice to meet you, Pip.",
					next = "bye",
					effects = { stats = { Heart = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Running a whole desk alone is pretty brave.",
					next = "brave",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 4 } },
				},
			},
		},
		bye = {
			speaker = "Pip",
			lines = {
				"Oh. Okay. Hi! You can come back, if you want. I'm on the checklist now. Kidding. Mostly.",
			},
		},
		brave = {
			speaker = "Pip",
			lines = { "Brave? Me? Nobody's ever called me that. I'm writing that down." },
		},
	},
}

return PipIntro
