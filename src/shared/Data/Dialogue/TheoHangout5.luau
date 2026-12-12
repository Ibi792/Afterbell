--!strict
-- Theo's fifth hangout. The day after the talent show. Repeats after this for now.

local TheoHangout5 = {
	id = "TheoHangout5",
	title = "Encore",
	cast = { "Theo" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Theo",
			lines = {
				"I did it. The talent show. The whole set.",
				"Two jokes flopped. The duck bit killed. And I didn't run off the stage once.",
			},
			options = {
				{
					text = "I'm so proud of you, Theo.",
					next = "proud",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Two flops and you kept going? That's the real win.",
					next = "win",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "QUACK. QUACK. QUACK. (That's applause.)",
					next = "quack",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		proud = {
			speaker = "Theo",
			lines = { "Stop, I just did my hair. You'll make me cry on it." },
			next = "real",
		},
		win = {
			speaker = "Theo",
			lines = { "Right? The flops didn't even hurt that much. Who knew." },
			next = "real",
		},
		quack = {
			speaker = "Theo",
			lines = { "Best applause I've ever gotten. Easy." },
			next = "real",
		},
		real = {
			speaker = "Theo",
			lines = {
				"The weird part? Drip didn't pose once on stage.",
				"I think I didn't need it to. I was just... me. Trying. Out loud.",
			},
			options = {
				{
					text = "Turns out you being you is plenty.",
					next = "plenty",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "So what's next? Bigger stage?",
					next = "bigger",
					effects = { stats = { Style = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Drip was probably backstage eating snacks.",
					next = "snacks",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
			},
		},
		plenty = {
			speaker = "Theo",
			lines = { "Plenty. Yeah. I'm gonna remember that one." },
			next = "bye",
		},
		bigger = {
			speaker = "Theo",
			lines = { "Whoa, one thing at a time. Maybe. Okay, probably." },
			next = "bye",
		},
		snacks = {
			speaker = "Theo",
			lines = { "It came back with crumbs on its shoulders. You're not wrong." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = {
				"Thanks for being in the front row. For real.",
				"Next time you need a hype man, I got you.",
			},
			effects = { bond = { Theo = 4 } },
		},
	},
}

return TheoHangout5
