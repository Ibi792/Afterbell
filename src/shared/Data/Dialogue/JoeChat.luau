--!strict
-- Grandpa Joe's short chat outside free time. Never uses time.

local JoeChat = {
	id = "JoeChat",
	title = "Crossing time",
	cast = { "Joe", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenJoeIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"An old man in a bright orange vest holds up a giant stop sign and waves at every single car. Most of them wave back.",
				"He looks busy. Maybe after school.",
			},
		},
		friend = {
			speaker = "Joe",
			lines = {
				"Well, if it isn't my favorite pedestrian! Busy crossing, kiddo. Come by after school!",
			},
		},
	},
}

return JoeChat
