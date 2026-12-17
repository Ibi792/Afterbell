--!strict
-- Priya's fourth hangout. She asked someone else to run the bake sale, and it went fine.

local PriyaHangout4 = {
	id = "PriyaHangout4",
	title = "Somebody else's bake sale",
	cast = { "Priya" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Priya",
			lines = {
				"I let someone else run the bake sale. A first year. I didn't even check on her. Much.",
				"And it went great. Better than when I did it, honestly.",
			},
			options = {
				{
					text = "Does that bug you?",
					next = "bug",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "You gave her a chance. That's a leader move.",
					next = "leader",
					effects = { stats = { Nerve = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Did you save the taste tester a treat? (It's me.)",
					next = "taster",
					silly = true,
					effects = { bond = { Priya = 4 } },
				},
			},
		},
		bug = {
			speaker = "Priya",
			lines = { "A little. Then I ate a brownie and stopped caring." },
			next = "help",
		},
		leader = {
			speaker = "Priya",
			lines = { "Huh. I always thought leading meant doing everything yourself." },
			next = "help",
		},
		taster = {
			speaker = "Priya",
			lines = { "I saved you a lemon bar. It's in my bag. It's slightly squished." },
			next = "help",
		},
		help = {
			speaker = "Priya",
			lines = { "It's nice. Letting people help. I didn't know it would feel like this." },
			effects = { bond = { Priya = 2 } },
			options = {
				{
					text = "Like what?",
					next = "like",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Welcome to the team, then. For real.",
					next = "team",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Like a nap, but awake?",
					next = "nap",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Priya = 2 } },
				},
			},
		},
		like = {
			speaker = "Priya",
			lines = { "Like I'm part of something. Not just the person holding it up." },
		},
		team = {
			speaker = "Priya",
			lines = { "Team Underside. I'm making us jackets. Kidding. Unless?" },
		},
		nap = {
			speaker = "Priya",
			lines = { "Yes! Exactly that. You get it." },
		},
	},
}

return PriyaHangout4
