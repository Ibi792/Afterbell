--!strict
-- Mr. Hollis story beat at rank 4: planning a retro tournament night and making a flyer.

local HollisRank4 = {
	id = "HollisRank4",
	title = "Tournament night",
	cast = { "Hollis" },
	start = "plan",
	nodes = {
		plan = {
			speaker = "Hollis",
			lines = {
				"I've got an idea. A retro tournament! One night, all the classics, everybody welcome.",
				"But I need a flyer, and my drawing looks like a potato with legs.",
			},
			options = {
				{
					text = "I'll help! Let's make it look amazing.",
					next = "help",
					effects = { bond = { Hollis = 7 } },
				},
				{
					text = "Put Comet Catcher right in the middle.",
					next = "comet",
					effects = { stats = { Style = 1 }, bond = { Hollis = 5 } },
				},
				{
					text = "A potato with legs could be the mascot.",
					next = "potato",
					silly = true,
					effects = { bond = { Hollis = 5 } },
				},
			},
		},
		help = {
			speaker = "Hollis",
			lines = { "That's what I was hoping you'd say! Grab a marker, partner." },
			next = "prize",
		},
		comet = {
			speaker = "Hollis",
			lines = { "The old girl front and center. She'd love that." },
			next = "prize",
		},
		potato = {
			speaker = "Hollis",
			lines = { "Spud the Arcade Potato. You know what, he's in. Little corner of the flyer." },
			next = "prize",
		},
		prize = {
			speaker = "Hollis",
			lines = { "What should the winner get? Something fun, nothing fancy." },
			options = {
				{
					text = "Their initials on the wall of fame.",
					next = "wall",
					effects = { bond = { Hollis = 6 } },
				},
				{
					text = "A gold token and bragging rights.",
					next = "gold",
					effects = { stats = { Nerve = 1 }, bond = { Hollis = 5 } },
				},
			},
		},
		wall = {
			speaker = "Hollis",
			lines = {
				"A wall of fame! Why didn't I think of that? Okay. Flyers go up tomorrow. I'm nervous.",
			},
		},
		gold = {
			speaker = "Hollis",
			lines = { "Gold token, bragging rights. Classic. Flyers go up tomorrow. Here goes nothing." },
		},
	},
}

return HollisRank4
