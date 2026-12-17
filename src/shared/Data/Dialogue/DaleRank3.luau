--!strict
-- Coach Dale story beat at rank 3 (needs Nerve 2): his own old coach.

local DaleRank3 = {
	id = "DaleRank3",
	title = "Coach's coach",
	cast = { "Dale" },
	start = "ask",
	nodes = {
		ask = {
			speaker = "Dale",
			lines = {
				"Okay. Real question. Do you think I'm a bad coach?",
				"Be honest. You're the only one who ever is.",
			},
			options = {
				{
					text = "No. You care a lot. It just comes out loud.",
					next = "care",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 6 } },
				},
				{
					text = "Why do you yell so much, Coach?",
					next = "why",
					effects = { bond = { Dale = 5 } },
				},
				{
					text = "You're a great coach. Bad at puns though.",
					next = "puns",
					silly = true,
					effects = { bond = { Dale = 4 } },
				},
			},
		},
		care = {
			speaker = "Dale",
			lines = { "It comes out loud. Yeah. It always has." },
			next = "story",
		},
		why = {
			speaker = "Dale",
			lines = { "Why? Huh. I guess nobody ever asked me that." },
			next = "story",
		},
		puns = {
			speaker = "Dale",
			lines = { "Hey, my puns are a slam dunk. ...Okay, that one was bad. But seriously." },
			next = "story",
		},
		story = {
			speaker = "Dale",
			lines = {
				"When I was your age, my coach yelled at us every single day.",
				"Honestly? It made me want to quit. I only stayed because I loved running.",
				"I figured yelling was just how coaching works. I never thought about it.",
			},
			options = {
				{
					text = "So you can be the coach you needed back then.",
					next = "needed",
					effects = { stats = { Heart = 1 }, bond = { Dale = 6 } },
				},
				{
					text = "You loved running. Make them love it too.",
					next = "love",
					effects = { bond = { Dale = 5 } },
				},
			},
		},
		needed = {
			speaker = "Dale",
			lines = { "The coach I needed. Huh. I'm writing that on the clipboard. In big letters." },
			next = "gift",
		},
		love = {
			speaker = "Dale",
			lines = { "Make them love it. That's the whole game, isn't it? Why'd it take me twenty years?" },
			next = "gift",
		},
		gift = {
			speaker = "Dale",
			lines = {
				"Hey. Take this. My old whistle from when I was a player.",
				"Don't blow it indoors. I'm serious. Okay, once. For fun.",
			},
		},
	},
}

return DaleRank3
