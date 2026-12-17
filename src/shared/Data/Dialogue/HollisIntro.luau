--!strict
-- Meeting Mr. Hollis (side Bond, rank 1). He owns the arcade and his initials are on every high score.

local HollisIntro = {
	id = "HollisIntro",
	title = "The high score guy",
	cast = { "Hollis", "Narrator" },
	start = "notice",
	nodes = {
		notice = {
			speaker = "Narrator",
			lines = {
				"Every high score screen in the arcade says the same three letters: HOL.",
				"The man behind the counter jingles a fanny pack full of tokens and grins at you.",
			},
			options = {
				{
					text = "Wait, are you HOL? From every high score?",
					next = "hol",
					effects = { bond = { Hollis = 4 } },
				},
				{
					text = "Nice bowling shirt. Very retro.",
					next = "shirt",
					effects = { stats = { Style = 1 }, bond = { Hollis = 3 } },
				},
				{
					text = "Is that fanny pack full of treasure?",
					next = "pack",
					silly = true,
					effects = { bond = { Hollis = 3 } },
				},
			},
		},
		hol = {
			speaker = "Hollis",
			lines = { "Guilty! Hollis. I own the place. Somebody has to keep those scores warm." },
			next = "name",
		},
		shirt = {
			speaker = "Hollis",
			lines = { "Retro? This is just a shirt I've had since forever. Okay, I'll take it." },
			next = "name",
		},
		pack = {
			speaker = "Hollis",
			lines = { "Even better. Tokens! Treasure you can actually play with." },
			next = "name",
		},
		name = {
			speaker = "Hollis",
			lines = {
				"Not many kids come in these days. It's nice to see a new face.",
				"You any good at games?",
			},
			options = {
				{
					text = "Not yet. Maybe you could teach me?",
					next = "teach",
					effects = { stats = { Heart = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Good enough to beat HOL someday.",
					next = "beat",
					effects = { stats = { Nerve = 1 }, bond = { Hollis = 4 } },
				},
			},
		},
		teach = {
			speaker = "Hollis",
			lines = { "Teach you? Kid, that's my favorite thing. Come back anytime. First token's on me." },
		},
		beat = {
			speaker = "Hollis",
			lines = { "Ooh, a challenger! I like it. Come back anytime and give it your best shot." },
		},
	},
}

return HollisIntro
