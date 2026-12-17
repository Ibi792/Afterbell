--!strict
-- Rosa story beat at rank 1: the art show sign-up sheet.

local RosaRank1 = {
	id = "RosaRank1",
	title = "The sign-up sheet",
	cast = { "Rosa" },
	start = "sheet",
	nodes = {
		sheet = {
			speaker = "Rosa",
			lines = {
				"See that sheet on the board? Spring art show. Everybody in art club signs up.",
				"Everybody except me. Three years in a row.",
			},
			options = {
				{
					text = "What stops you?",
					next = "stops",
					effects = { bond = { Rosa = 6 } },
				},
				{
					text = "You should just sign up. Right now. Go!",
					next = "push",
					effects = { stats = { Nerve = 1 }, bond = { Rosa = 3 } },
				},
				{
					text = "I'll sign up and draw a stick figure. Solidarity.",
					next = "stick",
					silly = true,
					effects = { bond = { Rosa = 4 } },
				},
			},
		},
		stops = {
			speaker = "Rosa",
			lines = {
				"If I put something up, people will look at it. Really look.",
				"And then they'll know if it's not good. Right now I'm just 'the one with potential.'",
			},
			next = "later",
		},
		push = {
			speaker = "Rosa",
			lines = { "Whoa, whoa. Slow down. My hands are sweating just thinking about it." },
			next = "later",
		},
		stick = {
			speaker = "Rosa",
			lines = { "Honestly? A stick figure with that much confidence would win." },
			next = "later",
		},
		later = {
			speaker = "Rosa",
			lines = { "The sheet's up till the end of the month. Don't let me forget it's there, okay?" },
			options = {
				{
					text = "Deal. I'll remind you every time.",
					effects = { bond = { Rosa = 5 } },
				},
				{
					text = "Only if you show me something you're working on.",
					effects = { stats = { Style = 1 }, bond = { Rosa = 4 } },
				},
			},
		},
	},
}

return RosaRank1
