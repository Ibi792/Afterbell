--!strict
-- Plays at Pip's rank 3 until your Heart is rank 2. No time used.

local PipHoodieShy = {
	id = "PipHoodieShy",
	title = "Not ready",
	cast = { "Pip", "Narrator" },
	start = "hold",
	nodes = {
		hold = {
			speaker = "Pip",
			lines = {
				"I was gonna tell you something kind of big today.",
				"But my brain said nope. Sorry. Hoodie's up.",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = { "(Pip needs to feel really safe first. Raise Heart to rank 2.)" },
		},
	},
}

return PipHoodieShy
