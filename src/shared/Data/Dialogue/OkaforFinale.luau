--!strict
-- Ms. Okafor's top rank (true friend of the library): library night. Plays right after the hangout
-- that reaches rank 5.

local OkaforFinale = {
	id = "OkaforFinale",
	title = "Library night",
	cast = { "Okafor", "Narrator" },
	start = "night",
	nodes = {
		night = {
			speaker = "Narrator",
			lines = {
				"Library night is packed. Kids are reading old zines, stapling new ones, arguing about pizza.",
				"Ms. Okafor is standing by the desk, very still, just watching.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			lines = {
				"Thirty-one years, and I've never heard it this loud in here. I don't even mind.",
				"They signed up to keep the zine going. Every month. Without me.",
			},
			options = {
				{
					text = "It's because you never stopped caring.",
					next = "caring",
					effects = { stats = { Heart = 1 }, bond = { Okafor = 5 } },
				},
				{
					text = "Told you they'd come.",
					next = "told",
					effects = { stats = { Nerve = 1 }, bond = { Okafor = 5 } },
				},
				{
					text = "Someone just rated your desk four stars.",
					next = "desk",
					silly = true,
					effects = { stats = { Smarts = 1 }, bond = { Okafor = 5 } },
				},
			},
		},
		caring = {
			speaker = "Okafor",
			lines = { "And because someone reminded me why I started. That was you, you know." },
			next = "friends",
		},
		told = {
			speaker = "Okafor",
			lines = { "You did. Remind me never to bet against you." },
			next = "friends",
		},
		desk = {
			speaker = "Okafor",
			lines = { "Four? It's held up thirty-one years of returns. I'm appealing that rating." },
			next = "friends",
		},
		friends = {
			speaker = "Okafor",
			lines = {
				"I've decided I'll come back and volunteer on Fridays. Someone has to guard the stapler.",
				"You're a true friend of the library. And of this old librarian, too.",
			},
		},
	},
}

return OkaforFinale
