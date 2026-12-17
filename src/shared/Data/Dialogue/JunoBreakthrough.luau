--!strict
-- Juno's breakthrough. Plays right after a talk with her once she's in your night party and your Bond
-- reaches rank 5. Mixtape evolves into Side B (Logic/Evolution sets the flag when it ends).

local JunoBreakthrough = {
	id = "JunoBreakthrough",
	title = "Side B",
	cast = { "Juno", "Narrator" },
	start = "click",
	nodes = {
		click = {
			speaker = "Narrator",
			lines = {
				"Juno's headphones click, like a tape flipping over.",
				"Mixtape spins behind her, faster and faster, trailing a long glowing thread.",
			},
			next = "what",
		},
		what = {
			speaker = "Juno",
			lines = {
				"Okay, that's new. It's never done the thread thing before.",
				"It's not rewinding anymore. It's... playing the other side.",
			},
			options = {
				{
					text = "Maybe because you stopped looking for the exit.",
					next = "exit",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Whatever it is, it looks strong.",
					next = "strong",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Is the other side all slow jams? Be honest.",
					next = "jams",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		exit = {
			speaker = "Juno",
			lines = { "Huh. Yeah. I used to know where every door was. Now I just know where you guys are." },
			next = "name",
		},
		strong = {
			speaker = "Juno",
			lines = { "It feels strong. Like it's not scared of the song ending anymore." },
			next = "name",
		},
		jams = {
			speaker = "Juno",
			lines = { "It just played a really dramatic slow jam. At me. Personally.", "...I'll allow it." },
			next = "name",
		},
		name = {
			speaker = "Juno",
			lines = {
				"Side A was all the stuff I ran from. This is the part I stayed for.",
				"Side B. That's what it is now.",
			},
			next = "done",
		},
		done = {
			speaker = "Narrator",
			lines = {
				"Mixtape evolved into Side B! Its healing playback is stronger and it learned Long Way Home.",
			},
		},
	},
}

return JunoBreakthrough
