--!strict
-- Juno's fourth hangout. Someone invited her to join the art club, and her old habit says skip it.

local JunoHangout4 = {
	id = "JunoHangout4",
	title = "The sign-up sheet",
	cast = { "Juno" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Juno",
			lines = {
				"Okay, weird question. Someone in art class asked me to join their club.",
				"My brain immediately went: what's the point, you'll just leave anyway.",
			},
			options = {
				{
					text = "That sounds like the old Juno talking.",
					next = "old",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Do you want to join?",
					next = "want",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Is it a club for clubs? Like, sandwiches?",
					next = "sandwich",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		old = {
			speaker = "Juno",
			lines = { "Rude. Accurate, but rude." },
			next = "think",
		},
		want = {
			speaker = "Juno",
			lines = { "...Yeah. I kind of really do." },
			next = "think",
		},
		sandwich = {
			speaker = "Juno",
			lines = { "It's an ART club. They paint murals.", "Although a sandwich club does sound amazing." },
			next = "think",
		},
		think = {
			speaker = "Juno",
			lines = {
				"Mixtape keeps playing the sign-up sheet back at me. Over and over.",
				"I think it wants me to write my name down. What do you think?",
			},
			options = {
				{
					text = "Write it down. Worst case, you made some friends.",
					next = "friends",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "I'll come with you to the first meeting.",
					next = "come",
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Sign Mixtape up too. It has great taste.",
					next = "mixtape",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Juno = 3 } },
				},
			},
		},
		friends = {
			speaker = "Juno",
			lines = { "Worst case is friends. When you say it like that, it's not very scary." },
			next = "bye",
		},
		come = {
			speaker = "Juno",
			lines = { "You'd do that? Okay. Okay, yeah. That helps a lot." },
			next = "bye",
		},
		mixtape = {
			speaker = "Juno",
			lines = { "It just did a little spin. I think that's a yes." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "Fine. I'm signing it. In pen, even.", "Nobody tell past me. She'd freak out." },
			effects = { bond = { Juno = 4 } },
		},
	},
}

return JunoHangout4
