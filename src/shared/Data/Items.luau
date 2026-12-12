--!strict
-- Battle items. Snack-themed, kid friendly. Numbers are a first pass, tune freely.
-- effect: "heal" restores HP, "sp" restores SP.
-- target: "ally" = tap one party member, "party" = everyone at once.

export type ItemDef = {
	id: string,
	name: string,
	blurb: string,
	effect: "heal" | "sp",
	amount: number,
	target: "ally" | "party",
	maxStack: number,
}

local Items: { [string]: ItemDef } = {
	JuiceBox = {
		id = "JuiceBox",
		name = "Juice Box",
		blurb = "Restores 50 HP to one ally. Tiny straw, big comeback.",
		effect = "heal",
		amount = 50,
		target = "ally",
		maxStack = 9,
	},
	TrailMix = {
		id = "TrailMix",
		name = "Trail Mix",
		blurb = "Restores 30 HP to the whole party. Everyone gets a handful.",
		effect = "heal",
		amount = 30,
		target = "party",
		maxStack = 9,
	},
	FizzyPop = {
		id = "FizzyPop",
		name = "Fizzy Pop",
		blurb = "Restores 12 SP to one ally. The bubbles go straight to your Echo.",
		effect = "sp",
		amount = 12,
		target = "ally",
		maxStack = 9,
	},
}

return Items
