--!strict
-- Recruitable classmates. Look and personality notes guide art and dialogue.

export type ClassmateDef = {
	id: string,
	name: string,
	echo: string,
	evolvesTo: string?, -- their Echo's evolved form (Data/Echoes), at Bond 5 (Logic/Evolution)
	look: string,
	problem: string,
	undersideWorld: string,
	hangouts: { string },
}

local Classmates: { [string]: ClassmateDef } = {
	Juno = {
		id = "Juno",
		name = "Juno Vale",
		echo = "Mixtape",
		evolvesTo = "SideB",
		look = "Bleached bob, oversized bomber, headphones around her neck, skateboard",
		problem = "Leaves before anyone can get close, so nobody can leave her first",
		undersideWorld = "A looping, empty after-party",
		hangouts = { "Rooftop", "Arcade", "Skate spot" },
	},
	Theo = {
		id = "Theo",
		name = "Theo Banks",
		echo = "Drip",
		evolvesTo = "Flow",
		look = "Shoulder-length locs, jorts, chunky sneakers, always a joke ready",
		problem = "The confidence is a front; scared people will see him trying and failing",
		undersideWorld = "A stage where the crowd never stops judging",
		hangouts = { "Courtyard", "Sneaker shop", "Basketball court" },
	},
}

return Classmates
