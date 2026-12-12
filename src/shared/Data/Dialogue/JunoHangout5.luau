--!strict
-- Juno's fifth hangout. She finally unpacked her last moving box. Repeats after this for now.

local JunoHangout5 = {
	id = "JunoHangout5",
	title = "The last box",
	cast = { "Juno" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Juno",
			lines = {
				"Big news. I unpacked my last moving box last night.",
				"Usually I keep one packed. Just in case. This time I didn't.",
			},
			options = {
				{
					text = "That's huge. How does it feel?",
					next = "feel",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "So you're staying. Officially.",
					next = "staying",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "What was in it? Please say a tiny horse.",
					next = "horse",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		feel = {
			speaker = "Juno",
			lines = { "Scary. Then kind of light. Like taking off a heavy backpack." },
			next = "thanks",
		},
		staying = {
			speaker = "Juno",
			lines = { "Officially-ish. Don't make it a whole thing." },
			next = "thanks",
		},
		horse = {
			speaker = "Juno",
			lines = { "Socks. And one old trophy for most improved skater.", "No horses. Sorry." },
			next = "thanks",
		},
		thanks = {
			speaker = "Juno",
			lines = {
				"I know I joke a lot. But you kept showing up, even when I tried to leave first.",
				"So... thanks. That's it. That's the speech.",
			},
			options = {
				{
					text = "You showed up too. In the Underside and out here.",
					next = "too",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Best speech I've ever heard.",
					next = "speech",
					effects = { stats = { Style = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Can Mixtape play it back? I want an encore.",
					next = "encore",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Juno = 3 } },
				},
			},
		},
		too = {
			speaker = "Juno",
			lines = { "Yeah. I guess I did." },
			next = "bye",
		},
		speech = {
			speaker = "Juno",
			lines = { "You need to hear more speeches. Seriously." },
			next = "bye",
		},
		encore = {
			speaker = "Juno",
			lines = { "Absolutely not. Mixtape, don't you dare.", "...It did. Of course it did." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "Okay. Same spot next time.", "I'm not going anywhere. Weird to say. Good weird." },
			effects = { bond = { Juno = 4 } },
		},
	},
}

return JunoHangout5
