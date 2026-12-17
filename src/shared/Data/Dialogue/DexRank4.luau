--!strict
-- Dex, rank 4 story beat. Needs Smarts rank 2. The science club show-and-tell.

local DexRank4 = {
	id = "DexRank4",
	title = "Show and tell",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = {
				"They're all looking at me. Okay. Okay. This is the high-five robot. It... high-fives.",
			},
			options = {
				{
					text = "(Give him a thumbs up from the back.)",
					next = "thumbs",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "(Ask the servo question you practiced.)",
					next = "servo",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "(Volunteer for the first high-five.)",
					next = "volunteer",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Dex = 4 } },
				},
			},
		},
		thumbs = {
			speaker = "Dex",
			lines = { "He sees you. He takes a breath. He explains the whole servo. Nobody laughs." },
			next = "mid",
		},
		servo = {
			speaker = "Dex",
			lines = { "He answers it perfectly. Someone in the front row says 'whoa.'" },
			next = "mid",
		},
		volunteer = {
			speaker = "Dex",
			lines = { "SLAP. Perfect high-five. The whole club cheers. Someone asks if it does fist bumps." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = { "They asked me to join! The club! And three people want to help build version two!" },
			options = {
				{
					text = "I knew they'd love it.",
					next = "knew",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Now you're not building alone anymore.",
					next = "alone",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Do the robots get club jackets too?",
					next = "jackets",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 4 } },
				},
			},
		},
		knew = {
			speaker = "Dex",
			lines = { "You did. You knew before me." },
		},
		alone = {
			speaker = "Dex",
			lines = { "Not alone anymore. That's the best invention ever." },
		},
		jackets = {
			speaker = "Dex",
			lines = { "Bolt needs a jacket. Tiny one. With a patch." },
		},
	},
}

return DexRank4
