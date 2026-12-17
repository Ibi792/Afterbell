--!strict
-- Dex, rank 3 story beat. The science club. Gives you the Circuit Band.

local DexRank3 = {
	id = "DexRank3",
	title = "Science club",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = {
				"The science club has a show-and-tell next week. I want to bring the high-five robot.",
				"But what if it breaks? What if they laugh? What if someone asks how the servo works and I freeze?",
			},
			options = {
				{
					text = "Then we practice until you can't freeze.",
					next = "practice",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "If they laugh, I'll be right there with you.",
					next = "there",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "If it breaks, call it modern art.",
					next = "art",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 4 } },
				},
			},
		},
		practice = {
			speaker = "Dex",
			lines = { "Practice. Okay. Ask me questions. Hard ones. I can do this." },
			next = "mid",
		},
		there = {
			speaker = "Dex",
			lines = { "You'd come? To science club? On purpose?" },
			next = "mid",
		},
		art = {
			speaker = "Dex",
			lines = { "Modern art. I'm writing that on a sign. Just in case." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = { "Okay. I'm doing it. I'm signing up. Before I chicken out." },
			options = {
				{
					text = "You've got this, Dex.",
					next = "got",
					effects = { stats = { Nerve = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "I'm proud of you.",
					next = "proud",
					effects = { stats = { Heart = 1 }, bond = { Dex = 5 } },
				},
				{
					text = "Bolt, give him a pep talk. In beeps.",
					next = "beeps",
					silly = true,
					effects = { bond = { Dex = 4 } },
				},
			},
		},
		got = {
			speaker = "Dex",
			next = "gift",
			lines = { "I've got this. I've got this. Okay, mostly." },
		},
		proud = {
			speaker = "Dex",
			next = "gift",
			lines = { "Nobody's ever said that about a robot thing. Thanks." },
		},
		beeps = {
			speaker = "Dex",
			next = "gift",
			lines = { "Beep boop beep. He says 'you got this.' Or 'feed me.' Same tone." },
		},
		gift = {
			speaker = "Dex",
			lines = {
				"Oh, I made you something. A bracelet with a little circuit in it.",
				"The light blinks when you're being brave. Okay, it blinks all the time. But you're always brave.",
			},
		},
	},
}

return DexRank3
