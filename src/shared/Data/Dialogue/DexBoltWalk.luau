--!strict
-- Dex casual hangout: taking Bolt for a walk.

local DexBoltWalk = {
	id = "DexBoltWalk",
	title = "Walking Bolt",
	cast = { "Dex" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Dex",
			lines = { "Bolt wants to go for a walk. Down the hallway and back. It's his big adventure." },
			options = {
				{
					text = "Let's go, Bolt!",
					next = "go",
					effects = { stats = { Nerve = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Does he have a favorite spot?",
					next = "spot",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Should we get him a tiny leash?",
					next = "leash",
					silly = true,
					effects = { bond = { Dex = 3 } },
				},
			},
		},
		go = {
			speaker = "Dex",
			lines = { "He's rolling! He's rolling! He bumped a locker. He's fine. He's rolling!" },
			next = "mid",
		},
		spot = {
			speaker = "Dex",
			lines = { "The snack machine. He likes the lights. He thinks it's another robot." },
			next = "mid",
		},
		leash = {
			speaker = "Dex",
			lines = { "He'd love that. He'd feel so official." },
			next = "mid",
		},
		mid = {
			speaker = "Dex",
			lines = { "Some kids stopped to wave at Bolt. Nobody laughed. They said he was cute." },
			options = {
				{
					text = "He IS cute.",
					next = "cute",
					effects = { stats = { Heart = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "See? People like your stuff.",
					next = "like",
					effects = { stats = { Smarts = 1 }, bond = { Dex = 4 } },
				},
				{
					text = "Bolt's famous now. He needs sunglasses.",
					next = "famous",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Dex = 3 } },
				},
			},
		},
		cute = {
			speaker = "Dex",
			lines = { "Don't tell him. His head will get big. Literally, I might add a bigger head." },
		},
		like = {
			speaker = "Dex",
			lines = { "Yeah. They kind of do, huh?" },
		},
		famous = {
			speaker = "Dex",
			lines = { "Tiny sunglasses. I'm adding it to the list." },
		},
	},
}

return DexBoltWalk
