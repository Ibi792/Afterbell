--!strict
-- Mrs. Lim's short chat outside free time. Never uses time.

local LimChat = {
	id = "LimChat",
	title = "Lunch rush",
	cast = { "Lim", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenLimIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A lunch lady in a flowery apron is humming and stacking trays. She waves at everyone, even people who don't wave back.",
				"She looks busy. Maybe after school.",
			},
		},
		friend = {
			speaker = "Lim",
			lines = { "Hello, sweetie! Can't stop, the trays won't stack themselves. Come by after school?" },
		},
	},
}

return LimChat
