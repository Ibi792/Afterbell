--!strict
-- Coach Dale casual hangout: silly drills. Plays between story beats and after the finale.

local DaleDrills = {
	id = "DaleDrills",
	title = "Silly drills",
	cast = { "Dale" },
	start = "drill",
	nodes = {
		drill = {
			speaker = "Dale",
			lines = { "New drill I'm testing! Pick one. I've been told I need more fun ones." },
			options = {
				{
					text = "Backwards jogging.",
					next = "backwards",
					silly = true,
					effects = { bond = { Dale = 5 } },
				},
				{
					text = "Sprints. Let's go!",
					next = "sprints",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 4 } },
				},
				{
					text = "Stretching. Safety first.",
					next = "stretch",
					effects = { stats = { Smarts = 1 }, bond = { Dale = 4 } },
				},
			},
		},
		backwards = {
			speaker = "Dale",
			lines = { "Backwards jogging! You're doing great! You're about to hit a cone! Great hustle!" },
		},
		sprints = {
			speaker = "Dale",
			lines = { "Look at you go! That's what I call a fast break! ...Get it? Basketball? No?" },
		},
		stretch = {
			speaker = "Dale",
			lines = { "Smart. Very smart. A stretched athlete is a happy athlete. Write that down." },
		},
	},
}

return DaleDrills
