--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Dex
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Dex agrees to come to the
-- lake on Saturday. Sets "rallyDex" at the end; the hub then shows a small sign by them (NpcController).

local RallyDex = {
	id = "RallyDex",
	title = "Dex says yes to Saturday",
	cast = { "Dex", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"Dex is in the workshop. Bolt the robot wobbles over and beeps at you.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Dex",
			mood = "worried",
			lines = {
				"A big crowd? People will see Bolt. People will see my ideas.",
				"But I showed the club last week and nobody laughed. Okay, one kid did, but it was the good kind.",
			},
			options = {
				{
					text = "Bring Bolt. He's part of the crew.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Your ideas are good, Dex. Saturday needs them.",
					next = "reply2",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can Bolt carry the snacks?",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Dex",
			mood = "smirk",
			lines = {
				"Bolt, did you hear that? You're crew. He did a happy beep.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Dex",
			mood = "normal",
			lines = {
				"I could build something loud. Like, really loud. A robot that cheers.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Dex",
			mood = "smirk",
			lines = {
				"Bolt can carry one cracker. That's his max. He's very proud of it.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Dex",
			mood = "normal",
			lines = {
				"I'm in. Me and Bolt. Mostly Bolt. Okay, both of us.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"Bolt beeps twice. Dex says that means yes in robot.",
				"Dex is coming on Saturday.",
			},
			effects = { setFlags = { "rallyDex" } },
		},
	},
}

return RallyDex
