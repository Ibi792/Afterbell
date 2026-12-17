--!strict
-- Coach Dale story beat at rank 1: only two kids showed up, and you tell him why.

local DaleRank1 = {
	id = "DaleRank1",
	title = "Two kids",
	cast = { "Dale" },
	start = "two",
	nodes = {
		two = {
			speaker = "Dale",
			lines = {
				"Two kids again today. Last year I had twenty.",
				"I blew the whistle louder and everything. You've been watching. What am I doing wrong?",
			},
			options = {
				{
					text = "Honestly? The yelling kind of scares people.",
					next = "honest",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 6 } },
				},
				{
					text = "Maybe practice could be more fun?",
					next = "fun",
					effects = { bond = { Dale = 4 } },
				},
				{
					text = "Maybe the whistle needs a nicer ringtone.",
					next = "ringtone",
					silly = true,
					effects = { bond = { Dale = 4 } },
				},
			},
		},
		honest = {
			speaker = "Dale",
			lines = {
				"Scares them? I'm not trying to scare anybody! I'm trying to pump them up!",
				"...Huh. Nobody's ever told me that.",
			},
			next = "later",
		},
		fun = {
			speaker = "Dale",
			lines = { "Fun? Practice IS fun. Laps are fun. Right? ...Right?" },
			next = "later",
		},
		ringtone = {
			speaker = "Dale",
			lines = { "Ha! A whistle that plays a little song. Now there's an idea. A bad one. But an idea." },
			next = "later",
		},
		later = {
			speaker = "Dale",
			lines = { "I gotta think about this. Will you come back and tell me if I'm getting it right?" },
			options = {
				{
					text = "Sure, Coach. I've got your back.",
					effects = { bond = { Dale = 5 } },
				},
				{
					text = "Only if you try one practice with no yelling.",
					effects = { stats = { Nerve = 1 }, bond = { Dale = 4 } },
				},
			},
		},
	},
}

return DaleRank1
