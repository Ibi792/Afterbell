--!strict
-- Gear: one weapon and one charm per player, simple stat boosts. Numbers are a first pass, tune freely.
-- slot: "weapon" or "charm". bonus: what it adds to your fighter while equipped.
-- price: Marks at the hub gear stand, or nil if it can't be bought (drops and gifts only).
-- rare: true = boss drops and gifts only, never a normal enemy drop.
-- For scale at level 1: attack 14, max HP 110, max SP 28, speed 11.

export type Bonus = {
	attack: number?,
	maxHp: number?,
	maxSp: number?,
	speed: number?,
}

export type GearDef = {
	id: string,
	name: string,
	blurb: string,
	slot: "weapon" | "charm",
	bonus: Bonus,
	price: number?,
	rare: boolean,
}

local Gear: { [string]: GearDef } = {
	-- Weapons
	FoamBat = {
		id = "FoamBat",
		name = "Foam Bat",
		blurb = "+2 attack. Squeaks on every hit.",
		slot = "weapon",
		bonus = { attack = 2 },
		price = 80,
		rare = false,
	},
	GiantRuler = {
		id = "GiantRuler",
		name = "Giant Ruler",
		blurb = "+4 attack. Measures twelve inches of trouble.",
		slot = "weapon",
		bonus = { attack = 4 },
		price = 200,
		rare = false,
	},
	BubbleWand = {
		id = "BubbleWand",
		name = "Bubble Wand",
		blurb = "+3 attack, +4 SP. Pop goes the problem.",
		slot = "weapon",
		bonus = { attack = 3, maxSp = 4 },
		price = nil,
		rare = false,
	},
	Megaphone = {
		id = "Megaphone",
		name = "Megaphone",
		blurb = "+6 attack. Even the walls hear you now.",
		slot = "weapon",
		bonus = { attack = 6 },
		price = nil,
		rare = true,
	},
	-- Charms
	LuckyEraser = {
		id = "LuckyEraser",
		name = "Lucky Eraser",
		blurb = "+20 max HP. Rubs out the little mistakes.",
		slot = "charm",
		bonus = { maxHp = 20 },
		price = 80,
		rare = false,
	},
	GlowBracelet = {
		id = "GlowBracelet",
		name = "Glow Bracelet",
		blurb = "+6 max SP. Your Echo likes the color.",
		slot = "charm",
		bonus = { maxSp = 6 },
		price = 120,
		rare = false,
	},
	SpeedyLaces = {
		id = "SpeedyLaces",
		name = "Speedy Laces",
		blurb = "+2 speed. Double knotted, just in case.",
		slot = "charm",
		bonus = { speed = 2 },
		price = nil,
		rare = false,
	},
	GoldStar = {
		id = "GoldStar",
		name = "Gold Star",
		blurb = "+40 max HP. Proof you did great.",
		slot = "charm",
		bonus = { maxHp = 40 },
		price = nil,
		rare = true,
	},
}

return Gear
