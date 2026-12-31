--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Lim
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Lim agrees to come to the
-- lake on Saturday. Sets "rallyLim" at the end; the hub then shows a small sign by them (NpcController).

local RallyLim = {
	id = "RallyLim",
	title = "Mrs. Lim says yes to Saturday",
	cast = { "Lim", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Mrs. Lim is humming at her stand. The sign says LAKEDAY NOODLES, OPEN.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Lim",
			mood = "worried",
			lines = {
				"They cancelled my Lakeday, and now they want a quiet party at my lake?",
			},
			options = {
				{
					text = "Then let's have a real one instead.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "You'd really come down there?",
					next = "reply2",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Make them extra spicy, so nobody can stay calm.",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Lim",
			mood = "smirk",
			lines = {
				"Now you're talking. Nobody stays quiet with warm noodles in their hands.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Lim",
			mood = "normal",
			lines = {
				"I waited years to open this stand. I'm done waiting to be brave.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Lim",
			mood = "smirk",
			lines = {
				"Now that is a plan I respect.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Lim",
			mood = "normal",
			lines = {
				"I'm in. I'll bring my big pot. Noodles for the whole town.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"She writes SATURDAY in her little recipe notebook, right under Grandma's broth.",
				"Mrs. Lim is coming on Saturday.",
			},
			effects = { setFlags = { "rallyLim" } },
		},
	},
}

return RallyLim
