--!strict
-- Story beat (Logic/Story, StoryService): the start of Act 2, The Quiet Town. The day after the badge.
-- Stillwater has bought the arcade's block: a SOLD banner over the window, the sign switched off, and
-- Mr. Hollis sitting on the step, going grey. Then the Afterbell rings in broad daylight, and for the
-- first time a grown-up looks up at it. Sets "storyArcade" at the end.

local ArcadeGoesDark = {
	id = "ArcadeGoesDark",
	title = "Act 2: The Quiet Town",
	cast = { "Juno", "Hollis", "Narrator" },
	start = "street",
	nodes = {
		street = {
			speaker = "Narrator",
			lines = {
				"The next day. Something on the street is wrong, and it takes a second to see what.",
				"The arcade is quiet. No bleeps, no music. The big ARCADE sign is switched off.",
				"A pale banner hangs over the window: SOLD. A STILLWATER CALM CENTER IS COMING SOON.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"They bought the whole block. Overnight. Mr. Hollis didn't even put up a goodbye sign.",
				"That arcade is where I go when I don't want to go home yet. Since I was like eight.",
			},
			options = {
				{
					text = "We'll figure out how to get it back.",
					next = "hollis",
					effects = { bond = { Juno = 1 } },
				},
				{
					text = "Where is Mr. Hollis, though?",
					next = "hollis",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "A Calm Center? Is that a nap arcade?",
					next = "nap",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		nap = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Insert one token, receive one feeling less. High score is whoever cares the least.",
				"...Okay, that's too real. That's not funny. It's a little funny.",
			},
			next = "hollis",
		},
		hollis = {
			speaker = "Narrator",
			lines = {
				"Mr. Hollis is sitting on the step by the door, a bag of tokens in his lap. He doesn't look up.",
				"His bright bowling shirt looks washed out. Like someone turned his color down.",
			},
			next = "hollisTalks",
		},
		hollisTalks = {
			speaker = "Hollis",
			mood = "worried",
			lines = {
				"Oh. Hey, kids. Nah, it's fine. They made a fair offer.",
				"Nobody plays the old cabinets anymore anyway. Maybe it's time the place got... quiet.",
			},
			options = {
				{
					text = "People still love it here. We do.",
					next = "flat",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Who made the offer? Stillwater?",
					next = "flat",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "So... can I have the claw machine?",
					next = "claw",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		claw = {
			speaker = "Hollis",
			mood = "smirk",
			lines = {
				"Ha. The claw's been rigged to be nice since 1998. Don't tell anyone.",
				"...Anyway. It was a fair offer.",
			},
			next = "flat",
		},
		flat = {
			speaker = "Hollis",
			mood = "normal",
			lines = {
				"Nice folks. Grey suits. Very calm. They said I'd feel better once I stopped worrying about it.",
				"And I do, I guess. I don't feel much of anything.",
			},
			next = "bell",
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"Then it rings. Deep, slow, wrong. The Afterbell. But it's the middle of the day.",
				"And Mr. Hollis lifts his head. For one second he looks right at the school, like he heard it too.",
				"Then his face goes flat again, and he goes back to counting tokens.",
			},
			next = "heard",
		},
		heard = {
			speaker = "Juno",
			mood = "shocked",
			lines = {
				"He heard it. A grown-up heard it. That's never happened.",
				"If the Underside is building a world out of him now... it's not just kids anymore. It's the town.",
			},
			options = {
				{
					text = "Then we go down there for him.",
					next = "end",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Stillwater buys a place, and then it goes grey.",
					next = "end",
					effects = { stats = { Smarts = 1 } },
				},
			},
		},
		["end"] = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"I don't know where the way in is yet. But when it opens, we go in for him. Together.",
				"And Mr. Hollis? You still owe me a rematch on the claw machine. So don't go anywhere.",
			},
			effects = { setFlags = { "storyArcade" } },
		},
	},
}

return ArcadeGoesDark
