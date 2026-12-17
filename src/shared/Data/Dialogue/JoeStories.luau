--!strict
-- Grandpa Joe casual hangout: old crosswalk stories.

local JoeStories = {
	id = "JoeStories",
	title = "Crosswalk stories",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Did I ever tell you about the time a duck family crossed here? Mom and nine ducklings.",
			},
			options = {
				{
					text = "No! What happened?",
					next = "what",
					effects = { stats = { Heart = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Did you stop the traffic for them?",
					next = "traffic",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Did they look both ways?",
					next = "ways",
					silly = true,
					effects = { bond = { Joe = 3 } },
				},
			},
		},
		what = {
			speaker = "Joe",
			lines = { "I held up the sign and every car stopped. Took them four whole minutes." },
			next = "mid",
		},
		traffic = {
			speaker = "Joe",
			lines = { "Every car. A bus too. Biggest crossing of my career." },
			next = "mid",
		},
		ways = {
			speaker = "Joe",
			lines = { "Left, right, left again. Best students I ever had." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"The duckling at the back kept stopping to look at me. I like to think it said thanks.",
			},
			options = {
				{
					text = "It definitely said thanks.",
					next = "thanks",
					effects = { stats = { Heart = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "You have the best stories, Joe.",
					next = "stories",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 4 } },
				},
				{
					text = "Quack. That's 'thanks' in duck.",
					next = "quack",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 3 } },
				},
			},
		},
		thanks = {
			speaker = "Joe",
			lines = { "You think? Me too." },
		},
		stories = {
			speaker = "Joe",
			lines = { "Forty years of them. Plenty more where that came from." },
		},
		quack = {
			speaker = "Joe",
			lines = { "Quack to you too, kiddo." },
		},
	},
}

return JoeStories
