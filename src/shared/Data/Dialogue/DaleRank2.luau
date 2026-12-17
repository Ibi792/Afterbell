--!strict
-- Coach Dale story beat at rank 2: the very quiet practice.

local DaleRank2 = {
	id = "DaleRank2",
	title = "The quiet practice",
	cast = { "Dale", "Narrator" },
	start = "quiet",
	nodes = {
		quiet = {
			speaker = "Narrator",
			lines = {
				"Coach Dale is running practice in a whisper. Three kids are jogging.",
				"Nobody can hear the instructions. One kid is jogging the wrong way.",
			},
			next = "ask",
		},
		ask = {
			speaker = "Dale",
			lines = { "(whispering) How's it going? Am I doing nice coaching? This feels weird." },
			options = {
				{
					text = "You don't have to whisper. Just be kind.",
					next = "kind",
					effects = { bond = { Dale = 6 } },
				},
				{
					text = "Three kids! That's one more than last time!",
					next = "three",
					effects = { stats = { Heart = 1 }, bond = { Dale = 4 } },
				},
				{
					text = "(whispering back) It's going great, Coach.",
					next = "whisper",
					silly = true,
					effects = { bond = { Dale = 4 } },
				},
			},
		},
		kind = {
			speaker = "Dale",
			lines = { "Loud but kind. Okay. I can do loud. Kind I gotta practice." },
			next = "wrongWay",
		},
		three = {
			speaker = "Dale",
			lines = { "You're right! That's a fifty percent increase! I did the math on my clipboard." },
			next = "wrongWay",
		},
		whisper = {
			speaker = "Dale",
			lines = { "(whispering) Thank you. (normal) Okay, this is silly. We sound like a library." },
			next = "wrongWay",
		},
		wrongWay = {
			speaker = "Dale",
			lines = { "HEY, CHAMP, WRONG WAY! ...Great hustle, though! Really great!" },
			options = {
				{
					text = "See? That was perfect.",
					effects = { stats = { Heart = 1 }, bond = { Dale = 5 } },
				},
				{
					text = "Loud and nice. You've got it.",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 4 } },
				},
			},
		},
	},
}

return DaleRank2
