--!strict
-- Grandpa Joe, rank 1 story beat. He shows you photos of his grandkids.

local JoeRank1 = {
	id = "JoeRank1",
	title = "The photos",
	cast = { "Joe" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Joe",
			lines = {
				"Want to see my grandkids? I've got photos. A lot of photos. Like, a lot.",
				"That's Mia, she's nine. That's Leo, he's six. That's Leo again. Leo again.",
			},
			options = {
				{
					text = "They look so happy.",
					next = "happy",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Where did they move?",
					next = "where",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Is that Leo with a fish on his head?",
					next = "fish",
					silly = true,
					effects = { bond = { Joe = 4 } },
				},
			},
		},
		happy = {
			speaker = "Joe",
			lines = { "They are. Their new town has a big park. I'm glad. I just miss them." },
			next = "mid",
		},
		where = {
			speaker = "Joe",
			lines = { "All the way to the coast. Five hours by plane. Might as well be the moon." },
			next = "mid",
		},
		fish = {
			speaker = "Joe",
			lines = { "A toy fish! He wore it for a week. Called it his hat." },
			next = "mid",
		},
		mid = {
			speaker = "Joe",
			lines = {
				"They call sometimes. But I never know what to say on the phone. I just say 'how's school' and they say 'fine.'",
			},
			options = {
				{
					text = "Maybe ask them about something they love.",
					next = "love",
					effects = { stats = { Smarts = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "They probably just like hearing your voice.",
					next = "voice",
					effects = { stats = { Heart = 1 }, bond = { Joe = 5 } },
				},
				{
					text = "Ask Leo about the fish hat. Trust me.",
					next = "hat",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Joe = 4 } },
				},
			},
		},
		love = {
			speaker = "Joe",
			lines = { "Something they love. Mia loves drawing horses. Huh. I never asked about the horses." },
		},
		voice = {
			speaker = "Joe",
			lines = { "You think so? Maybe. I like hearing theirs." },
		},
		hat = {
			speaker = "Joe",
			lines = { "The fish hat! He'd talk for an hour. Good idea, kiddo." },
		},
	},
}

return JoeRank1
