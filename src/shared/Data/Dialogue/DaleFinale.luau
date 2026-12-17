--!strict
-- Coach Dale's top rank (best friends): field day. Plays right after the hangout that reaches rank 5.

local DaleFinale = {
	id = "DaleFinale",
	title = "Field day",
	cast = { "Dale", "Narrator" },
	start = "field",
	nodes = {
		field = {
			speaker = "Narrator",
			lines = {
				"The field is packed. Kids are laughing, falling over in sacks, cheering for each other.",
				"Coach Dale raises his whistle... and blows it so softly it squeaks.",
			},
			next = "dale",
		},
		dale = {
			speaker = "Dale",
			lines = {
				"Ha! Gentle whistle. Did you hear that? I'm a changed man.",
				"Look at all of them. Forty kids. Forty! And nobody looks scared.",
			},
			options = {
				{
					text = "They look like they're having the best day ever.",
					next = "best",
					effects = { stats = { Heart = 1 }, bond = { Dale = 5 } },
				},
				{
					text = "You did this, Coach.",
					next = "did",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 5 } },
				},
				{
					text = "Forty kids. You need a bigger clipboard.",
					next = "clipboard",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Dale = 5 } },
				},
			},
		},
		best = {
			speaker = "Dale",
			lines = { "Best day ever. That's the stat that matters. Not laps. That." },
			next = "thanks",
		},
		did = {
			speaker = "Dale",
			lines = { "We did this. You told me the truth when nobody else would." },
			next = "thanks",
		},
		clipboard = {
			speaker = "Dale",
			lines = { "Already ordered one. It's huge. It has a cup holder." },
			next = "thanks",
		},
		thanks = {
			speaker = "Dale",
			lines = {
				"Hey. Thanks for being brave enough to tell me what nobody else would.",
				"Every team needs a captain. From now on, that's you. Team Captain!",
			},
		},
	},
}

return DaleFinale
