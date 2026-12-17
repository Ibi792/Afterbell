--!strict
-- Meeting Rosa (side Bond, rank 1). She's an art club senior who never finishes anything.

local RosaIntro = {
	id = "RosaIntro",
	title = "The girl with the pencils",
	cast = { "Rosa", "Narrator" },
	start = "notice",
	nodes = {
		notice = {
			speaker = "Narrator",
			lines = {
				"The girl with paint on her sneakers is sketching a pigeon. It looks amazing.",
				"Then she erases the whole thing.",
			},
			options = {
				{
					text = "Wait, why'd you erase it? It was great!",
					next = "why",
					effects = { bond = { Rosa = 4 } },
				},
				{
					text = "Are the pencils behind both ears a style thing?",
					next = "pencils",
					effects = { stats = { Style = 1 }, bond = { Rosa = 3 } },
				},
				{
					text = "That pigeon owed you money, huh.",
					next = "pigeon",
					silly = true,
					effects = { bond = { Rosa = 3 } },
				},
			},
		},
		why = {
			speaker = "Rosa",
			lines = { "Great? The beak was crooked. You were looking at the good part." },
			next = "name",
		},
		pencils = {
			speaker = "Rosa",
			lines = { "It's a backup thing. Okay, it's also a style thing." },
			next = "name",
		},
		pigeon = {
			speaker = "Rosa",
			lines = { "Ha! He did look shifty. I'm still not keeping him." },
			next = "name",
		},
		name = {
			speaker = "Rosa",
			lines = {
				"I'm Rosa. Art club. Well, I'm in it. I don't really make art.",
				"I start stuff. I just never finish it.",
			},
			options = {
				{
					text = "Starting is the hard part, right?",
					next = "bye",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 4 } },
				},
				{
					text = "Maybe you just need someone to bug you about it.",
					next = "bug",
					effects = { stats = { Nerve = 1 }, bond = { Rosa = 4 } },
				},
			},
		},
		bye = {
			speaker = "Rosa",
			lines = { "Huh. Nobody's said that before. Come hang out sometime? I'm usually around." },
		},
		bug = {
			speaker = "Rosa",
			lines = { "Ha. Are you volunteering? Fine. You can be my official reminder buddy." },
		},
	},
}

return RosaIntro
