--!strict
-- Theo's first after school hangout. He might try out for the talent show. Probably not.
-- Played by HangoutService in After school once you've met him. Uses up the After school block.

local TheoHangout1 = {
	id = "TheoHangout1",
	title = "Test audience",
	cast = { "Theo" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Theo",
			lines = {
				"Okay, you're here. Perfect. I need a test audience.",
				"I'm thinking about the school talent show. Maybe. Probably not.",
			},
			options = {
				{
					text = "Why probably not?",
					next = "why",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "You should totally do it.",
					next = "doIt",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "I'll be your backup dancer. I know one move.",
					next = "dance",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		why = {
			speaker = "Theo",
			lines = {
				"What if I bomb? Everyone thinks I'm the funny guy.",
				"If I'm not funny up there, then what am I?",
			},
			next = "scared",
		},
		doIt = {
			speaker = "Theo",
			lines = { "Easy for you to say. You don't have a reputation to wreck." },
			next = "scared",
		},
		dance = {
			speaker = "Theo",
			lines = { "One move?", "...Is it the robot? It's the robot, isn't it." },
			next = "scared",
		},
		scared = {
			speaker = "Theo",
			lines = { "Okay, real talk. What do you do when you're scared to try something?" },
			options = {
				{
					text = "Practice with someone I trust first.",
					next = "trust",
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Do it anyway, scared and all.",
					next = "anyway",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Hide under a blanket. Very effective.",
					next = "blanket",
					silly = true,
					effects = { bond = { Theo = 2 } },
				},
			},
		},
		trust = {
			speaker = "Theo",
			lines = { "Someone you trust. Like a test audience. Huh." },
			next = "bye",
		},
		anyway = {
			speaker = "Theo",
			lines = { "Scared and all. Okay. I can maybe do that." },
			next = "bye",
		},
		blanket = {
			speaker = "Theo",
			lines = { "Blanket fort. Solid plan. No notes." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = { "Thanks for listening. For real.", "Don't tell anyone I said 'for real'." },
			effects = { bond = { Theo = 2 } },
		},
	},
}

return TheoHangout1
