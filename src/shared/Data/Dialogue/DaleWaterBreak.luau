--!strict
-- Coach Dale casual hangout: a water break chat. Plays between story beats and after the finale.

local DaleWaterBreak = {
	id = "DaleWaterBreak",
	title = "Water break",
	cast = { "Dale" },
	start = "water",
	nodes = {
		water = {
			speaker = "Dale",
			lines = {
				"Water break! Hydration is the secret weapon. Nobody talks about it enough.",
				"So. How's school treating you, champ?",
			},
			options = {
				{
					text = "Pretty good, actually.",
					next = "good",
					effects = { stats = { Heart = 1 }, bond = { Dale = 4 } },
				},
				{
					text = "Kind of stressful this week.",
					next = "stress",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 4 } },
				},
				{
					text = "I'd rate it a solid seven out of ten water bottles.",
					next = "seven",
					silly = true,
					effects = { bond = { Dale = 5 } },
				},
			},
		},
		good = {
			speaker = "Dale",
			lines = { "That's what I like to hear! Keep that energy." },
		},
		stress = {
			speaker = "Dale",
			lines = {
				"Stressful weeks happen. Take a deep breath. In. Out. Now drink some water. Coach's orders.",
			},
		},
		seven = {
			speaker = "Dale",
			lines = { "Seven water bottles. That's a strong rating. Let's get you to eight." },
		},
	},
}

return DaleWaterBreak
