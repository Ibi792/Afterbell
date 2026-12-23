--!strict
-- Story beat (Logic/Story, StoryService): the end of Act 1. Back in town after The Critic's first clear.
-- On the way out, a Collector dropped a badge before it faded. Juno looks at it with you, and the crew
-- finally has a name for what's been draining Kessler. Sets "storyBadge" at the end.

local TheBadge = {
	id = "TheBadge",
	title = "End of Act 1: The badge",
	cast = { "Juno", "Narrator" },
	start = "drop",
	nodes = {
		drop = {
			speaker = "Narrator",
			lines = {
				"When The Critic fell, one of the grey suits watching from the wings dropped something and faded out.",
				"It's still in your pocket. A plain grey badge, warm like it was just worn. A ring logo. STILLWATER.",
			},
			next = "look",
		},
		look = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"That's the billboard company. Feel less, live more. The ones sponsoring our school now.",
				"Why would someone like that be down there? With jars?",
			},
			options = {
				{
					text = "They're bottling what people bury. On purpose.",
					next = "purpose",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Maybe it's a mistake. Somebody lost a badge.",
					next = "mistake",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Maybe they just really like jars.",
					next = "jars",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		jars = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Nobody likes jars that much.",
				"...Okay, my grandma does. But she makes pickles. This is different.",
			},
			next = "purpose",
		},
		mistake = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"I want that to be true. I really do.",
				"But there were a lot of grey suits for one mistake.",
			},
			next = "purpose",
		},
		purpose = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"Think about it. The town goes quiet. People stop caring. And somebody sells them 'calm'.",
				"It's not a monster. It's a business.",
			},
			next = "us",
		},
		us = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"We pulled three people out of the Underside. Me, Priya, Theo. That's real.",
				"But if Stillwater is down there taking feelings away, a whole town could go grey.",
			},
			options = {
				{
					text = "Then we keep going. All of us.",
					next = "end",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "We should look out for the people around us first.",
					next = "end",
					effects = { stats = { Heart = 1 } },
				},
			},
		},
		["end"] = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Yeah. Okay. I'm not leaving early on this one.",
				"Keep the badge. And keep your eyes open around school. Something tells me they're closer than we think.",
			},
			next = "card",
		},
		card = {
			speaker = "Narrator",
			lines = {
				"END OF ACT 1: AFTER THE BELL.",
				"Next: ACT 2, THE QUIET TOWN. The Underside keeps building, and the Afterbell keeps ringing.",
			},
			effects = { setFlags = { "storyBadge" } },
		},
	},
}

return TheBadge
