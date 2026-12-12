--!strict
-- Juno's third hangout, after she's joined your night party. The playlist "for nobody" gets a new name.

local JunoHangout3 = {
	id = "JunoHangout3",
	title = "Track two",
	cast = { "Juno" },
	start = "hey",
	nodes = {
		hey = {
			speaker = "Juno",
			lines = {
				"So, funny thing. Mixtape won't stop replaying last night.",
				"The part where I almost bailed, then didn't. On loop. Very subtle, Mixtape.",
			},
			options = {
				{
					text = "You stayed. That's the part that matters.",
					next = "stayed",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Maybe it's proud of you.",
					next = "proud",
					effects = { stats = { Smarts = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Can it replay the part where I tripped? For science.",
					next = "trip",
					silly = true,
					effects = { bond = { Juno = 3 } },
				},
			},
		},
		stayed = {
			speaker = "Juno",
			lines = { "Yeah. I did, didn't I." },
			next = "playlist",
		},
		proud = {
			speaker = "Juno",
			lines = { "Proud. Of me. Weird thought. Not a bad one." },
			next = "playlist",
		},
		trip = {
			speaker = "Juno",
			lines = { "It already did. Twice. In slow motion. You were very graceful." },
			next = "playlist",
		},
		playlist = {
			speaker = "Juno",
			lines = {
				"Anyway. Remember my playlist for nobody?",
				"I added a second song. So now it needs a new name.",
			},
			options = {
				{
					text = "How about 'A playlist for somebody'?",
					next = "somebody",
					effects = { stats = { Heart = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "Name it after the day you stayed.",
					next = "day",
					effects = { stats = { Style = 1 }, bond = { Juno = 3 } },
				},
				{
					text = "'Songs To Fight Party Poppers To'.",
					next = "poppers",
					silly = true,
					effects = { stats = { Nerve = 1 }, bond = { Juno = 3 } },
				},
			},
		},
		somebody = {
			speaker = "Juno",
			lines = { "For somebody. Okay. I'll allow it." },
			next = "bye",
		},
		day = {
			speaker = "Juno",
			lines = { "Huh. That's actually kind of perfect." },
			next = "bye",
		},
		poppers = {
			speaker = "Juno",
			lines = { "That's a terrible name.", "...I'm typing it in. Don't look." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			lines = { "Two songs. Who knew.", "Same time tomorrow? I'll let you pick track three." },
			effects = { bond = { Juno = 4 } },
		},
	},
}

return JunoHangout3
