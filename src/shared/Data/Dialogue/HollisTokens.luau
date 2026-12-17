--!strict
-- Mr. Hollis casual hangout: counting and stacking tokens. Plays between story beats and after the finale.

local HollisTokens = {
	id = "HollisTokens",
	title = "Token stacking",
	cast = { "Hollis" },
	start = "count",
	nodes = {
		count = {
			speaker = "Hollis",
			lines = {
				"Help me count today's tokens? Stacks of ten. Whoever builds the tallest tower wins.",
			},
			options = {
				{
					text = "Count every single one carefully.",
					next = "careful",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Build a tower shaped like the arcade sign.",
					next = "sign",
					effects = { stats = { Style = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Balance one on your nose.",
					next = "nose",
					silly = true,
					effects = { bond = { Hollis = 5 } },
				},
			},
		},
		careful = {
			speaker = "Hollis",
			lines = { "Two hundred and twelve, exactly. You've got a counting brain!" },
		},
		sign = {
			speaker = "Hollis",
			lines = { "A token arcade sign! That's art. I'm leaving it on the counter all week." },
		},
		nose = {
			speaker = "Hollis",
			lines = { "Three whole seconds! That's a nose record. I'll write it down." },
		},
	},
}

return HollisTokens
