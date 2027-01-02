--!strict
-- Story beat (Logic/Story, StoryService): the finale, after The Quiet Architect (world 8) falls. It opens
-- right where the fight ended: in the middle of the Silent City a desk lamp clicks on, and Augustin Pale is
-- just a tired man at a desk. Ms. Hale's message from Saturday ("I owe that boy a look at his drawing") is
-- how the crew gets through to him. He isn't punished in a big way: he has to start over, and Stillwater
-- closes. Then the next morning: the town is loud again, the Afterbell still rings, and the crew decides to
-- look after the Underside instead of closing it (docs/STORY.md). Ms. Okafor came along as the crew's
-- helper (Isaac's call (a) on the Act 3 pitch is still open; she's story-only for now).
-- Sets "storyFinale" at the end.

local TheQuietDesk = {
	id = "TheQuietDesk",
	title = "Act 3: The Quiet Desk",
	cast = { "Narrator", "Pale", "Okafor", "Juno", "Priya", "Theo", "Hale" },
	start = "lamp",
	nodes = {
		lamp = {
			speaker = "Narrator",
			lines = {
				"The Architect's pencil snaps in two. Paper rooftops fold down like a closing pop-up book.",
				"In the middle of the empty square, a desk lamp clicks on. A man sits at a drafting desk, drawing a street with no doors.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"That's him. I've seen him on every Stillwater poster in town. He looks so much smaller down here.",
			},
			next = "pale",
		},
		pale = {
			speaker = "Pale",
			mood = "normal",
			lines = {
				"You shouldn't be here. It was almost finished. No noise, no waiting, nobody sitting alone hoping someone would look up.",
				"If nobody feels anything, nobody gets left out. It made sense when I was eleven. It still makes sense.",
			},
			options = {
				{
					text = "Feeling left out is awful. But feeling nothing is worse.",
					next = "worse",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "You didn't fix being left out. You just left everyone out.",
					next = "everyone",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Nice desk. Does it come in any color besides grey?",
					next = "desk",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		desk = {
			speaker = "Theo",
			mood = "smirk",
			lines = {
				"Seriously. This whole city is every shade of filing cabinet.",
			},
			next = "everyone",
		},
		worse = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"We felt all of it this year. The scary parts too. And we still showed up for each other.",
			},
			next = "pale2",
		},
		everyone = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"You made a whole town quiet so nobody would notice one quiet kid. That's the same problem, just bigger.",
			},
			next = "pale2",
		},
		pale2 = {
			speaker = "Pale",
			mood = "worried",
			lines = {
				"Nobody noticed that kid. I drew cities every day in that art room and nobody ever asked to see one.",
			},
			options = {
				{
					text = "Someone did notice. Ms. Hale sent a message.",
					next = "message",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Ms. Hale remembers you. She said to tell you she's ready.",
					next = "message",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Can I see one? I'm asking. Right now. Officially.",
					next = "asking",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		asking = {
			speaker = "Pale",
			mood = "shocked",
			lines = {
				"...You're serious.",
			},
			next = "message",
		},
		message = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				'Ms. Hale told us on Saturday: "I owe that boy a look at his drawing. Years late. Tell him I\'m ready."',
				"Your initials are on the last page of her old sketchbook, Augustin. A.P. She never forgot.",
			},
			next = "drawing",
		},
		drawing = {
			speaker = "Narrator",
			lines = {
				"Pale goes very still. Then he opens the desk drawer and takes out a folded piece of paper, soft from years of being folded.",
				"It's a city. Not grey. Every window is a different color, and there are people in every one of them.",
			},
			next = "pale3",
		},
		pale3 = {
			speaker = "Pale",
			mood = "normal",
			lines = {
				"I drew this one for her. I never gave it to her. I decided it was easier not to want anything.",
				"I think I'd like to give it to her now. And then I think I have a lot of things to take down.",
			},
			next = "morning",
		},
		morning = {
			speaker = "Narrator",
			lines = {
				"The next morning, the Stillwater billboard is blank. A notice on the pier says the company is closing and the lake belongs to the town.",
				"Nobody hands out Calm anymore. The arcade bleeps, the library is open, and Mrs. Lim's stand has a line around the block.",
			},
			next = "hale",
		},
		hale = {
			speaker = "Hale",
			mood = "smirk",
			lines = {
				"A man came by the art room before school. He brought me a drawing. I've put it on the wall, right in the middle.",
				"He's going to start over. Slowly. He asked if the art club takes grown-ups. I said we'd see.",
			},
			next = "bell",
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"At 6 PM, the Afterbell rings. Same as always. Some people in Kessler will always need a little help.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"So we're not closing the Underside. We're looking after it. Somebody has to answer when it rings.",
			},
			next = "theo",
		},
		theo = {
			speaker = "Theo",
			mood = "smirk",
			lines = {
				"Keepers of the Underside. I want it on a jacket.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"Same time tomorrow, then. Keepers.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Narrator",
			lines = {
				"The story of One Quiet Night is over. But the Afterbell keeps ringing, and Kessler keeps going.",
				"Thanks for playing this far. Your worlds are still open whenever you want to go back.",
			},
			effects = { setFlags = { "storyFinale" } },
		},
	},
}

return TheQuietDesk
