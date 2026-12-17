--!strict
-- Priya's first after school hangout. She's making posters for five clubs at once.
-- Played by HangoutService in After school once you've met her. Uses up the After school block.

local PriyaHangout1 = {
	id = "PriyaHangout1",
	title = "Five posters",
	cast = { "Priya" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Priya",
			lines = {
				"Oh good, it's you. I have five posters due tomorrow and one marker that works.",
				"Want to help? You can do the glitter. Nobody trusts me with glitter.",
			},
			options = {
				{
					text = "Sure. Hand me the glitter.",
					next = "posters",
					effects = { stats = { Style = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "Why five posters? That's a lot for one person.",
					next = "why",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "I'll do the glitter. All of it. Everywhere.",
					next = "everywhere",
					silly = true,
					effects = { bond = { Priya = 3 } },
				},
			},
		},
		posters = {
			speaker = "Priya",
			lines = { "Okay, you're a natural. Garden club has never looked this sparkly." },
			next = "nobody",
		},
		why = {
			speaker = "Priya",
			lines = { "Because if I don't do it, who will? Probably someone. But what if they don't?" },
			next = "nobody",
		},
		everywhere = {
			speaker = "Priya",
			lines = { "Okay, there's glitter on my clipboard now. Forever.", "...It's kind of nice." },
			next = "nobody",
		},
		nobody = {
			speaker = "Priya",
			lines = {
				"Can I tell you something weird? I don't really like the debate team.",
				"I joined because I thought people would think I was smart.",
			},
			options = {
				{
					text = "You don't have to do stuff just to impress people.",
					next = "impress",
					effects = { stats = { Heart = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "What do you actually like?",
					next = "like",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "I'd join a debate team about snacks. Chips versus pretzels.",
					next = "snacks",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Priya = 2 } },
				},
			},
		},
		impress = {
			speaker = "Priya",
			lines = { "Easy for you to say. You're new. Nobody expects anything from you yet." },
			next = "bye",
		},
		like = {
			speaker = "Priya",
			lines = { "Gardening. Is that boring? I like making things grow. Slowly." },
			next = "bye",
		},
		snacks = {
			speaker = "Priya",
			lines = { "Pretzels. Obviously. I would destroy you in that debate." },
			next = "bye",
		},
		bye = {
			speaker = "Priya",
			lines = { "Thanks for helping. Really. That was the first fun hour I've had all week." },
			effects = { bond = { Priya = 3 } },
		},
	},
}

return PriyaHangout1
