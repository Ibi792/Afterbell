--!strict
-- Story beat (Logic/Story, StoryService): Act 1, after the Lonely Jukebox's first clear. Juno has her color
-- back. She noticed what you noticed: grey jars in the corners, and a grey suit watching from a doorway.
-- Then the first townsperson greying out up top: Grandpa Joe stopped waving. Sets "storyJukebox" at the end.

local AfterJukebox = {
	id = "AfterJukebox",
	title = "Act 1: Somebody was watching",
	cast = { "Juno", "Narrator" },
	start = "back",
	nodes = {
		back = {
			speaker = "Narrator",
			lines = {
				"Back up top. The street sounds normal. Juno is leaning on the wall by the gate, in full color again.",
			},
			next = "thanks",
		},
		thanks = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"So. That was my stuff down there. The jukebox. The empty party.",
				"I'm not going to make a speech. Just... thanks for not leaving.",
			},
			options = {
				{
					text = "You'd have done the same for me.",
					next = "jars",
					effects = { bond = { Juno = 1 } },
				},
				{
					text = "It was a pretty great party, honestly.",
					next = "party",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		party = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"The punch bowl tried to eat me.",
				"...Okay, the music was good. Don't tell anyone.",
			},
			next = "jars",
		},
		jars = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Did you see the jars? Grey ones, in the corners of every room.",
				"And somebody in a grey suit, standing in a doorway. No face. Just watching us.",
			},
			options = {
				{
					text = "I saw it. It wasn't part of your world.",
					next = "notMine",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Maybe the Underside just has weird decor.",
					next = "notMine",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		notMine = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Everything down there was mine. The songs, the empty chairs. I knew it all.",
				"Except the jars. Those felt like somebody else put them there.",
			},
			next = "joe",
		},
		joe = {
			speaker = "Narrator",
			lines = {
				"Across the street, Grandpa Joe sits on his bench. He always waves at everybody.",
				"Today he doesn't. He just stares at the road. His coat looks a little less red than it used to.",
			},
			next = "noticed",
		},
		noticed = {
			speaker = "Juno",
			mood = "shocked",
			lines = {
				"Is it just me, or does he look... grey?",
				"That's what was happening to me. I didn't even notice until it stopped.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"Okay. We keep our eyes open. Jars, grey suits, people going quiet.",
				"Go say hi to him sometime. People notice when somebody notices them.",
			},
			effects = { setFlags = { "storyJukebox" } },
		},
	},
}

return AfterJukebox
