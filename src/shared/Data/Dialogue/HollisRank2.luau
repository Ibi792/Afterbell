--!strict
-- Mr. Hollis story beat at rank 2: a slow day. He jokes about it, but he's worried.

local HollisRank2 = {
	id = "HollisRank2",
	title = "A slow day",
	cast = { "Hollis", "Narrator" },
	start = "quiet",
	nodes = {
		quiet = {
			speaker = "Narrator",
			lines = {
				"The arcade is empty. Every game is blinking, but nobody is playing.",
				"Mr. Hollis is stacking tokens into a very tall, very wobbly tower.",
			},
			next = "joke",
		},
		joke = {
			speaker = "Hollis",
			lines = { "Welcome to the quietest arcade in town! No lines, no waiting. Ha. Ha." },
			options = {
				{
					text = "You're joking, but you seem kind of worried.",
					next = "worried",
					effects = { bond = { Hollis = 6 } },
				},
				{
					text = "Maybe it's just a slow day?",
					next = "slow",
					effects = { stats = { Heart = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "That token tower is about to win a high score.",
					next = "tower",
					silly = true,
					effects = { bond = { Hollis = 4 } },
				},
			},
		},
		worried = {
			speaker = "Hollis",
			lines = {
				"...Yeah. You caught me. It's been a lot of slow days.",
				"I keep thinking maybe arcades just aren't cool anymore.",
			},
			next = "think",
		},
		slow = {
			speaker = "Hollis",
			lines = { "That's what I keep telling myself. It's been a lot of slow days, though." },
			next = "think",
		},
		tower = {
			speaker = "Hollis",
			lines = { "Forty-two tokens high! New record. Too bad nobody's here to see it." },
			next = "think",
		},
		think = {
			speaker = "Hollis",
			lines = { "This place is my whole world, kid. I don't want it to just fade out." },
			options = {
				{
					text = "It won't. I like it here. A lot.",
					effects = { stats = { Heart = 1 }, bond = { Hollis = 5 } },
				},
				{
					text = "Let's figure out how to bring people back.",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 4 } },
				},
			},
		},
	},
}

return HollisRank2
