--!strict
-- Rosa casual hangout: naming paint colors. Plays between story beats and after the finale.

local RosaSwatches = {
	id = "RosaSwatches",
	title = "Paint swatches",
	cast = { "Rosa" },
	start = "swatch",
	nodes = {
		swatch = {
			speaker = "Rosa",
			lines = {
				"I got free paint swatches from the hardware store. We have to rename them.",
				"This one's called 'Beige 4.' That's a crime.",
			},
			options = {
				{
					text = "Sleepy Toast.",
					next = "toast",
					silly = true,
					effects = { bond = { Rosa = 5 } },
				},
				{
					text = "Sunday Morning.",
					next = "sunday",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "Sandcastle Gold.",
					next = "sand",
					effects = { stats = { Style = 1 }, bond = { Rosa = 4 } },
				},
			},
		},
		toast = {
			speaker = "Rosa",
			lines = { "Sleepy Toast. I'm writing it on the back. It's official now." },
		},
		sunday = {
			speaker = "Rosa",
			lines = { "Aw. That's cozy. Beige 4 has never been so loved." },
		},
		sand = {
			speaker = "Rosa",
			lines = { "Fancy! Beige 4 just got a promotion." },
		},
	},
}

return RosaSwatches
