--!strict
-- Pip story beat at rank 1: 47 things returned, and nobody knows Pip's name.

local PipRank1 = {
	id = "PipRank1",
	title = "Forty-seven",
	cast = { "Pip" },
	start = "count",
	nodes = {
		count = {
			speaker = "Pip",
			lines = {
				"Guess how many lost things I've returned this year. Forty-seven!",
				"And guess how many people know my name. Zero. Someone called me 'desk kid' today.",
			},
			options = {
				{
					text = "Forty-seven is amazing. They should know your name.",
					next = "amazing",
					effects = { bond = { Pip = 6 } },
				},
				{
					text = "Maybe put your name on the desk?",
					next = "sign",
					effects = { stats = { Smarts = 1 }, bond = { Pip = 4 } },
				},
				{
					text = "Desk Kid is a solid superhero name, though.",
					next = "hero",
					silly = true,
					effects = { bond = { Pip = 4 } },
				},
			},
		},
		amazing = {
			speaker = "Pip",
			lines = { "You think so? I mean, I do keep a list. It's a very good list." },
			next = "later",
		},
		sign = {
			speaker = "Pip",
			lines = {
				"I tried that. Someone took the sign. I'm not even kidding. It's in my own lost and found now.",
			},
			next = "later",
		},
		hero = {
			speaker = "Pip",
			lines = { "Desk Kid. Returns your stuff. Never seen. Okay, that's kind of cool." },
			next = "later",
		},
		later = {
			speaker = "Pip",
			lines = { "It's fine. Mostly. I just wish one person would say 'thanks, Pip.' Just once." },
			options = {
				{
					text = "Thanks, Pip.",
					effects = { bond = { Pip = 6 } },
				},
				{
					text = "Let's figure out how to make that happen.",
					effects = { stats = { Nerve = 1 }, bond = { Pip = 5 } },
				},
			},
		},
	},
}

return PipRank1
