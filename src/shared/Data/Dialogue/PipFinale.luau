--!strict
-- Pip's top rank (best friends): kids say hi now, and Pip gives you a keychain.

local PipFinale = {
	id = "PipFinale",
	title = "Hey, Pip!",
	cast = { "Pip", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"Kids walking past the desk wave now. 'Hey, Pip!' 'Morning, Pip!'",
				"The hoodie is down. Pip waves back every time.",
			},
			next = "pip",
		},
		pip = {
			speaker = "Pip",
			lines = {
				"This is for you. It's my favorite keychain. A tiny golden star. Nobody ever claimed it.",
				"I think it was waiting for the first person who stopped to say hi. That was you.",
			},
			options = {
				{
					text = "I'll keep it forever. Thank you, Pip.",
					next = "forever",
					effects = { stats = { Heart = 1 }, bond = { Pip = 5 } },
				},
				{
					text = "Look at you. Everyone knows your name now.",
					next = "known",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 5 } },
				},
				{
					text = "Does it come with a made-up story?",
					next = "story",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Pip = 5 } },
				},
			},
		},
		forever = {
			speaker = "Pip",
			lines = { "Forever is a long time. I'm putting it on the checklist so you don't forget." },
			next = "friends",
		},
		known = {
			speaker = "Pip",
			lines = { "They do! It's so weird. Good weird. The best weird." },
			next = "friends",
		},
		story = {
			speaker = "Pip",
			lines = { "Obviously. It fell off a shooting star that wanted to go to school. Like me." },
			next = "friends",
		},
		friends = {
			speaker = "Pip",
			lines = {
				"You're my best friend. Like, officially. I wrote it down.",
				"If you ever lose anything, you know exactly who to find. Me. I'll find it.",
			},
		},
	},
}

return PipFinale
