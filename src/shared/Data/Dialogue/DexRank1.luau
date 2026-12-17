--!strict
-- Dex, rank 1 story beat. His idea notebook.

local DexRank1 = {
	id = "DexRank1",
	title = "Idea number one",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = {
				"This is my idea notebook. Robot that waters plants. Robot that finds lost socks. Robot that high-fives.",
			},
			options = {
				{
					text = "The high-five robot. Obviously.",
					next = "highfive",
					effects = { stats = { Style = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "The sock one would help so many people.",
					next = "socks",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Robot that does my homework?",
					next = "homework",
					silly = true,
					effects = { bond = { Dex = 4 } },
				},
			},
		},
		highfive = {
			speaker = "Dex",
			lines = { "Right?! Everybody needs more high-fives. That's just science." },
			next = "mid",
		},
		socks = {
			speaker = "Dex",
			lines = { "That's what I said! Where do socks GO? Nobody knows." },
			next = "mid",
		},
		homework = {
			speaker = "Dex",
			lines = { "That's against the rules. ...It's idea number twelve. Crossed out. Sadly." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = {
				"I showed my old school one of these once. Someone said robots were for nerds. Everyone laughed. I stopped showing people.",
			},
			options = {
				{
					text = "That wasn't fair. Your ideas are cool.",
					next = "cool",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Some people laugh because they don't get it yet.",
					next = "yet",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Robots are for everyone. Even nerds. Especially nerds.",
					next = "nerds",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Dex = 4 } },
				},
			},
		},
		cool = {
			speaker = "Dex",
			lines = { "Thanks. I'm glad you're here. Bolt's glad too. He beeped." },
		},
		yet = {
			speaker = "Dex",
			lines = { "Don't get it yet. I like that. Maybe someday they will." },
		},
		nerds = {
			speaker = "Dex",
			lines = { "Ha! Okay. Nerds unite. Bolt, high-five! ...He missed. We'll work on it." },
		},
	},
}

return DexRank1
