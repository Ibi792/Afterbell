--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Okafor
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Okafor agrees to come to the
-- lake on Saturday. Sets "rallyOkafor" at the end; the hub then shows a small sign by them (NpcController).

local RallyOkafor = {
	id = "RallyOkafor",
	title = "Ms. Okafor says yes to Saturday",
	cast = { "Okafor", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Ms. Okafor is stamping returns. One box on the cart is labeled SATURDAY.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"I already told you I'm coming. But you asked properly, and I like that in a person.",
				"I'm bringing a flashlight, the sandwiches, and the library's old megaphone from the fire drills.",
			},
			options = {
				{
					text = "Thank you for coming with us.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "A library megaphone? Isn't that the opposite of shh?",
					next = "reply2",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can I borrow it for morning announcements?",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"Thank you for asking. Thirty years is a long time to sit something out.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"It mostly says shh. On Saturday it says the opposite.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"Absolutely not. Ask me again after Saturday.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"The library stays open, and so does this town. See you at the lake.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"She drops one last book in the return slot. It lands with a very loud thump. On purpose.",
				"Ms. Okafor is coming on Saturday.",
			},
			effects = { setFlags = { "rallyOkafor" } },
		},
	},
}

return RallyOkafor
