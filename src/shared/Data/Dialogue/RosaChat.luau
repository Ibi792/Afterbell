--!strict
-- Rosa's short chat outside free time. Never uses time.

local RosaChat = {
	id = "RosaChat",
	title = "Busy sketching",
	cast = { "Rosa", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenRosaIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A girl with paint on her sneakers is sketching something, fast.",
				"She's too focused to notice you. Maybe after school.",
			},
		},
		friend = {
			speaker = "Rosa",
			lines = { "Oh, hey! Can't talk, the bell's about to ring. Find me after school?" },
		},
	},
}

return RosaChat
