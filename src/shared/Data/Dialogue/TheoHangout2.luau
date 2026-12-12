--!strict
-- Theo's second after school hangout. He signed up for the talent show and wants to run his set.
-- Repeats after this until more hangout scenes are written.

local TheoHangout2 = {
	id = "TheoHangout2",
	title = "The duck bit",
	cast = { "Theo" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Theo",
			lines = { "Guess who signed up for the talent show?", "Me. I did. I already regret it." },
			options = {
				{
					text = "I'm really proud of you.",
					next = "proud",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Want to run your set with me?",
					next = "run",
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Can I be the guy who holds the microphone stand?",
					next = "stand",
					silly = true,
					effects = { bond = { Theo = 3 } },
				},
			},
		},
		proud = {
			speaker = "Theo",
			lines = { "Stop, you'll make me do a happy face. Too late." },
			next = "set",
		},
		run = {
			speaker = "Theo",
			lines = { "Yes. Okay. Here goes." },
			next = "set",
		},
		stand = {
			speaker = "Theo",
			lines = { "The stand stands by itself, but... sure. You're hired." },
			next = "set",
		},
		set = {
			speaker = "Theo",
			lines = { "So my opener: my sneakers squeak so loud, my teacher thought a duck got into class." },
			options = {
				{
					text = "Ha! The duck part got me.",
					next = "laugh",
					effects = { stats = { Heart = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Slow down a little. Let the duck land.",
					next = "slow",
					effects = { stats = { Smarts = 1 }, bond = { Theo = 3 } },
				},
				{
					text = "Quack.",
					next = "quack",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Theo = 3 } },
				},
			},
		},
		laugh = {
			speaker = "Theo",
			lines = { "You laughed! A real laugh! Somebody write that down." },
			next = "bye",
		},
		slow = {
			speaker = "Theo",
			lines = { "Let the duck land. That's actually great advice." },
			next = "bye",
		},
		quack = {
			speaker = "Theo",
			lines = { "...Okay, that's going in the show." },
			next = "bye",
		},
		bye = {
			speaker = "Theo",
			lines = {
				"Maybe I don't have to be funny all the time.",
				"Just me, trying. That's kind of scary. And kind of cool.",
			},
			effects = { bond = { Theo = 2 } },
		},
	},
}

return TheoHangout2
