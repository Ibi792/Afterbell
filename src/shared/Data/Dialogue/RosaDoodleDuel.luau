--!strict
-- Rosa casual hangout: a doodle duel. Plays between story beats and after the finale.

local RosaDoodleDuel = {
	id = "RosaDoodleDuel",
	title = "Doodle duel",
	cast = { "Rosa" },
	start = "duel",
	nodes = {
		duel = {
			speaker = "Rosa",
			lines = { "Doodle duel! Thirty seconds. Draw a cat. Go!" },
			options = {
				{
					text = "Draw a cat very seriously.",
					next = "serious",
					effects = { stats = { Smarts = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "Draw a cat wearing sunglasses.",
					next = "cool",
					effects = { stats = { Style = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "Draw a loaf of bread and call it a cat.",
					next = "bread",
					silly = true,
					effects = { bond = { Rosa = 5 } },
				},
			},
		},
		serious = {
			speaker = "Rosa",
			lines = { "Look at those whiskers. Very scientific. Very cat." },
		},
		cool = {
			speaker = "Rosa",
			lines = { "A cool cat. Okay, you win this round. Mine has three ears." },
		},
		bread = {
			speaker = "Rosa",
			lines = { "That's... that's a loaf cat. That's actually a real thing. You win." },
		},
	},
}

return RosaDoodleDuel
