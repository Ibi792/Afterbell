--!strict
-- Pip's short chat outside free time. Never uses time.

local PipChat = {
	id = "PipChat",
	title = "Busy desk",
	cast = { "Pip", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenPipIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A kid in a huge hoodie is labeling a box marked LOST AND FOUND.",
				"They don't look up. Maybe after school.",
			},
		},
		friend = {
			speaker = "Pip",
			lines = { "Oh! Hi! I'm mid-checklist. Come by after school? I'll be here. I'm always here." },
		},
	},
}

return PipChat
