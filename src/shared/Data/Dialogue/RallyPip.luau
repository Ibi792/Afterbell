--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Pip
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Pip agrees to come to the
-- lake on Saturday. Sets "rallyPip" at the end; the hub then shows a small sign by them (NpcController).

local RallyPip = {
	id = "RallyPip",
	title = "Pip says yes to Saturday",
	cast = { "Pip", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Pip is at the lost and found desk. A new sign on it says HI! YOU CAN SAY HI!",
			},
			next = "ask",
		},
		ask = {
			speaker = "Pip",
			mood = "worried",
			lines = {
				"A whole crowd. At night. With everyone looking. That's basically my worst nightmare in a hoodie.",
				"But you came to the desk when nobody else did. So.",
			},
			options = {
				{
					text = "You don't have to talk. Just be there with us.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "You're braver than you think, Pip.",
					next = "reply2",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Bring lost and found. Someone lost their feelings.",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Pip",
			mood = "normal",
			lines = {
				"I can do being there. I'm really good at being there.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Pip",
			mood = "smirk",
			lines = {
				"Okay, rude, but also thank you.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Pip",
			mood = "smirk",
			lines = {
				"Ha. I'll make a label. FEELINGS, ONE BOX, PLEASE CLAIM.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Pip",
			mood = "normal",
			lines = {
				"I'm in. Hoodie down. Mostly.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"Pip writes SATURDAY on their checklist and ticks the box before it even happens.",
				"Pip is coming on Saturday.",
			},
			effects = { setFlags = { "rallyPip" } },
		},
	},
}

return RallyPip
