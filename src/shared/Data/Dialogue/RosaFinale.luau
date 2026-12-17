--!strict
-- Rosa's top rank (best friends): the art show. Plays right after the hangout that reaches rank 5.

local RosaFinale = {
	id = "RosaFinale",
	title = "The art show",
	cast = { "Rosa", "Narrator" },
	start = "show",
	nodes = {
		show = {
			speaker = "Narrator",
			lines = {
				"The art show is packed. Rosa's piece hangs at the very end of the hall.",
				"It's a loud, wobbly painting of the rooftop. You're in it, hanging out.",
			},
			next = "rosa",
		},
		rosa = {
			speaker = "Rosa",
			lines = {
				"Surprise. I didn't know what else to paint. Hanging out was the only time I wasn't scared.",
				"It's not perfect. But it's finished. And it's mine.",
			},
			options = {
				{
					text = "It's my favorite thing in the whole show.",
					next = "fave",
					effects = { stats = { Heart = 1 }, bond = { Rosa = 5 } },
				},
				{
					text = "You did it, Rosa. You actually did it.",
					next = "did",
					effects = { stats = { Nerve = 1 }, bond = { Rosa = 5 } },
				},
				{
					text = "My painted hair looks incredible. Ten out of ten.",
					next = "hair",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Rosa = 5 } },
				},
			},
		},
		fave = {
			speaker = "Rosa",
			lines = { "Stop, you'll make me cry in front of the art teacher." },
			next = "friends",
		},
		did = {
			speaker = "Rosa",
			lines = { "I did. With a lot of bugging. Good bugging." },
			next = "friends",
		},
		hair = {
			speaker = "Rosa",
			lines = { "I used the loudest yellow I own. You're welcome." },
			next = "friends",
		},
		friends = {
			speaker = "Rosa",
			lines = {
				"Hey. Thanks for being my friend. Like, a real one.",
				"Next piece is the dog. Then the city. You're coming to every show. Best friend rules.",
			},
		},
	},
}

return RosaFinale
