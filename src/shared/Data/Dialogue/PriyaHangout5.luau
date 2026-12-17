--!strict
-- Priya's fifth hangout. A first tomato from the garden. Repeats after this for now.

local PriyaHangout5 = {
	id = "PriyaHangout5",
	title = "The first tomato",
	cast = { "Priya" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Priya",
			lines = {
				"Look! The garden club's first tomato. It's tiny and a little lopsided.",
				"Nobody rushed it. It just took its time. And it's perfect.",
			},
			options = {
				{
					text = "Kind of like you lately.",
					next = "you",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "That's the best tomato I've ever seen.",
					next = "best",
					effects = { stats = { Style = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Can it join the night party? It looks brave.",
					next = "brave",
					silly = true,
					effects = { bond = { Priya = 4 } },
				},
			},
		},
		you = {
			speaker = "Priya",
			lines = { "Lopsided? Rude.", "...But yeah. I get it. Thanks." },
			next = "thanks",
		},
		best = {
			speaker = "Priya",
			lines = { "It's the only tomato you've ever seen me grow. But I'll take it." },
			next = "thanks",
		},
		brave = {
			speaker = "Priya",
			lines = { "Overtime would protect it with its life. Its whole sky, even." },
			next = "thanks",
		},
		thanks = {
			speaker = "Priya",
			lines = {
				"I still like lists. I still like being good at stuff. That's just me.",
				"But I don't have to be the best for people to stick around. You stuck around.",
			},
			effects = { bond = { Priya = 2 } },
			options = {
				{
					text = "Always.",
					next = "always",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "You'd stick around for me too. I know it.",
					next = "too",
					effects = { stats = { Nerve = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Put it on the list. 'Friend: done.' Check.",
					next = "check",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Priya = 4 } },
				},
			},
		},
		always = {
			speaker = "Priya",
			lines = { "Good. Because I already wrote you in. In pen." },
		},
		too = {
			speaker = "Priya",
			lines = { "Obviously. I'd make a plan for it and everything." },
		},
		check = {
			speaker = "Priya",
			lines = { "Done and checked. Best thing on the whole list." },
		},
	},
}

return PriyaHangout5
