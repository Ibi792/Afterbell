--!strict
-- Ms. Okafor story beat at rank 4: planning a library night.

local OkaforRank4 = {
	id = "OkaforRank4",
	title = "Library night",
	cast = { "Okafor" },
	start = "plan",
	nodes = {
		plan = {
			speaker = "Okafor",
			lines = {
				"I've made a decision. Library night. One evening, doors open, zines, snacks, games.",
				"My last big event. I'm terrified nobody will show up.",
			},
			options = {
				{
					text = "People will come. I'll make sure of it.",
					next = "sure",
					effects = { stats = { Nerve = 1 }, bond = { Okafor = 6 } },
				},
				{
					text = "Put the zine box out. Let kids add new pages.",
					next = "pages",
					effects = { bond = { Okafor = 7 } },
				},
				{
					text = "Snacks? Now you're speaking my language.",
					next = "snacks",
					silly = true,
					effects = { bond = { Okafor = 5 } },
				},
			},
		},
		sure = {
			speaker = "Okafor",
			lines = { "You say that like you've already got a plan. Do you? Don't tell me. I'll worry less." },
			next = "help",
		},
		pages = {
			speaker = "Okafor",
			lines = { "Old pages and new pages, side by side. Yes. That's the whole point, isn't it?" },
			next = "help",
		},
		snacks = {
			speaker = "Okafor",
			lines = { "Pretzels, juice boxes, and absolutely no crumbs near the encyclopedias." },
			next = "help",
		},
		help = {
			speaker = "Okafor",
			lines = { "Will you help me spread the word? Kids listen to kids more than to librarians." },
			options = {
				{
					text = "I'll make the posters.",
					next = "posters",
					effects = { stats = { Style = 1 }, bond = { Okafor = 5 } },
				},
				{
					text = "I'll tell everyone I know.",
					next = "tell",
					effects = { bond = { Okafor = 6 } },
				},
			},
		},
		posters = {
			speaker = "Okafor",
			lines = { "Posters! Big letters, please. Some of our teachers forget their glasses." },
		},
		tell = {
			speaker = "Okafor",
			lines = { "Word of mouth. The oldest search engine there is. Thank you, truly." },
		},
	},
}

return OkaforRank4
