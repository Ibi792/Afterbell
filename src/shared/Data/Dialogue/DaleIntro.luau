--!strict
-- Meeting Coach Dale (side Bond, rank 1). Loud, big-hearted, and wondering where everyone went.

local DaleIntro = {
	id = "DaleIntro",
	title = "The coach on the bleachers",
	cast = { "Dale", "Narrator" },
	start = "notice",
	nodes = {
		notice = {
			speaker = "Narrator",
			lines = {
				"A coach sits alone on the bleachers, blowing his whistle at an empty court.",
				"Then he sighs and writes something on his clipboard.",
			},
			options = {
				{
					text = "Practice already over?",
					next = "over",
					effects = { bond = { Dale = 4 } },
				},
				{
					text = "Nice clipboard. Very organized.",
					next = "clipboard",
					effects = { stats = { Smarts = 1 }, bond = { Dale = 3 } },
				},
				{
					text = "Is the court in trouble?",
					next = "court",
					silly = true,
					effects = { bond = { Dale = 3 } },
				},
			},
		},
		over = {
			speaker = "Dale",
			lines = { "Over? Kid, it never started. Two people came. Two!" },
			next = "name",
		},
		clipboard = {
			speaker = "Dale",
			lines = { "Thank you! Finally, someone who respects the clipboard." },
			next = "name",
		},
		court = {
			speaker = "Dale",
			lines = { "Ha! The court's fine. The court always shows up. Unlike some people." },
			next = "name",
		},
		name = {
			speaker = "Dale",
			lines = {
				"Coach Dale. Gym, track, and anything with a whistle.",
				"I push my teams hard. Then they stop coming. I don't get it.",
			},
			options = {
				{
					text = "Want some help figuring it out?",
					next = "help",
					effects = { stats = { Heart = 1 }, bond = { Dale = 4 } },
				},
				{
					text = "I could come by and give you my honest take.",
					next = "honest",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 4 } },
				},
			},
		},
		help = {
			speaker = "Dale",
			lines = { "A volunteer! Now that's team spirit. Come by the bleachers anytime." },
		},
		honest = {
			speaker = "Dale",
			lines = { "Honest take, huh? I like you already. You've got guts. Bleachers, anytime." },
		},
	},
}

return DaleIntro
