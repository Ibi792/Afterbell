--!strict
-- Plays at Rosa's rank 3 until your Style is rank 2. No time used.

local RosaSketchbookShy = {
	id = "RosaSketchbookShy",
	title = "Not ready",
	cast = { "Rosa", "Narrator" },
	start = "hold",
	nodes = {
		hold = {
			speaker = "Rosa",
			lines = {
				"I was gonna show you my sketchbook today. The real one.",
				"But... not yet. Sorry. It's a lot.",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = { "(Rosa needs to see you've got a bit more Style. Raise Style to rank 2.)" },
		},
	},
}

return RosaSketchbookShy
