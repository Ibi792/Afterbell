--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Hollis
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Hollis agrees to come to the
-- lake on Saturday. Sets "rallyHollis" at the end; the hub then shows a small sign by them (NpcController).

local RallyHollis = {
	id = "RallyHollis",
	title = "Mr. Hollis says yes to Saturday",
	cast = { "Hollis", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"The arcade is loud again. Mr. Hollis is polishing a cabinet that blinks PLAYER 2 PRESS START.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Hollis",
			mood = "normal",
			lines = {
				"Stillwater tried to turn off my lights. You turned them back on.",
				"Saturday at the lake? I'll bring a generator and the loudest pinball machine I own.",
			},
			options = {
				{
					text = "Thanks, Mr. Hollis. It means a lot.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Is that maybe too loud?",
					next = "reply2",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Free tokens for everyone who stays in color?",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Hollis",
			mood = "smirk",
			lines = {
				"Player two, pressing start.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Hollis",
			mood = "smirk",
			lines = {
				"No such thing. Not this week.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Hollis",
			mood = "smirk",
			lines = {
				"Free tokens for everyone, period. I'm feeling generous.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Hollis",
			mood = "normal",
			lines = {
				"I'm in. Kessler isn't going out of style on my watch.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"He punches a high score into the cabinet: SAT. It flashes in big pink letters.",
				"Mr. Hollis is coming on Saturday.",
			},
			effects = { setFlags = { "rallyHollis" } },
		},
	},
}

return RallyHollis
