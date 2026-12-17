--!strict
-- Grandpa Joe, rank 4 story beat. You set up the video call for Mia's birthday.

local JoeRank4 = {
	id = "JoeRank4",
	title = "Video call",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = { "Okay, it's ringing. It's ringing! What do I do with my face? Where do I look?" },
			options = {
				{
					text = "Look at the little camera. Just smile.",
					next = "smile",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Just be yourself. That's who she wants to see.",
					next = "yourself",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Hold up the stop sign. Big entrance.",
					next = "entrance",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 4 } },
				},
			},
		},
		smile = {
			speaker = "Joe",
			lines = { "The camera. Got it. Hi, Mia! It's Grandpa! ...She sees me! She's waving!" },
			next = "mid",
		},
		yourself = {
			speaker = "Joe",
			lines = { "Myself. Okay. HAPPY BIRTHDAY, MIA! Too loud? She's laughing. Good loud." },
			next = "mid",
		},
		entrance = {
			speaker = "Joe",
			lines = { "STOP! It's birthday time! ...She screamed. Happy scream. I think." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"She showed me all her horse drawings. Leo showed me his new fish hat. We talked for an hour.",
			},
			options = {
				{
					text = "That's amazing, Joe.",
					next = "amazing",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Now you can call them every week.",
					next = "weekly",
					effects = { stats = { Nerve = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "A second fish hat? He's building a collection.",
					next = "collection",
					silly = true,
					effects = { bond = { Joe = 4 } },
				},
			},
		},
		amazing = {
			speaker = "Joe",
			lines = { "It was. I didn't know you could hug somebody through a phone. You kind of can." },
		},
		weekly = {
			speaker = "Joe",
			lines = { "Every Sunday. I'm putting it on the calendar. In pen." },
		},
		collection = {
			speaker = "Joe",
			lines = { "Two fish hats. He says three is the goal." },
		},
	},
}

return JoeRank4
