--!strict
-- Ms. Okafor story beat at rank 2: the dusty box of old student zines.

local OkaforRank2 = {
	id = "OkaforRank2",
	title = "The zine box",
	cast = { "Okafor" },
	start = "box",
	nodes = {
		box = {
			speaker = "Okafor",
			lines = {
				"Found this box while packing up. Student zines. Little homemade magazines.",
				"Kids used to make one every month. Comics, poems, reviews of the cafeteria pizza.",
			},
			options = {
				{
					text = "These are amazing. Why did they stop?",
					next = "stop",
					effects = { bond = { Okafor = 6 } },
				},
				{
					text = "Whoa, the drawings are really good.",
					next = "drawings",
					effects = { stats = { Style = 1 }, bond = { Okafor = 4 } },
				},
				{
					text = "What did they rate the pizza?",
					next = "pizza",
					silly = true,
					effects = { bond = { Okafor = 4 } },
				},
			},
		},
		stop = {
			speaker = "Okafor",
			lines = { "The kid who ran it graduated. Nobody picked it up. These things fade if no one asks." },
			next = "worry",
		},
		drawings = {
			speaker = "Okafor",
			lines = {
				"Aren't they? Some of these kids are real artists now. It all started in a stapled zine.",
			},
			next = "worry",
		},
		pizza = {
			speaker = "Okafor",
			lines = { "Two stars. 'Crust is brave, cheese is shy.' Honestly, still accurate." },
			next = "worry",
		},
		worry = {
			speaker = "Okafor",
			lines = { "Sometimes I think the library is the same. Fading because nobody's asking." },
			options = {
				{
					text = "Then let's ask. Loudly.",
					effects = { stats = { Nerve = 1 }, bond = { Okafor = 5 } },
				},
				{
					text = "I'm asking. Show me more of these.",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 5 } },
				},
			},
		},
	},
}

return OkaforRank2
