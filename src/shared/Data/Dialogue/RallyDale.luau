--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Dale
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Dale agrees to come to the
-- lake on Saturday. Sets "rallyDale" at the end; the hub then shows a small sign by them (NpcController).

local RallyDale = {
	id = "RallyDale",
	title = "Coach Dale says yes to Saturday",
	cast = { "Dale", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Coach Dale is setting out cones on the field. More kids at practice than you've ever seen.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Dale",
			mood = "normal",
			lines = {
				"One Quiet Night. The whole town, quiet. That's the opposite of a pep rally.",
				"You taught me something. Yelling doesn't get people to show up. Asking them does.",
			},
			options = {
				{
					text = "So I'm asking. Will you come on Saturday?",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Bring the whistle. Loud is good on Saturday.",
					next = "reply2",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Do we have to do laps around the lake first?",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Dale",
			mood = "smirk",
			lines = {
				"You learn fast. Better than I did.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Dale",
			mood = "smirk",
			lines = {
				"Loud and kind. I'm still practicing the kind part.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Dale",
			mood = "smirk",
			lines = {
				"Two laps. Warm-up. Then we save the town.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Dale",
			mood = "normal",
			lines = {
				"Count me in. I'll bring the whole team. Nobody greys out on my watch.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"He blows the whistle once, short and happy. The kids on the field cheer for no reason.",
				"Coach Dale is coming on Saturday.",
			},
			effects = { setFlags = { "rallyDale" } },
		},
	},
}

return RallyDale
