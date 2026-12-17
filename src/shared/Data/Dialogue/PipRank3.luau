--!strict
-- Pip story beat at rank 3 (needs Heart 2): why Pip hides in the hoodie and behind the desk.

local PipRank3 = {
	id = "PipRank3",
	title = "Hoodie up",
	cast = { "Pip", "Narrator" },
	start = "quiet",
	nodes = {
		quiet = {
			speaker = "Narrator",
			lines = {
				"Pip is quieter than usual today. The hoodie is all the way up.",
				"They slide a sticky note across the desk. It says: can I tell you a thing.",
			},
			next = "thing",
		},
		thing = {
			speaker = "Pip",
			lines = {
				"I picked lost and found because I get to help without really talking to anyone.",
				"Talking to people is scary. The desk is like a wall I can hide behind.",
			},
			options = {
				{
					text = "You talk to me just fine. That counts.",
					next = "counts",
					effects = { bond = { Pip = 6 } },
				},
				{
					text = "Lots of people feel that way. You're not weird.",
					next = "notWeird",
					effects = { stats = { Heart = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "The desk is a great wall. Very sturdy. Ten out of ten.",
					next = "wall",
					silly = true,
					effects = { bond = { Pip = 4 } },
				},
			},
		},
		counts = {
			speaker = "Pip",
			lines = { "...Huh. I didn't even notice. You're easy to talk to. That's not fair." },
			next = "idea",
		},
		notWeird = {
			speaker = "Pip",
			lines = { "Really? I thought everyone else just knew how. Like a class I missed." },
			next = "idea",
		},
		wall = {
			speaker = "Pip",
			lines = { "Ha! It does have a good drawer. Okay. That helped a little." },
			next = "idea",
		},
		idea = {
			speaker = "Pip",
			lines = {
				"I want people to come by. Not just for their stuff. But how do I do that from behind a wall?",
			},
			options = {
				{
					text = "Make the wall something people want to see.",
					next = "board",
					effects = { stats = { Style = 1 }, bond = { Pip = 6 } },
				},
				{
					text = "Start small. Just say hi to one person.",
					next = "small",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 5 } },
				},
			},
		},
		board = {
			speaker = "Pip",
			lines = {
				"A wall people want to see. Like a board. With pictures! Okay, my brain is going fast now.",
			},
			next = "gift",
		},
		small = {
			speaker = "Pip",
			lines = { "One hi. I can do one hi. Probably. You'll be here for backup, right?" },
			next = "gift",
		},
		gift = {
			speaker = "Pip",
			lines = {
				"Um. This was in the lost and found for a whole year. Nobody came for it.",
				"I think it's lucky. I want you to have it. Is that weird?",
			},
		},
	},
}

return PipRank3
