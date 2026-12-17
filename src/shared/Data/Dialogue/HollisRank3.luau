--!strict
-- Mr. Hollis story beat at rank 3: should he swap the old games for fancy new ones?

local HollisRank3 = {
	id = "HollisRank3",
	title = "Out with the old?",
	cast = { "Hollis" },
	start = "catalog",
	nodes = {
		catalog = {
			speaker = "Hollis",
			lines = {
				"Got this catalog of brand new machines. Big screens, flashing lights, the works.",
				"Maybe I should swap out the old games. Comet Catcher too.",
			},
			options = {
				{
					text = "But the old games are what make this place special.",
					next = "special",
					effects = { bond = { Hollis = 6 } },
				},
				{
					text = "Maybe a mix? A few new ones, keep the classics.",
					next = "mix",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Does any of them come with a pizza slot?",
					next = "pizza",
					silly = true,
					effects = { bond = { Hollis = 4 } },
				},
			},
		},
		special = {
			speaker = "Hollis",
			lines = {
				"You think so? You can get fancy games anywhere. You can't get Comet Catcher anywhere.",
			},
			next = "why",
		},
		mix = {
			speaker = "Hollis",
			lines = { "A mix. Huh. But the old ones are what I love. I'd hate to lose them." },
			next = "why",
		},
		pizza = {
			speaker = "Hollis",
			lines = { "Ha! If they did, I'd buy ten. No, just screens. Lots of screens." },
			next = "why",
		},
		why = {
			speaker = "Hollis",
			lines = { "So what is it? What makes this place worth coming to?" },
			options = {
				{
					text = "You. You make everyone feel welcome.",
					next = "you",
					effects = { stats = { Heart = 1 }, bond = { Hollis = 6 } },
				},
				{
					text = "Playing side by side with real people.",
					next = "people",
					effects = { bond = { Hollis = 5 } },
				},
			},
		},
		you = {
			speaker = "Hollis",
			lines = {
				"Me? Aw, come on. You're gonna make an old guy blush.",
				"Okay. The classics stay. And so do I.",
			},
			next = "gift",
		},
		people = {
			speaker = "Hollis",
			lines = { "Side by side. Cheering, groaning, high fives. Yeah. That's the good stuff." },
			next = "gift",
		},
		gift = {
			speaker = "Hollis",
			lines = {
				"Here. The joystick off my old cabinet. Best one I ever had.",
				"It's got a few high scores left in it. Go find them.",
			},
		},
	},
}

return HollisRank3
