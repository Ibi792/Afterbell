--!strict
-- Grandpa Joe's finale (rank 5): he doesn't feel alone anymore. Best friends.

local JoeFinale = {
	id = "JoeFinale",
	title = "Forty years",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Sunday calls every week now. Mia's teaching me to draw horses. Mine look like dogs.",
				"And you know what? I realized I've got a big family right here on this corner.",
			},
			options = {
				{
					text = "We're lucky to have you.",
					next = "lucky",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "The whole school knows your name, Joe.",
					next = "school",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Dog-horses are a whole new animal. Very rare.",
					next = "doghorse",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 5 } },
				},
			},
		},
		lucky = {
			speaker = "Joe",
			lines = { "No, kiddo. I'm the lucky one." },
			next = "mid",
		},
		school = {
			speaker = "Joe",
			lines = { "They do, don't they. Forty years of waving. It added up." },
			next = "mid",
		},
		doghorse = {
			speaker = "Joe",
			lines = { "I'll draw you one. Frame it. It's worth millions." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"You walked over to an old crossing guard and said hi. Most people just walk by.",
				"Thanks for stopping, kiddo. You're one of my best friends.",
			},
			options = {
				{
					text = "Best friends. Look both ways, forever.",
					next = "forever",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "I'll keep stopping by. Every day.",
					next = "everyday",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Can I hold the big stop sign? Just once?",
					next = "once",
					silly = true,
					effects = { bond = { Joe = 5 } },
				},
			},
		},
		forever = {
			speaker = "Joe",
			lines = { "Look both ways, forever. That's our motto now." },
		},
		everyday = {
			speaker = "Joe",
			lines = { "I'll be right here. Rain or shine." },
		},
		once = {
			speaker = "Joe",
			lines = { "Just once. Okay. ...Wow, the cars really do stop. Power!" },
		},
	},
}

return JoeFinale
