--!strict
-- Dex's short chat outside free time. Never uses time.

local DexChat = {
	id = "DexChat",
	title = "Beep boop",
	cast = { "Dex", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenDexIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A first-year in goggles is whispering to a tiny robot. The robot beeps back. They seem to be arguing.",
				"He looks busy. Maybe after school.",
			},
		},
		friend = {
			speaker = "Dex",
			lines = { "Oh! Hi! Bolt says hi too. Can't talk, we're debugging. After school?" },
		},
	},
}

return DexChat
