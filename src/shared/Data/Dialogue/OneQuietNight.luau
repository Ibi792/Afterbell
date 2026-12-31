--!strict
-- Story beat (Logic/Story, StoryService): the day after Ms. Hale comes back. Act 3 opens. Every phone in
-- school buzzes with Stillwater's new event, One Quiet Night: the whole town at the lake on Saturday,
-- free Calm for everyone. Priya works out the plan (every grey jar was a test run, and with the whole
-- town in one place when the Afterbell rings, Augustin Pale can open the Underside wide and bottle
-- everyone at once). Ms. Okafor saw a silent city under the lake as a kid. Ms. Hale got a message from
-- Pale. Ms. Okafor says she's coming on the big night, Ms. Hale keeps the school loud, and Juno says
-- everyone the crew helped should be there too (sets up the side Bond friends pushing back, docs/STORY.md).
-- Sets "storyPale" at the end. The hub's billboard gets a ONE QUIET NIGHT banner (Kits.OneQuietNight).

local OneQuietNight = {
	id = "OneQuietNight",
	title = "Act 3: One Quiet Night",
	cast = { "Juno", "Priya", "Theo", "Okafor", "Hale", "Narrator" },
	start = "buzz",
	nodes = {
		buzz = {
			speaker = "Narrator",
			lines = {
				"First period. Every phone in the room buzzes at the same time. Even the teacher's.",
				"STILLWATER: ONE QUIET NIGHT. This Saturday, the whole town, down by the lake. Free Calm for everyone.",
				"Out the window, a new banner is going up under the billboard on the street.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Free stuff from a company that bottles feelings. Love that. Zero red flags.",
			},
			options = {
				{
					text = "Why the whole town, all at once?",
					next = "priya",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "We have to stop it. Today.",
					next = "theo",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Okay, but what flavor is Calm?",
					next = "flavor",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		flavor = {
			speaker = "Theo",
			mood = "smirk",
			lines = {
				"I asked a guy at the mall once. He said it tastes like nothing. On purpose. That's the whole pitch.",
			},
			next = "priya",
		},
		theo = {
			speaker = "Theo",
			mood = "worried",
			lines = {
				"Hold up. Before we go charging anywhere, somebody explain what Saturday actually is.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"I made a chart. Don't laugh. Every grey jar we found, every world, every person who went quiet.",
				"They were tests. One person at a time. Saturday isn't one person. It's everybody, in one place, when the Afterbell rings.",
				"He's not going to open one Hollow. He's going to open the whole Underside at once and bottle the town in one night.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"When I followed the bell as a girl, I saw something under that lake. A city. Flat grey roofs, no doors, no sound.",
				"I told myself I made it up. I think he's been building it ever since.",
			},
			next = "hale",
		},
		hale = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"He sent me a message last night. I'll read it, because I'm done keeping his secrets.",
				'"Thank you for your help with the school. After Saturday, nobody in Kessler will ever have to wait for tomorrow again."',
			},
			options = {
				{
					text = "He thinks he's helping. That's the scary part.",
					next = "helping",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Then Saturday, we're there first.",
					next = "first",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		helping = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"I know. I thought I was helping too. It's very easy to believe, when the other choice is saying sorry.",
			},
			next = "first",
		},
		first = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"I heard the Afterbell as a kid and pretended I didn't for thirty years. I'm finished pretending.",
				"Saturday, I'm coming down with you. Somebody has to bring a flashlight and a decent sandwich.",
			},
			options = {
				{
					text = "Welcome to the crew, Ms. Okafor.",
					next = "school",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Are you sure? It gets really weird down there.",
					next = "weird",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Do we get library cards for the Underside?",
					next = "card",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		weird = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"I run a school library. I have found things in the returns slot you would not believe.",
			},
			next = "school",
		},
		card = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"Overdue fines are double down there. Bring it back on time.",
			},
			next = "school",
		},
		school = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"I can't hear the bell. But I can keep this school open Saturday night, every light on, the art room full of paint.",
				"If he wants a quiet town, we'll give him the loudest building in it.",
			},
			next = "town",
		},
		town = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"And we don't do this alone. Mr. Hollis. Mrs. Lim. Rosa, Pip, Grandpa Joe. Everybody we helped.",
				"Pale wants a town that keeps quiet. So we bring the people who stopped keeping quiet.",
			},
			options = {
				{
					text = "Let's go ask every one of them.",
					next = "end",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Saturday, then. Kessler gets loud.",
					next = "end",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"The bell for second period rings. Just the normal one, bright and loud.",
				"Outside, the banner under the billboard snaps in the wind: ONE QUIET NIGHT. SATURDAY.",
				"Somewhere under the lake, a silent city is waiting.",
			},
			effects = { setFlags = { "storyPale" } },
		},
	},
}

return OneQuietNight
