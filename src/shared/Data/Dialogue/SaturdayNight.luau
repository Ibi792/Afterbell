--!strict
-- Story beat (Logic/Story, StoryService): Act 3, step 2, Saturday night at the lake. Never plays by
-- itself: the player starts it with the I'M READY button in an Evening after One Quiet Night
-- (Story.saturdayOpen). The town is there with their Calm cans, Pale talks on the big screen, the
-- Afterbell rings for everyone at once and the crowd starts to grey. Then every friend who said yes
-- (Story.rallied) shouts one line and keeps a piece of the crowd in color. Their nodes carry
-- `ifFlag = "shout<Id>"`, which the server sets right before the scene (Story.shoutFlags), so anyone
-- who didn't say yes is skipped. The crowd line at the end picks by "crowdSome" / "crowdAll"
-- (Story.crowdFlags). Ends with the lake opening onto Pale's silent city (world 8, next).
-- Sets "storySaturday" at the end.

local SaturdayNight = {
	id = "SaturdayNight",
	title = "Act 3: Saturday night",
	cast = {
		"Narrator",
		"Juno",
		"Priya",
		"Theo",
		"Hale",
		"Rosa",
		"Okafor",
		"Dale",
		"Pip",
		"Hollis",
		"Lim",
		"Joe",
		"Dex",
	},
	start = "arrive",
	nodes = {
		arrive = {
			speaker = "Narrator",
			lines = {
				"Saturday night. The whole town is down by the lake. Folding chairs, paper lanterns, a big screen on the pier.",
				"Stillwater staff in grey vests hand out cans of Calm. Nobody is talking much.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"It's so quiet. It's a whole town and I can hear the water.",
				"Okay. Whatever happens, we stick together. Deal?",
			},
			options = {
				{
					text = "Deal. Nobody gets left out tonight.",
					next = "theo",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Deal. Let's be the loudest thing here.",
					next = "theo",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Deal. Also I'm keeping the glow sticks.",
					next = "glow",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		glow = {
			speaker = "Theo",
			mood = "smirk",
			lines = {
				"You brought glow sticks to a Calm party. I respect that so much.",
			},
			next = "screen",
		},
		theo = {
			speaker = "Theo",
			mood = "normal",
			lines = {
				"Deal. Look, the screen's coming on.",
			},
			next = "screen",
		},
		screen = {
			speaker = "Narrator",
			lines = {
				"A tired man in a grey suit fills the screen. He is sitting at a desk covered in neat pencil drawings.",
				"\"Good evening, Kessler. I'm Augustin Pale. I know what it's like when nobody listens.\"",
				'"So tonight, nobody has to feel left out ever again. Because nobody will have to feel anything."',
			},
			next = "bell",
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"Then the Afterbell rings. Not just for you this time. For everyone.",
				"All around the lake, people go still. The color starts to drain out of their faces, one row at a time.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "shocked",
			lines = {
				"It's happening. The whole crowd at once, just like the chart said.",
				"We can't fight a whole town's worth of quiet by ourselves. We need them to feel something. Out loud.",
			},
			next = "hale",
		},
		hale = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"Then let them hear it. If you asked anyone to come tonight, now is when it counts.",
			},
			next = "shoutRosa",
		},

		-- One shout per friend who said yes (Story.shoutFlags). Skipped for anyone who didn't.
		shoutRosa = {
			speaker = "Rosa",
			mood = "smirk",
			ifFlag = "shoutRosa",
			lines = {
				"HEY, KESSLER! I finished a painting! It's messy and it's loud and it's MINE!",
				"She unrolls a banner as long as the pier. The front rows blink, and their color comes back.",
			},
			next = "shoutOkafor",
		},
		shoutOkafor = {
			speaker = "Okafor",
			mood = "normal",
			ifFlag = "shoutOkafor",
			lines = {
				"The library is open tomorrow, and the day after, and the day after that! Come tell me a story!",
				"A few kids who used to read on her carpet look up and grin.",
			},
			next = "shoutDale",
		},
		shoutDale = {
			speaker = "Dale",
			mood = "normal",
			ifFlag = "shoutDale",
			lines = {
				"TEAM! On your feet! Nobody sits out tonight! You're all on my team!",
				"He blows the whistle. The whole soccer team jumps up cheering, color and all.",
			},
			next = "shoutPip",
		},
		shoutPip = {
			speaker = "Pip",
			mood = "worried",
			ifFlag = "shoutPip",
			lines = {
				"Um. Hi. I'm Pip. I used to think nobody saw me. But you do. I see you too!",
				"Pip's hood comes down. The kids nearby wave back, bright as anything.",
			},
			next = "shoutHollis",
		},
		shoutHollis = {
			speaker = "Hollis",
			mood = "smirk",
			ifFlag = "shoutHollis",
			lines = {
				"The arcade is open all night! Free play for anyone who can still make noise!",
				"Somewhere up the hill, every cabinet in the arcade bleeps at once.",
			},
			next = "shoutLim",
		},
		shoutLim = {
			speaker = "Lim",
			mood = "normal",
			ifFlag = "shoutLim",
			lines = {
				"Noodles! Hot noodles for everybody! Grandma's recipe! Come and get a bowl!",
				"The smell of broth rolls across the lake. People turn toward it, and their color turns with them.",
			},
			next = "shoutJoe",
		},
		shoutJoe = {
			speaker = "Joe",
			mood = "normal",
			ifFlag = "shoutJoe",
			lines = {
				"I've waved at every one of you on your way to school. Wave back, Kessler!",
				"He holds his stop sign high. Half the crowd waves back before they even think about it.",
			},
			next = "shoutDex",
		},
		shoutDex = {
			speaker = "Dex",
			mood = "smirk",
			ifFlag = "shoutDex",
			lines = {
				"Bolt, maximum volume!",
				"The little robot plays the school song, way too loud and a bit off key. People start laughing.",
			},
			next = "crowdAll",
		},

		-- How much of the crowd stays in color (Story.crowdFlags): exactly one of these plays.
		crowdAll = {
			speaker = "Narrator",
			ifFlag = "crowdAll",
			lines = {
				"Voice after voice, the grey washes off the crowd like rain. The whole lake is loud now.",
				"Someone throws a can of Calm in the recycling. Then everyone does.",
			},
			next = "crowdSome",
		},
		crowdSome = {
			speaker = "Narrator",
			ifFlag = "crowdSome",
			ifNotFlag = "crowdAll",
			lines = {
				"Big patches of the crowd are back in color now, talking, laughing, holding on to each other.",
				"The grey still hangs over the back rows, but it's losing.",
			},
			next = "crowdFew",
		},
		crowdFew = {
			speaker = "Narrator",
			ifNotFlag = "crowdSome",
			lines = {
				"You and the crew shout as loud as you can. Around you, a few faces warm up again.",
				"It isn't the whole town. But it's not nothing. Every friend you bring counts.",
			},
			next = "lake",
		},

		lake = {
			speaker = "Narrator",
			lines = {
				"The big screen flickers and goes dark. Then the lake does something lakes don't do.",
				"It goes flat as glass. Under the surface, lit from below, there's a city. Grey roofs. Streets with no doors.",
			},
			next = "city",
		},
		city = {
			speaker = "Priya",
			mood = "shocked",
			lines = {
				"That's it. The silent city. Ms. Okafor saw it when she was a kid.",
				"He didn't bottle the town. So he went back down there. Back to his drawings.",
			},
			options = {
				{
					text = "Then we go down and get him.",
					next = "haleEnd",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Maybe he just needs someone to listen.",
					next = "haleEnd",
					effects = { stats = { Heart = 1 } },
				},
			},
		},
		haleEnd = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"I owe that boy a look at his drawing. Years late. Tell him I'm ready, if you get the chance.",
			},
			next = "junoEnd",
		},
		junoEnd = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Tomorrow night, then. Everybody rest up. And keep being loud.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"The town walks home together, still talking. Behind you, the lake glows a soft grey.",
				"Saturday night is over. The Silent City is waiting under the lake.",
			},
			effects = { setFlags = { "storySaturday" } },
		},
	},
}

return SaturdayNight
