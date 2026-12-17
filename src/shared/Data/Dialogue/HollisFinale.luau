--!strict
-- Mr. Hollis's top rank (best friends): tournament night. Plays right after the hangout that reaches rank 5.

local HollisFinale = {
	id = "HollisFinale",
	title = "Retro tournament",
	cast = { "Hollis", "Narrator" },
	start = "packed",
	nodes = {
		packed = {
			speaker = "Narrator",
			lines = {
				"The arcade is packed. Every game is beeping, and kids are cheering at Comet Catcher.",
				"Then a little kid in a cap beats the high score. HOL is knocked off the top spot.",
			},
			next = "hollis",
		},
		hollis = {
			speaker = "Hollis",
			lines = {
				"Did you see that?! My score, gone! Best thing that's happened here in years!",
				"Look at this place. It's alive again. You helped make this happen.",
			},
			options = {
				{
					text = "You did it, Mr. Hollis. Your arcade is back!",
					next = "back",
					effects = { stats = { Heart = 1 }, bond = { Hollis = 5 } },
				},
				{
					text = "Aren't you sad about losing your score?",
					next = "score",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 5 } },
				},
				{
					text = "Quick, challenge the kid to a rematch!",
					next = "rematch",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Hollis = 5 } },
				},
			},
		},
		back = {
			speaker = "Hollis",
			lines = { "We did it. Don't you dare give me all the credit." },
			next = "token",
		},
		score = {
			speaker = "Hollis",
			lines = {
				"Sad? Kid, a high score's supposed to get beaten. That's how you know people are playing.",
			},
			next = "token",
		},
		rematch = {
			speaker = "Hollis",
			lines = { "Ha! Next week. I need to stretch my thumbs first." },
			next = "token",
		},
		token = {
			speaker = "Hollis",
			lines = {
				"Here. My very first gold token. I want you to have it.",
				"You're an arcade legend in my book. And a real friend. Your initials go on the wall of fame.",
			},
		},
	},
}

return HollisFinale
