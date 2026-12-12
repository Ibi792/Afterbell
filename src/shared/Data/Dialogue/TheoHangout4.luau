--!strict
-- Theo's fourth hangout. A joke flopped at rehearsal and he wants to quit the talent show.

local TheoHangout4 = {
	id = "TheoHangout4",
	title = "The flop",
	cast = { "Theo" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Theo",
			lines = {
				"So. Talent show rehearsal. I told my best joke.",
				"Silence. Total silence. A kid in the back sneezed and got a bigger laugh.",
			},
			options = {
				{
					text = "Ouch. That must have felt awful.",
					next = "awful",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Rehearsals are where jokes are supposed to flop.",
					next = "rehearsal",
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Maybe the sneeze kid should open for you.",
					next = "sneeze",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		awful = {
			speaker = "Theo",
			lines = { "Yeah. My whole body wanted to turn into a puddle." },
			next = "quit",
		},
		rehearsal = {
			speaker = "Theo",
			lines = { "Huh. I didn't think of it like that." },
			next = "quit",
		},
		sneeze = {
			speaker = "Theo",
			lines = { "Don't joke. He has real talent. Great timing." },
			next = "quit",
		},
		quit = {
			speaker = "Theo",
			lines = {
				"Part of me wants to drop out. Then nobody sees me try and miss.",
				"But Drip just keeps standing there, all confident. Like it's waiting for me.",
			},
			options = {
				{
					text = "Missing in front of people is how you get better.",
					next = "better",
					effects = { stats = { Nerve = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Whatever you pick, I'll be in the front row.",
					next = "front",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "I'll sneeze on cue. Instant laugh.",
					next = "cue",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Theo = 3 } },
				},
			},
		},
		better = {
			speaker = "Theo",
			lines = { "Ugh. You're right. I hate that you're right." },
			next = "bye",
		},
		front = {
			speaker = "Theo",
			lines = { "Front row. Okay. That makes it a lot less scary." },
			next = "bye",
		},
		cue = {
			speaker = "Theo",
			lines = { "That's cheating. That's... actually a great backup plan." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = {
				"I'm not quitting. I'm fixing the joke.",
				"And if it flops again, I'll flop with style.",
			},
			effects = { bond = { Theo = 4 } },
		},
	},
}

return TheoHangout4
