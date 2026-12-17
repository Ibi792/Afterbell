--!strict
-- Plays at Coach Dale's rank 3 until your Nerve is rank 2. No time used.

local DaleWhistleShy = {
	id = "DaleWhistleShy",
	title = "Not ready",
	cast = { "Dale", "Narrator" },
	start = "hold",
	nodes = {
		hold = {
			speaker = "Dale",
			lines = {
				"I've got something I wanna ask you. A real question. Coach to... you.",
				"Ah, never mind. Go run a lap. A fun one.",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"(Coach Dale needs someone brave enough to give him an honest answer. Raise Nerve to rank 2.)",
			},
		},
	},
}

return DaleWhistleShy
