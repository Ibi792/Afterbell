--!strict
-- Pip casual hangout: a lost item mystery. Plays between story beats and after the finale.

local PipMystery = {
	id = "PipMystery",
	title = "The case of the purple sock",
	cast = { "Pip" },
	start = "case",
	nodes = {
		case = {
			speaker = "Pip",
			lines = {
				"New case! One purple sock, found on the roof. How did it get there? Who owns it?",
				"Detective, your theory?",
			},
			options = {
				{
					text = "Check the gym. Someone's missing a sock after PE.",
					next = "gym",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Let's ask around together.",
					next = "ask",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "A pigeon stole it. Case closed.",
					next = "pigeon",
					silly = true,
					effects = { bond = { Pip = 5 } },
				},
			},
		},
		gym = {
			speaker = "Pip",
			lines = { "Ooh, solid detective work. Adding 'smells like gym' to the evidence list." },
		},
		ask = {
			speaker = "Pip",
			lines = { "Together? Okay. You do the first hello. I'll do the second one. Deal." },
		},
		pigeon = {
			speaker = "Pip",
			lines = { "A pigeon thief. Honestly? That's the most likely answer so far." },
		},
	},
}

return PipMystery
