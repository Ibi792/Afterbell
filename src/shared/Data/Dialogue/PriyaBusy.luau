--!strict
-- Priya is too busy to hang out until you've beaten the world 1 boss (Isaac: like a Persona link that
-- opens with the story). This is all that plays until then. No choices, no Bond, no time used.

local PriyaBusy = {
	id = "PriyaBusy",
	title = "Swamped",
	cast = { "Priya", "Narrator" },
	start = "busy",
	nodes = {
		busy = {
			speaker = "Priya",
			lines = {
				"Oh! Hi! Sorry, I can't talk. I'm running the fundraiser, the bake sale AND the poster contest.",
				"Things should calm down soon. Probably. Ask me again later?",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"Priya hurries off with three clipboards. Maybe she'll have time once things settle down.",
			},
		},
	},
}

return PriyaBusy
