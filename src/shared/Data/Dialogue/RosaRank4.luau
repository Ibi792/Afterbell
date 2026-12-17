--!strict
-- Rosa story beat at rank 4: she finished one, and the sign-up sheet comes down tomorrow.

local RosaRank4 = {
	id = "RosaRank4",
	title = "One finished thing",
	cast = { "Rosa" },
	start = "done",
	nodes = {
		done = {
			speaker = "Rosa",
			lines = {
				"I finished one. Start to end. The lines are wobbly and one color is way too loud.",
				"And the sign-up sheet comes down tomorrow.",
			},
			options = {
				{
					text = "You finished something! That's huge!",
					next = "huge",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 6 } },
				},
				{
					text = "Loud colors are your thing. Six-leg-horse energy.",
					next = "horse",
					effects = { bond = { Rosa = 7 } },
				},
				{
					text = "Is it the dog? Tell me it's the dog.",
					next = "dog",
					silly = true,
					effects = { bond = { Rosa = 5 } },
				},
			},
		},
		huge = {
			speaker = "Rosa",
			lines = { "It IS huge, right? I keep looking at it like it's going to disappear." },
			next = "scared",
		},
		horse = {
			speaker = "Rosa",
			lines = { "...Six-leg-horse energy. Okay. That made me feel brave for a second." },
			next = "scared",
		},
		dog = {
			speaker = "Rosa",
			lines = { "It's not the dog. The dog's next. I promised him." },
			next = "scared",
		},
		scared = {
			speaker = "Rosa",
			lines = { "If I sign up and people don't like it... will you still come look at it?" },
			options = {
				{
					text = "I'll be first in line.",
					next = "signs",
					effects = { bond = { Rosa = 6 } },
				},
				{
					text = "I'll bring the whole crew.",
					next = "crew",
					effects = { stats = { Nerve = 1 }, bond = { Rosa = 5 } },
				},
			},
		},
		signs = {
			speaker = "Rosa",
			lines = { "Okay. Okay okay okay. I'm writing my name down. Don't watch. Okay, watch." },
		},
		crew = {
			speaker = "Rosa",
			lines = { "A whole crew? Now I HAVE to sign up. Fine. Name's on the sheet. No backing out." },
		},
	},
}

return RosaRank4
