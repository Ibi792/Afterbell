--!strict
-- Juno's first after school hangout. She's making a playlist "for nobody".
-- Played by HangoutService in After school once you've met her. Uses up the After school block.

local JunoHangout1 = {
	id = "JunoHangout1",
	title = "A playlist for nobody",
	cast = { "Juno" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Juno",
			lines = {
				"Oh. You found me again. Are you following me?",
				"Kidding. Mostly. I've got a free hour, if you want.",
			},
			options = {
				{
					text = "I'd like that.",
					next = "plan",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Only if you don't run off halfway.",
					next = "plan",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "I'm actually a pigeon. I go where the snacks are.",
					next = "pigeon",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		pigeon = {
			speaker = "Juno",
			lines = { "Then you're the biggest pigeon I've ever seen.", "Fine. Stay, pigeon." },
			next = "plan",
		},
		plan = {
			speaker = "Juno",
			lines = { "Okay. I'm making a playlist for nobody. Help me pick the last song." },
			options = {
				{
					text = "Why is it for nobody?",
					next = "nobody",
					effects = { stats = { Smarts = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Pick something that makes you happy.",
					next = "happy",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Ten minutes of a cat purring.",
					next = "cat",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Juno = 2 } },
				},
			},
		},
		nobody = {
			speaker = "Juno",
			lines = {
				"If nobody hears it, nobody can say it's bad.",
				"Same with people, I guess. It's easier to leave first.",
			},
			next = "bye",
		},
		happy = {
			speaker = "Juno",
			lines = { "Happy. Huh. I'd have to think about what that even sounds like." },
			next = "bye",
		},
		cat = {
			speaker = "Juno",
			lines = { "...That's actually kind of relaxing.", "Okay. You're on the playlist team now." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "This was okay. Like, actually okay.", "Same time sometime? Don't make it weird." },
			effects = { bond = { Juno = 2 } },
		},
	},
}

return JunoHangout1
