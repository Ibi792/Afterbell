--!strict
-- Juno's recruit scene. Plays right after a talk with her once your Bond reaches the recruit rank.
-- Her Echo, Mixtape, wakes up and she joins your night party (PartyService adds her when it ends).

local JunoAwakens = {
	id = "JunoAwakens",
	title = "Mixtape",
	cast = { "Juno", "Narrator" },
	start = "hum",
	nodes = {
		hum = {
			speaker = "Narrator",
			lines = {
				"Juno's headphones start to hum, even though nothing is plugged in.",
				"A glowing shape flickers to life behind her, like a song you can see.",
			},
			next = "whoa",
		},
		whoa = {
			speaker = "Juno",
			mood = "shocked",
			lines = {
				"Whoa. Whoa! Do you see that too?",
				"It's... rewinding? It's playing my whole day backwards.",
			},
			options = {
				{
					text = "It's your Echo. It woke up because you let someone in.",
					next = "name",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Don't panic. It looks friendly.",
					next = "name",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Ask it if it takes song requests.",
					next = "requests",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		requests = {
			speaker = "Juno",
			lines = { "It just played a microwave beep. Backwards.", "...Okay, I like it." },
			next = "name",
		},
		name = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"It feels like a mixtape. All the stuff I never said, on repeat.",
				"Mixtape. That's its name. Obviously.",
			},
			next = "join",
		},
		join = {
			speaker = "Juno",
			lines = {
				"If you're going down to the Underside at night, I'm not letting you go alone.",
				"Not leaving first this time.",
			},
			next = "joined",
		},
		joined = {
			speaker = "Narrator",
			lines = { "Juno and Mixtape joined your night party!" },
		},
	},
}

return JunoAwakens
