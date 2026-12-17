--!strict
-- Theo's breakthrough. Plays right after a talk with him once he's in your night party and your Bond
-- reaches rank 5. Drip evolves into Flow (Logic/Evolution sets the flag when it ends).

local TheoBreakthrough = {
	id = "TheoBreakthrough",
	title = "Flow",
	cast = { "Theo", "Narrator" },
	start = "crack",
	nodes = {
		crack = {
			speaker = "Narrator",
			lines = {
				"The frost around Theo's sneakers cracks. Drip's big puffy jacket slides off.",
				"Underneath, the Echo is moving easy and loose, like it's dancing to its own beat.",
			},
			next = "whoa",
		},
		whoa = {
			speaker = "Theo",
			lines = {
				"Wait. Drip took the jacket off? He NEVER takes the jacket off.",
				"He's not even posing. He's just... vibing.",
			},
			options = {
				{
					text = "Maybe he doesn't need the act anymore. Neither do you.",
					next = "act",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "He looks faster without it.",
					next = "fast",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can I have the jacket? Asking for me.",
					next = "jacket",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		act = {
			speaker = "Theo",
			lines = {
				"Yeah. The jokes are still mine. I just don't have to hide behind them.",
			},
			next = "name",
		},
		fast = {
			speaker = "Theo",
			lines = { "Faster AND cooler? Okay, that's honestly unfair to the rest of us." },
			next = "name",
		},
		jacket = {
			speaker = "Theo",
			lines = { "The jacket is made of ice. You'd freeze.", "...It does look good though." },
			next = "name",
		},
		name = {
			speaker = "Theo",
			lines = {
				"No more trying to look like I've got it all figured out. Just going with it.",
				"Flow. That's his name now. That's my whole thing now too.",
			},
			next = "done",
		},
		done = {
			speaker = "Narrator",
			lines = { "Drip evolved into Flow! Style stacks build more easily and he learned Real Talk." },
		},
	},
}

return TheoBreakthrough
