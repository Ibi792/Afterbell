--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Joe
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Joe agrees to come to the
-- lake on Saturday. Sets "rallyJoe" at the end; the hub then shows a small sign by them (NpcController).

local RallyJoe = {
	id = "RallyJoe",
	title = "Grandpa Joe says yes to Saturday",
	cast = { "Joe", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Grandpa Joe is at the crosswalk, stop sign up, waving at every kid who goes by.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Joe",
			mood = "normal",
			lines = {
				"Saturday? I'll be there. Somebody has to get the whole town across that road to the lake.",
				"And I'm not sitting in a quiet house that night. Not with all of you out there.",
			},
			options = {
				{
					text = "We'll walk over together.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Wear the vest. They'll see you from the lake.",
					next = "reply2",
					effects = { stats = { Style = 1 } },
				},
				{
					text = "Can you stop Pale with the stop sign?",
					next = "reply3",
					silly = true,
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Joe",
			mood = "normal",
			lines = {
				"I'd like that. I really would.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Joe",
			mood = "smirk",
			lines = {
				"Brightest vest in Kessler. Never leaves my back.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Joe",
			mood = "smirk",
			lines = {
				"It's worked on every car for forty years. Worth a try.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Joe",
			mood = "normal",
			lines = {
				"I'm in. Look both ways, then look out, Stillwater.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"He holds up the stop sign and gives you a big wave, the kind he saves for his grandkids.",
				"Grandpa Joe is coming on Saturday.",
			},
			effects = { setFlags = { "rallyJoe" } },
		},
	},
}

return RallyJoe
