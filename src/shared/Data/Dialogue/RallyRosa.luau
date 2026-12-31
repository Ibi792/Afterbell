--!strict
-- Story beat (Logic/Story, StoryService): Act 3, rallying the town. Plays once your side Bond with Rosa
-- is rank 3 or higher, any day after One Quiet Night (one rally scene a day). Rosa agrees to come to the
-- lake on Saturday. Sets "rallyRosa" at the end; the hub then shows a small sign by them (NpcController).

local RallyRosa = {
	id = "RallyRosa",
	title = "Rosa says yes to Saturday",
	cast = { "Rosa", "Narrator" },
	start = "intro",
	nodes = {
		intro = {
			speaker = "Narrator",
			lines = {
				"The art room is loud again. Paint on the tables, music on, three new kids at the easels.",
				"Rosa waves you over with a brush.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Rosa",
			mood = "worried",
			lines = {
				"Saturday? At the lake? With Stillwater handing out Calm and the whole town watching?",
				"A few weeks ago I'd have hidden in here with the door shut.",
			},
			options = {
				{
					text = "Bring your sketchbook. Draw the loudest night ever.",
					next = "reply1",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "You finished a painting. You can do scary things now.",
					next = "reply2",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Someone has to paint NO THANKS on all the Calm cans.",
					next = "reply3",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		reply1 = {
			speaker = "Rosa",
			mood = "smirk",
			lines = {
				"Okay, that's a really good pitch. I hate how good it is.",
			},
			next = "yes",
		},
		reply2 = {
			speaker = "Rosa",
			mood = "normal",
			lines = {
				"...Yeah. I did, didn't I.",
			},
			next = "yes",
		},
		reply3 = {
			speaker = "Rosa",
			mood = "smirk",
			lines = {
				"Tempting. Ms. Hale would give me the kindest detention ever written.",
			},
			next = "yes",
		},
		yes = {
			speaker = "Rosa",
			mood = "normal",
			lines = {
				"I'm in. I'll make a banner so big Pale can see it from under the lake.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"Rosa pins a fresh sheet to the easel and writes SATURDAY across the top in pink.",
				"Rosa is coming on Saturday.",
			},
			effects = { setFlags = { "rallyRosa" } },
		},
	},
}

return RallyRosa
