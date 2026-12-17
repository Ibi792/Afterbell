--!strict
-- Ms. Okafor casual hangout: sorting the returns cart.

local OkaforBookSort = {
	id = "OkaforBookSort",
	title = "Returns cart",
	cast = { "Okafor" },
	start = "sort",
	nodes = {
		sort = {
			speaker = "Okafor",
			lines = {
				"Returns day! Help me sort. First up: 'Owls and You: A Friendship Guide.' Where's it go?",
			},
			options = {
				{
					text = "Science. Owls are birds, so animals section.",
					next = "science",
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 4 } },
				},
				{
					text = "Self-help. For the owls.",
					next = "selfhelp",
					silly = true,
					effects = { bond = { Okafor = 5 } },
				},
				{
					text = "Wherever someone will find it and smile.",
					next = "smile",
					effects = { stats = { Heart = 1 }, bond = { Okafor = 4 } },
				},
			},
		},
		science = {
			speaker = "Okafor",
			lines = { "Correct, and very sensible. I'll make a librarian of you yet." },
		},
		selfhelp = {
			speaker = "Okafor",
			lines = { "Ha! The owls do seem a little stressed. Fine, I'll allow it this once." },
		},
		smile = {
			speaker = "Okafor",
			lines = { "That's the real Dewey decimal system, honestly. The smile section." },
		},
	},
}

return OkaforBookSort
