--!strict
-- Grandpa Joe, rank 3 story beat. He'll miss Mia's birthday. Gives you the Stop Sign.

local JoeRank3 = {
	id = "JoeRank3",
	title = "The birthday",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Mia's birthday is Saturday. Her tenth. Double digits.",
				"I can't fly out. Too far, too much money, and these old knees don't like planes.",
			},
			options = {
				{
					text = "That's really hard. I'm sorry.",
					next = "sorry",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "What if you joined by video call?",
					next = "video",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Mail yourself there in a big box?",
					next = "box",
					silly = true,
					effects = { bond = { Joe = 4 } },
				},
			},
		},
		sorry = {
			speaker = "Joe",
			lines = { "Thanks, kiddo. It helps to say it out loud to somebody." },
			next = "mid",
		},
		video = {
			speaker = "Joe",
			lines = { "A video call? On the phone? With the faces? I don't know how to do that." },
			next = "mid",
		},
		box = {
			speaker = "Joe",
			lines = { "I'd need a very big box. And snacks for the trip." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"I've waved at kids on this corner for forty years. Never thought I'd be the one waiting for someone to wave back.",
			},
			options = {
				{
					text = "I'll help you figure out the video call.",
					next = "help",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "You've got us. The school kids love you.",
					next = "us",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "I'm waving right now. Look. Waving.",
					next = "waving",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 4 } },
				},
			},
		},
		help = {
			speaker = "Joe",
			next = "gift",
			lines = { "You'd do that? For an old man and his phone?" },
		},
		us = {
			speaker = "Joe",
			next = "gift",
			lines = { "You know, I think I forget that sometimes." },
		},
		waving = {
			speaker = "Joe",
			next = "gift",
			lines = { "Ha! There it is. Best wave all week." },
		},
		gift = {
			speaker = "Joe",
			lines = {
				"Here. My old stop sign. They gave me a new one, but this one's lucky.",
				"If anything ever tries to push you around, you hold that up. STOP.",
			},
		},
	},
}

return JoeRank3
