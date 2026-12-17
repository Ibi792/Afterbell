--!strict
-- Ms. Okafor's short chat outside free time. Never uses time.

local OkaforChat = {
	id = "OkaforChat",
	title = "Returns stack",
	cast = { "Okafor", "Narrator" },
	start = "stranger",
	starts = { { ifFlag = "seenOkaforIntro", node = "friend" } },
	nodes = {
		stranger = {
			speaker = "Narrator",
			lines = {
				"The librarian is pushing a book cart piled twice as high as it should be.",
				"She looks busy. Maybe after school.",
			},
		},
		friend = {
			speaker = "Okafor",
			lines = { "Ah, my favorite regular. Class is about to start. Come find me after school." },
		},
	},
}

return OkaforChat
