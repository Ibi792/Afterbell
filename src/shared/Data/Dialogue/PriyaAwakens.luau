--!strict
-- Priya's recruit scene. Plays right after a talk with her once your Bond reaches the recruit rank.
-- Her Echo, Overtime, wakes up and she joins your night party (PartyService adds her when it ends).

local PriyaAwakens = {
	id = "PriyaAwakens",
	title = "Overtime",
	cast = { "Priya", "Narrator" },
	start = "glow",
	nodes = {
		glow = {
			speaker = "Narrator",
			lines = {
				"Priya's clipboard starts to glow, brighter and brighter, like a gold star.",
				"A tall shining figure rises behind her, holding a huge glowing sphere over its head.",
			},
			next = "whoa",
		},
		whoa = {
			speaker = "Priya",
			lines = {
				"Is that... holding up the sky? That's what it feels like every day.",
				"Why does it look so tired? Oh. Oh no. It's me.",
			},
			options = {
				{
					text = "It's your Echo. And it's okay to be tired.",
					next = "name",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "It looks strong. Like you.",
					next = "name",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Quick, give it a clipboard. It'll feel right at home.",
					next = "clipboard",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		clipboard = {
			speaker = "Priya",
			lines = { "It's already holding a clipboard. Under the sky. How?", "...Respect." },
			next = "name",
		},
		name = {
			speaker = "Priya",
			lines = {
				"It's always working late. Always one more thing.",
				"Overtime. That's its name. Maybe we can both learn to take a break.",
			},
			next = "join",
		},
		join = {
			speaker = "Priya",
			lines = {
				"If you're going into the Underside at night, add me to the team.",
				"I'm good at plans. And I'm going to practice being good at resting.",
			},
			next = "joined",
		},
		joined = {
			speaker = "Narrator",
			lines = { "Priya and Overtime joined your night party!" },
		},
	},
}

return PriyaAwakens
