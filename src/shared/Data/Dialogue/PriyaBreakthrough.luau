--!strict
-- Priya's breakthrough. Plays right after a talk with her once she's in your night party and your Bond
-- reaches rank 5. Overtime evolves into Day Off (Logic/Evolution sets the flag when it ends).

local PriyaBreakthrough = {
	id = "PriyaBreakthrough",
	title = "Day Off",
	cast = { "Priya", "Narrator" },
	start = "set",
	nodes = {
		set = {
			speaker = "Narrator",
			lines = {
				"Overtime slowly lowers the glowing sky it's been holding, and sets it down like a beach ball.",
				"Then it sits on it. And stretches. And smiles.",
			},
			next = "what",
		},
		what = {
			speaker = "Priya",
			lines = {
				"It put it down. It actually put it down. And nothing broke.",
				"Is it... wearing sunglasses now? Where did it get sunglasses?",
			},
			options = {
				{
					text = "It's taking a break. You taught it that.",
					next = "taught",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "It looks stronger rested. Told you.",
					next = "told",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can I borrow the sunglasses? For science.",
					next = "shades",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		taught = {
			speaker = "Priya",
			lines = { "We taught each other. And you helped. A lot. Don't let it go to your head." },
			next = "name",
		},
		told = {
			speaker = "Priya",
			lines = { "Fine. You were right. I'm putting that on a list, so you'll never hear it again." },
			next = "name",
		},
		shades = {
			speaker = "Priya",
			lines = { "It shook its head. Very politely. They're its sunglasses now." },
			next = "name",
		},
		name = {
			speaker = "Priya",
			lines = {
				"It's not Overtime anymore. It knows when to stop.",
				"Day Off. That's its name. I'm going to try to have one too. Once a week. On the list.",
			},
			next = "done",
		},
		done = {
			speaker = "Narrator",
			lines = {
				"Overtime evolved into Day Off! Guarding heals her a little now, and she learned Recess.",
			},
		},
	},
}

return PriyaBreakthrough
