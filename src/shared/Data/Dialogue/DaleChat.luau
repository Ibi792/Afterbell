--!strict
-- Coach Dale's short chat outside free time. Never uses time.

local DaleChat = {
	id = "DaleChat",
	title = "Whistle break",
	cast = { "Dale", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenDaleIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A coach with a whistle and a very full clipboard is drawing arrows. Lots of arrows.",
				"He looks busy. Maybe after school.",
			},
		},
		friend = {
			speaker = "Dale",
			lines = { "Hey, champ! Can't chat, I'm in the middle of a clipboard emergency. After school?" },
		},
	},
}

return DaleChat
