--!strict
-- Meeting Grandpa Joe. No stat needed.

local JoeIntro = {
	id = "JoeIntro",
	title = "The crossing guard",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Look left, look right, look left again! Good. You'd make a fine crossing guard.",
				"Name's Joe. Everybody calls me Grandpa Joe. Even the dogs.",
			},
			options = {
				{
					text = "Nice to meet you, Grandpa Joe.",
					next = "nice",
					effects = { stats = { Heart = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Do you know everyone who walks by?",
					next = "know",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "The dogs call you that? Out loud?",
					next = "dogs",
					silly = true,
					effects = { bond = { Joe = 3 } },
				},
			},
		},
		nice = {
			speaker = "Joe",
			lines = { "Manners! Somebody raised you right." },
			next = "mid",
		},
		know = {
			speaker = "Joe",
			lines = { "Every kid, every car, every mail carrier. Forty years on this corner." },
			next = "mid",
		},
		dogs = {
			speaker = "Joe",
			lines = { "Well, they bark it. I can tell." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = { "I wave at everybody. Keeps the day bright. Then I go home and it's real quiet." },
			options = {
				{
					text = "Quiet how?",
					next = "quiet",
					effects = { stats = { Heart = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "I'll wave back every day. Deal?",
					next = "deal",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Want me to come over and be loud? I'm great at loud.",
					next = "loud",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 3 } },
				},
			},
		},
		quiet = {
			speaker = "Joe",
			lines = {
				"Oh, the grandkids moved across the country last spring. Long story. Come back and I'll tell it.",
			},
		},
		deal = {
			speaker = "Joe",
			lines = { "Deal! Shake on it. Firm grip. Good." },
		},
		loud = {
			speaker = "Joe",
			lines = { "Ha! You'd give my neighbors a fright. Come back tomorrow, kiddo." },
		},
	},
}

return JoeIntro
