--!strict
-- Grandpa Joe casual hangout: waving at cars together.

local JoeWaves = {
	id = "JoeWaves",
	title = "Wave practice",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = { "Wave with me! That blue car waves back every day at 3:15. Here it comes!" },
			options = {
				{
					text = "Big wave!",
					next = "big",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "How do you know it's 3:15?",
					next = "time",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Wave with both arms. Like a windmill.",
					next = "windmill",
					silly = true,
					effects = { bond = { Joe = 3 } },
				},
			},
		},
		big = {
			speaker = "Joe",
			lines = { "There it is! Honk honk! Told you." },
			next = "mid",
		},
		time = {
			speaker = "Joe",
			lines = { "Forty years, kiddo. I don't need a watch. The blue car is my watch." },
			next = "mid",
		},
		windmill = {
			speaker = "Joe",
			lines = { "The driver laughed so hard she honked twice. New record." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = { "You know, waving's better with a buddy." },
			options = {
				{
					text = "Everything's better with a buddy.",
					next = "buddy",
					effects = { stats = { Heart = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Same time tomorrow?",
					next = "tomorrow",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "We should start a waving team. Jerseys and everything.",
					next = "team",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 3 } },
				},
			},
		},
		buddy = {
			speaker = "Joe",
			lines = { "Truer words, kiddo." },
		},
		tomorrow = {
			speaker = "Joe",
			lines = { "3:15 sharp. Don't be late. The blue car won't wait." },
		},
		team = {
			speaker = "Joe",
			lines = { "Orange jerseys. Obviously." },
		},
	},
}

return JoeWaves
