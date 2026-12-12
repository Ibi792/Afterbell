--!strict
-- Theo's third hangout, after he's joined your night party. Drip keeps striking poses at the worst times.

local TheoHangout3 = {
	id = "TheoHangout3",
	title = "Drip check",
	cast = { "Theo" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Theo",
			lines = {
				"I need help. Drip struck a pose in the middle of math class.",
				"Nobody else can see it, so it just looked like I was flexing at fractions.",
			},
			options = {
				{
					text = "That sounds really embarrassing. You okay?",
					next = "okay",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Did anyone actually notice?",
					next = "notice",
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Honestly, fractions deserve to be flexed at.",
					next = "fractions",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		okay = {
			speaker = "Theo",
			lines = { "I'm fine. My face was hot for a whole hour, but I'm fine." },
			next = "why",
		},
		notice = {
			speaker = "Theo",
			lines = { "One kid. She gave me a thumbs up. So... a win?" },
			next = "why",
		},
		fractions = {
			speaker = "Theo",
			lines = { "Three quarters of me agrees with you." },
			next = "why",
		},
		why = {
			speaker = "Theo",
			lines = {
				"I think Drip poses whenever I'm nervous. Like it's showing off for me.",
				"Which means I was nervous in math. Which means it knows. It's a snitch.",
			},
			options = {
				{
					text = "Maybe it's cheering you on.",
					next = "cheer",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Try posing with it next time. Own it.",
					next = "own",
					effects = { stats = { Style = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Teach it to do the duck bit.",
					next = "duck",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Theo = 3 } },
				},
			},
		},
		cheer = {
			speaker = "Theo",
			lines = { "A nervous hype man. That's actually kind of sweet." },
			next = "bye",
		},
		own = {
			speaker = "Theo",
			lines = { "Two of us posing at once? That's not embarrassing. That's choreography." },
			next = "bye",
		},
		duck = {
			speaker = "Theo",
			lines = { "It just did a duck walk. I can't. I'm crying." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = {
				"Okay. New rule: Drip poses, I pose back.",
				"If I'm gonna be weird, I'm gonna be weird on purpose.",
			},
			effects = { bond = { Theo = 4 } },
		},
	},
}

return TheoHangout3
