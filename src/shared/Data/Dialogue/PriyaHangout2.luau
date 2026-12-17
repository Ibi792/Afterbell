--!strict
-- Priya's second hangout. She got a B+ and is acting like the world ended.
-- Her Echo wakes up after this one (recruit at Bond rank 3).

local PriyaHangout2 = {
	id = "PriyaHangout2",
	title = "B plus",
	cast = { "Priya" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Priya",
			lines = {
				"Don't look at me. I got a B plus on the history quiz.",
				"A B plus. Me. I've already made a study plan. It's eleven pages.",
			},
			options = {
				{
					text = "A B plus is a good grade, Priya.",
					next = "good",
					effects = { stats = { Heart = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "Eleven pages? When do you even sleep?",
					next = "sleep",
					effects = { stats = { Nerve = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "B stands for Brilliant. Everyone knows that.",
					next = "brilliant",
					silly = true,
					effects = { bond = { Priya = 3 } },
				},
			},
		},
		good = {
			speaker = "Priya",
			lines = { "For other people. If I'm not the best, then what's the point of me?" },
			next = "point",
		},
		sleep = {
			speaker = "Priya",
			lines = { "Sleep is on page nine. Briefly." },
			next = "point",
		},
		brilliant = {
			speaker = "Priya",
			lines = { "That's not what it stands for.", "...I'm writing it down anyway." },
			next = "point",
		},
		point = {
			speaker = "Priya",
			lines = {
				"Sometimes I feel like I'm holding everything up by myself.",
				"If I put one thing down, it all falls. And then everyone sees I'm not that great.",
			},
			options = {
				{
					text = "You don't have to hold it all alone. I'm right here.",
					next = "here",
					effects = { stats = { Heart = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "People like you for you, not for your grades.",
					next = "you",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "Put one thing down. Let's see what happens. Science.",
					next = "science",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Priya = 3 } },
				},
			},
		},
		here = {
			speaker = "Priya",
			lines = { "...Okay. That actually helps. A lot." },
			next = "bye",
		},
		you = {
			speaker = "Priya",
			lines = { "You think so? Nobody's ever said that. Or maybe I was too busy to hear it." },
			next = "bye",
		},
		science = {
			speaker = "Priya",
			lines = {
				"Okay. Putting the clipboard down. Right now.",
				"...Huh. Nothing fell. The sky's still there.",
			},
			next = "bye",
		},
		bye = {
			speaker = "Priya",
			lines = { "Thanks. I'm going to cut the study plan to ten pages. Baby steps." },
			effects = { bond = { Priya = 3 } },
		},
	},
}

return PriyaHangout2
