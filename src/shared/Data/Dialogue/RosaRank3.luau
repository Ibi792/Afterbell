--!strict
-- Rosa story beat at rank 3 (needs Style 2): the real sketchbook, full of unfinished pages.

local RosaRank3 = {
	id = "RosaRank3",
	title = "The real sketchbook",
	cast = { "Rosa", "Narrator" },
	start = "open",
	nodes = {
		open = {
			speaker = "Narrator",
			lines = {
				"Rosa hands you her sketchbook. Every page is half a drawing.",
				"Half a dog. Half a city. Half a person waving.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Rosa",
			lines = { "So. Yeah. That's the whole collection. Say something before I die of embarrassment." },
			options = {
				{
					text = "These are good. You stop right when they get good.",
					next = "notice",
					effects = { bond = { Rosa = 6 } },
				},
				{
					text = "Half a city is still more city than I can draw.",
					next = "city",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "The half dog looks like he's waiting for his other half.",
					next = "dog",
					silly = true,
					effects = { bond = { Rosa = 4 } },
				},
			},
		},
		notice = {
			speaker = "Rosa",
			lines = { "...You're right. The second it starts looking like something, I freeze." },
			next = "idea",
		},
		city = {
			speaker = "Rosa",
			lines = { "Ha. Thanks. Still. I froze on every single one." },
			next = "idea",
		},
		dog = {
			speaker = "Rosa",
			lines = { "Poor guy. He's been waiting since September." },
			next = "idea",
		},
		idea = {
			speaker = "Rosa",
			lines = { "What do I do? I can't make them perfect, so I don't make them at all." },
			options = {
				{
					text = "Finish one ugly on purpose. Just to see.",
					next = "ugly",
					effects = { stats = { Style = 1 }, bond = { Rosa = 6 } },
				},
				{
					text = "Finish the dog. He's waited long enough.",
					next = "finishDog",
					effects = { bond = { Rosa = 5 } },
				},
			},
		},
		ugly = {
			speaker = "Rosa",
			lines = {
				"Ugly on purpose. Then if it's bad, it's supposed to be bad.",
				"That's sneaky. I like it.",
			},
			next = "gift",
		},
		finishDog = {
			speaker = "Rosa",
			lines = { "Okay. For the dog. He deserves legs." },
			next = "gift",
		},
		gift = {
			speaker = "Rosa",
			lines = {
				"Oh! Before I forget. Here. My old brush.",
				"It finished more paintings than I ever did. Maybe it'll help you finish stuff too.",
			},
		},
	},
}

return RosaRank3
