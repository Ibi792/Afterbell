--!strict
-- Theo's recruit scene. Plays right after a talk with him once your Bond reaches the recruit rank.
-- His Echo, Drip, wakes up and he joins your night party (PartyService adds him when it ends).

local TheoAwakens = {
	id = "TheoAwakens",
	title = "Drip",
	cast = { "Theo", "Narrator" },
	start = "squeak",
	nodes = {
		squeak = {
			speaker = "Narrator",
			lines = {
				"Theo's sneakers squeak. Then they keep squeaking. Frost swirls across the ground.",
				"A glowing figure in a giant puffy jacket strikes a pose behind him.",
			},
			next = "pose",
		},
		pose = {
			speaker = "Theo",
			lines = {
				"Okay. Okay okay okay. Is there a guy behind me? Is he posing?",
				"He's doing a better pose than me. Rude.",
			},
			options = {
				{
					text = "That's your Echo. It showed up when you stopped pretending.",
					next = "name",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "He's got style. Kind of like you.",
					next = "name",
					effects = { stats = { Style = 1 } },
				},
				{
					text = "Pose back. This is a pose-off now.",
					next = "poseOff",
					silly = true,
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		poseOff = {
			speaker = "Theo",
			lines = { "I can't lose to my own glowing jacket guy.", "...We tied. Honestly? That's growth." },
			next = "name",
		},
		name = {
			speaker = "Theo",
			lines = {
				"He's all ice and drip. Cool on the outside, like me.",
				"Drip. His name's Drip. And he's real, so I guess I have to be too.",
			},
			next = "join",
		},
		join = {
			speaker = "Theo",
			lines = { "If you're heading into the Underside, count me in.", "Scared and all, right?" },
			next = "joined",
		},
		joined = {
			speaker = "Narrator",
			lines = { "Theo and Drip joined your night party!" },
		},
	},
}

return TheoAwakens
