--!strict
-- Mrs. Lim, rank 1 story beat. She shows you her recipe notebook.

local LimRank1 = {
	id = "LimRank1",
	title = "The notebook",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = {
				"See this little notebook? Every recipe I ever made up. Twenty years of them.",
				"My grandmother had a noodle stand by the river. I used to help her stir.",
			},
			options = {
				{
					text = "Can I see the recipes?",
					next = "see",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "You should make these for real people. Not just school.",
					next = "real",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Is there a recipe for infinite noodles?",
					next = "infinite",
					silly = true,
					effects = { bond = { Lim = 4 } },
				},
			},
		},
		see = {
			speaker = "Lim",
			lines = {
				"Careful, the pages are all stuck together with broth. That's how you know it's a good one.",
			},
			next = "mid",
		},
		real = {
			speaker = "Lim",
			lines = { "Real people? Oh, I don't know. Who'd want a noodle stand run by a lunch lady?" },
			next = "mid",
		},
		infinite = {
			speaker = "Lim",
			lines = { "That's page forty. It's just a very big pot." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = {
				"My grandmother always said, 'If the soup is good, people will find you.' I wonder if that's still true.",
			},
			options = {
				{
					text = "It's true. I found you.",
					next = "found",
					effects = { stats = { Heart = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "Only one way to find out.",
					next = "findout",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 5 } },
				},
				{
					text = "I'd find you from a mile away. That soup smells amazing.",
					next = "smell",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 4 } },
				},
			},
		},
		found = {
			speaker = "Lim",
			lines = { "You did, didn't you. Huh. Okay. That's something to think about." },
		},
		findout = {
			speaker = "Lim",
			lines = { "Ha. You sound like her. She was bossy too. In a nice way." },
		},
		smell = {
			speaker = "Lim",
			lines = { "That's the ginger. Secret ingredient. Well, it was secret." },
		},
	},
}

return LimRank1
