--!strict
-- Mrs. Lim, rank 3 story beat. She admits she's scared it's too late. Gives you the Big Ladle.

local LimRank3 = {
	id = "LimRank3",
	title = "Too late?",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = {
				"There's a school fair next month. Food stalls. Anybody can sign up.",
				"I keep thinking about it. Then I think, I'm too old to start something new. It's too late for me.",
			},
			options = {
				{
					text = "It's not too late. You've practiced for twenty years.",
					next = "practice",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "What's the worst that could happen?",
					next = "worst",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "You're not old. You're vintage. Like a cool jacket.",
					next = "vintage",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 4 } },
				},
			},
		},
		practice = {
			speaker = "Lim",
			lines = { "Twenty years of practice. When you put it that way, it sounds like I'm ready." },
			next = "mid",
		},
		worst = {
			speaker = "Lim",
			lines = { "The worst? Nobody comes. And I find out the soup isn't that good after all." },
			next = "mid",
		},
		vintage = {
			speaker = "Lim",
			lines = { "Vintage! Ha. I like that better than old." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = { "You know what? I'm going to think about it. Really think about it." },
			options = {
				{
					text = "I'll help you sign up. We can go together.",
					next = "together",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Take your time. I believe in you.",
					next = "believe",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "I'll be your first customer. And second. And third.",
					next = "customer",
					silly = true,
					effects = { bond = { Lim = 4 } },
				},
			},
		},
		together = {
			speaker = "Lim",
			next = "gift",
			lines = { "Together. Okay. Not today. But soon." },
		},
		believe = {
			speaker = "Lim",
			next = "gift",
			lines = { "You're a good kid. You know that?" },
		},
		customer = {
			speaker = "Lim",
			next = "gift",
			lines = { "Three bowls. I'll remember that." },
		},
		gift = {
			speaker = "Lim",
			lines = {
				"Oh! Here. Take this. My big ladle from my grandmother's stand.",
				"It's been waiting in my drawer for a reason. Maybe the reason is you.",
			},
		},
	},
}

return LimRank3
