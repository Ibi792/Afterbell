--!strict
-- Mr. Hollis's short chat outside free time. Never uses time.

local HollisChat = {
	id = "HollisChat",
	title = "Busy at the counter",
	cast = { "Hollis", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenHollisIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"A man in a bowling shirt is polishing the arcade counter and humming a game tune.",
				"He looks busy. Maybe come back after school.",
			},
		},
		friend = {
			speaker = "Hollis",
			lines = { "Hey, champ! Can't chat, I'm fixing a stuck joystick. Swing by after school?" },
		},
	},
}

return HollisChat
