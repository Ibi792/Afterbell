--!strict
-- Mrs. Lim, rank 2 story beat. She tests a new recipe on you.

local LimRank2 = {
	id = "LimRank2",
	title = "Taste test",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = { "I made something new. Spicy peanut noodles. Be honest. Brutally honest." },
			options = {
				{
					text = "It's great, but maybe a little less salt?",
					next = "salt",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "It's perfect. Don't change a thing.",
					next = "perfect",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Brutally honest: I want the whole pot.",
					next = "pot",
					silly = true,
					effects = { bond = { Lim = 4 } },
				},
			},
		},
		salt = {
			speaker = "Lim",
			lines = { "Less salt. Yes. You've got a good tongue, sweetie. I'm writing that down." },
			next = "mid",
		},
		perfect = {
			speaker = "Lim",
			lines = { "Nothing's perfect. But I'll take it." },
			next = "mid",
		},
		pot = {
			speaker = "Lim",
			lines = { "The whole pot? That's the most honest thing anyone's said to me all week." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = {
				"I used to cook for my whole family on weekends. Then the kids grew up and moved away.",
				"Now it's just school lunch. Five hundred trays and nobody says 'this is good.'",
			},
			options = {
				{
					text = "Then I'll say it every time. This is good.",
					next = "say",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Your cooking deserves a bigger crowd.",
					next = "crowd",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "I'll start a fan club. Members: me.",
					next = "club",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 4 } },
				},
			},
		},
		say = {
			speaker = "Lim",
			lines = { "Every time? Okay. I'm holding you to that." },
		},
		crowd = {
			speaker = "Lim",
			lines = { "A bigger crowd. Listen to you. You sound like you've already got a plan." },
		},
		club = {
			speaker = "Lim",
			lines = { "I want a membership card. Laminated." },
		},
	},
}

return LimRank2
