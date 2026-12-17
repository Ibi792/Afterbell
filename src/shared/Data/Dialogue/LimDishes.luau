--!strict
-- Mrs. Lim casual hangout: washing dishes and talking.

local LimDishes = {
	id = "LimDishes",
	title = "Dish duty",
	cast = { "Lim" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Lim",
			lines = { "Would you dry? I'll wash. Many hands, light work, my grandmother used to say." },
			options = {
				{
					text = "Sure. Hand them over.",
					next = "sure",
					effects = { stats = { Heart = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Tell me more about your grandmother.",
					next = "grandma",
					effects = { stats = { Smarts = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "I'll dry. Like a professional. Watch this spin.",
					next = "spin",
					silly = true,
					effects = { bond = { Lim = 3 } },
				},
			},
		},
		sure = {
			speaker = "Lim",
			lines = { "Look at you. Faster than the new dishwasher. Don't tell it." },
			next = "mid",
		},
		grandma = {
			speaker = "Lim",
			lines = { "She could carry six bowls at once. And she never, ever burned the rice." },
			next = "mid",
		},
		spin = {
			speaker = "Lim",
			lines = { "That was a great spin. Please never do it with the glass ones." },
			next = "mid",
		},
		mid = {
			speaker = "Lim",
			lines = { "Funny. I used to hate dish duty. It's nicer with company." },
			options = {
				{
					text = "Everything's nicer with company.",
					next = "company",
					effects = { stats = { Heart = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "Next time I'll wash, you dry.",
					next = "swap",
					effects = { stats = { Nerve = 1 }, bond = { Lim = 4 } },
				},
				{
					text = "We should start a dish band. I'll play the spoons.",
					next = "band",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Lim = 3 } },
				},
			},
		},
		company = {
			speaker = "Lim",
			lines = { "Yes. It is." },
		},
		swap = {
			speaker = "Lim",
			lines = { "Deal. Your hands are younger anyway." },
		},
		band = {
			speaker = "Lim",
			lines = { "I'll play the pot lids. We'll be famous." },
		},
	},
}

return LimDishes
