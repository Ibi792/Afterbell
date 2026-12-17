--!strict
-- Ms. Okafor story beat at rank 3 (needs Smarts 2): the archive room, and a new zine idea.

local OkaforRank3 = {
	id = "OkaforRank3",
	title = "The archive room",
	cast = { "Okafor", "Narrator" },
	start = "open",
	nodes = {
		open = {
			speaker = "Narrator",
			lines = {
				"Ms. Okafor unlocks a tiny room behind the desk. Shelves of zines, maps, old yearbooks.",
				"It smells like dust and pencil shavings.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Okafor",
			lines = { "Thirty years of students, right here. Most of them never knew this room existed." },
			options = {
				{
					text = "This should be the best room in the school.",
					next = "best",
					effects = { bond = { Okafor = 6 } },
				},
				{
					text = "Could we sort it so people can find stuff?",
					next = "sort",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 4 } },
				},
				{
					text = "It smells like a wizard's sock drawer.",
					next = "sock",
					silly = true,
					effects = { bond = { Okafor = 4 } },
				},
			},
		},
		best = {
			speaker = "Okafor",
			lines = { "That's what I always thought. I just never figured out how to show anyone." },
			next = "idea",
		},
		sort = {
			speaker = "Okafor",
			lines = { "A catalog! You sound like a librarian. That's a compliment, I promise." },
			next = "idea",
		},
		sock = {
			speaker = "Okafor",
			lines = { "A very well-read wizard, I'll have you know." },
			next = "idea",
		},
		idea = {
			speaker = "Okafor",
			lines = { "How do I get kids to care about a dusty room when I'm leaving in a few months?" },
			options = {
				{
					text = "Start the zine again. Students make it, not you.",
					next = "zine",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 6 } },
				},
				{
					text = "Put the old zines out where everyone can see.",
					next = "display",
					effects = { bond = { Okafor = 5 } },
				},
			},
		},
		zine = {
			speaker = "Okafor",
			lines = {
				"If students run it, it keeps going after I'm gone. Oh. Oh, that's clever.",
				"I'll find the old stapler. It weighs about as much as you.",
			},
			next = "gift",
		},
		display = {
			speaker = "Okafor",
			lines = { "A little museum by the door. Let them be curious first. I like that." },
			next = "gift",
		},
		gift = {
			speaker = "Okafor",
			lines = {
				"Wait, one more thing. Here's a library card. A special one.",
				"It never expires. Like a good book. Or a good friend.",
			},
		},
	},
}

return OkaforRank3
