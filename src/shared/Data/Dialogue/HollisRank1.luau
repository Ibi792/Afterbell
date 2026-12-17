--!strict
-- Mr. Hollis story beat at rank 1: the oldest cabinet in the arcade.

local HollisRank1 = {
	id = "HollisRank1",
	title = "The oldest cabinet",
	cast = { "Hollis" },
	start = "cabinet",
	nodes = {
		cabinet = {
			speaker = "Hollis",
			lines = {
				"See this one in the corner? Comet Catcher. Oldest game in the place.",
				"I got my very first high score on it when I was about your age.",
			},
			options = {
				{
					text = "What was it like, getting that first score?",
					next = "first",
					effects = { bond = { Hollis = 6 } },
				},
				{
					text = "How does it still work after all this time?",
					next = "works",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 3 } },
				},
				{
					text = "Did you put HOL on it with a marker?",
					next = "marker",
					silly = true,
					effects = { bond = { Hollis = 4 } },
				},
			},
		},
		first = {
			speaker = "Hollis",
			lines = {
				"Like fireworks! I typed H-O-L so slow so I wouldn't mess it up.",
				"My whole street came in to see it. Best day ever.",
			},
			next = "later",
		},
		works = {
			speaker = "Hollis",
			lines = { "Lots of love and a little screwdriver. I fix her myself every Sunday." },
			next = "later",
		},
		marker = {
			speaker = "Hollis",
			lines = { "Ha! No, but I did once draw a tiny trophy on the side. Shh." },
			next = "later",
		},
		later = {
			speaker = "Hollis",
			lines = { "Back then this place was packed every night. Now it's mostly me and the beeps." },
			options = {
				{
					text = "Then I'll come make some noise with you.",
					effects = { bond = { Hollis = 5 } },
				},
				{
					text = "Show me how to play Comet Catcher?",
					effects = { stats = { Nerve = 1 }, bond = { Hollis = 4 } },
				},
			},
		},
	},
}

return HollisRank1
