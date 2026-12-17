--!strict
-- Priya's third hangout, after she's joined your night party. She quit the debate team.

local PriyaHangout3 = {
	id = "PriyaHangout3",
	title = "One less thing",
	cast = { "Priya" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Priya",
			lines = {
				"Guess what. I quit the debate team. Like, out loud. To the coach.",
				"My hands were shaking the whole time.",
			},
			options = {
				{
					text = "That took a lot of guts.",
					next = "guts",
					effects = { stats = { Nerve = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "How do you feel now?",
					next = "feel",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Did you win the argument about quitting, though?",
					next = "argument",
					silly = true,
					effects = { bond = { Priya = 4 } },
				},
			},
		},
		guts = {
			speaker = "Priya",
			lines = {
				"Overtime helped. In the Underside I saw it get stronger after resting. Like, actually.",
			},
			next = "garden",
		},
		feel = {
			speaker = "Priya",
			lines = { "Lighter. Weird, right? I did less and I feel better." },
			next = "garden",
		},
		argument = {
			speaker = "Priya",
			lines = { "I made three strong points. He agreed with all of them.", "So yes. I won quitting." },
			next = "garden",
		},
		garden = {
			speaker = "Priya",
			lines = { "So now I have Tuesdays free. I'm going to spend them in the garden club." },
			effects = { bond = { Priya = 2 } },
			options = {
				{
					text = "You'll be great at it. You love making things grow.",
					next = "grow",
					effects = { stats = { Heart = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Promise me you won't make a twelve-page garden plan.",
					next = "plan",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 4 } },
				},
				{
					text = "Plant a snack tree. For the team.",
					next = "tree",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Priya = 2 } },
				},
			},
		},
		grow = {
			speaker = "Priya",
			lines = { "Slowly. That's the best part. Nobody rushes a tomato." },
		},
		plan = {
			speaker = "Priya",
			lines = { "It's four pages. Okay, five. That's progress!" },
		},
		tree = {
			speaker = "Priya",
			lines = { "A snack tree. Okay. I'll look into it. Seriously, I'm writing it down." },
		},
	},
}

return PriyaHangout3
