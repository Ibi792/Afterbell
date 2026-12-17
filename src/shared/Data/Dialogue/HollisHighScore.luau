--!strict
-- Mr. Hollis casual hangout: trying to beat a high score. Plays between story beats and after the finale.

local HollisHighScore = {
	id = "HollisHighScore",
	title = "High score attempt",
	cast = { "Hollis" },
	start = "go",
	nodes = {
		go = {
			speaker = "Hollis",
			lines = { "Alright, one try at Comet Catcher. I'll coach. Ready? Go!" },
			options = {
				{
					text = "Play it slow and careful.",
					next = "careful",
					effects = { stats = { Smarts = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Mash every button as fast as you can.",
					next = "mash",
					effects = { stats = { Nerve = 1 }, bond = { Hollis = 4 } },
				},
				{
					text = "Do a victory dance before you even start.",
					next = "dance",
					silly = true,
					effects = { bond = { Hollis = 5 } },
				},
			},
		},
		careful = {
			speaker = "Hollis",
			lines = { "Nice and steady! Third place. That's a real score, kid." },
		},
		mash = {
			speaker = "Hollis",
			lines = { "Wild! You caught every comet and three by accident. Fifth place!" },
		},
		dance = {
			speaker = "Hollis",
			lines = { "Confidence! You lost in ten seconds, but that dance was a ten out of ten." },
		},
	},
}

return HollisHighScore
