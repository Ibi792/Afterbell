--!strict
-- Plays when you try to meet Coach Dale before your Nerve is rank 1. No time used.

local DaleNotYet = {
	id = "DaleNotYet",
	title = "Not yet",
	cast = { "Dale", "Narrator" },
	start = "look",
	nodes = {
		look = {
			speaker = "Dale",
			lines = { "HUSTLE! Oh. You're not on the team. Carry on, carry on." },
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = {
				"You open your mouth to say hi, but the whistle is very loud. You lose your nerve.",
				"(Raise your Nerve to rank 1 and you might speak up.)",
			},
		},
	},
}

return DaleNotYet
