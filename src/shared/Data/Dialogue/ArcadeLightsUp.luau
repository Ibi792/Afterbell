--!strict
-- Story beat (Logic/Story, StoryService): back in the hub after Closing Time (world 4) falls. The arcade
-- flickers back on, the SOLD banner is gone, and Mr. Hollis has his color again. He tells Stillwater no.
-- Sets "storyArcadeBack" at the end.

local ArcadeLightsUp = {
	id = "ArcadeLightsUp",
	title = "Insert Coin",
	cast = { "Juno", "Hollis", "Narrator" },
	start = "street",
	nodes = {
		street = {
			speaker = "Narrator",
			lines = {
				"Back on the street, something goes bleep.",
				"Then another bleep. Then a whole chorus of them. The ARCADE sign flickers, buzzes, and lights up.",
				"The pale SOLD banner is lying in a heap on the sidewalk.",
			},
			next = "hollis",
		},
		hollis = {
			speaker = "Hollis",
			mood = "shocked",
			lines = {
				"Kids! Get over here! I just plugged everything back in. Every single cabinet.",
				"I don't know what happened. Last night I was ready to sign. This morning I woke up and thought, no way.",
			},
			options = {
				{
					text = "You look like yourself again.",
					next = "color",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "What about Stillwater's offer?",
					next = "offer",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Is the claw still rigged to be nice?",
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
				"Nicer than ever. I turned it up to extra nice. Don't tell anyone.",
			},
			next = "offer",
		},
		color = {
			speaker = "Hollis",
			mood = "normal",
			lines = {
				"Do I? Huh. I do feel like somebody turned the volume back up.",
			},
			next = "offer",
		},
		offer = {
			speaker = "Hollis",
			mood = "normal",
			lines = {
				"I called the grey suits this morning and told them the arcade isn't for sale. They got very quiet.",
				"Maybe nobody plays the old cabinets much. But somebody should get to. That's the whole point.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Told you not to go anywhere. You owe me a rematch, remember?",
			},
			options = {
				{
					text = "Let's make it a tournament.",
					next = "end",
					effects = { bond = { Juno = 1 } },
				},
				{
					text = "Stillwater won't give up that easy.",
					next = "worry",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		worry = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Yeah. If they bought one block, they're looking at others. We keep our eyes open.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Hollis",
			mood = "smirk",
			lines = {
				"Tokens are on the house today. For you two and whoever you bring along.",
				"Now go on. That high score isn't going to beat itself.",
			},
			effects = { setFlags = { "storyArcadeBack" } },
		},
	},
}

return ArcadeLightsUp
