--!strict
-- Gear: one weapon and one charm per player, simple stat boosts. Numbers are a first pass, tune freely.
-- slot: "weapon" or "charm". bonus: what it adds to your fighter while equipped.
-- price: Marks at the hub gear stand, or nil if it can't be bought (drops and gifts only).
-- rare: true = boss drops only (first clear of a world boss), never a normal enemy drop.
-- world: a rare piece that only this world's boss gives (Logic/Loot). nil = any boss's first clear.
-- gift: true = a side Bond gives it (Data/SideBonds `gifts`). Never sold, never dropped.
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
	world: number?,
	gift: boolean?,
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
	GoldenMic = {
		id = "GoldenMic",
		name = "Golden Mic",
		blurb = "+8 attack. From The Big Stage. Your voice, loud and clear.",
		slot = "weapon",
		bonus = { attack = 8 },
		price = nil,
		rare = true,
		world = 3,
	},
	-- Side Bond gifts
	RosasBrush = {
		id = "RosasBrush",
		name = "Rosa's Brush",
		blurb = "+5 attack, +4 SP. A gift from Rosa. Still a little paint on it.",
		slot = "weapon",
		bonus = { attack = 5, maxSp = 4 },
		price = nil,
		rare = false,
		gift = true,
	},
	CoachWhistle = {
		id = "CoachWhistle",
		name = "Coach's Whistle",
		blurb = "+20 max HP, +2 speed. A gift from Coach Dale. Please don't blow it indoors.",
		slot = "charm",
		bonus = { maxHp = 20, speed = 2 },
		price = nil,
		rare = false,
		gift = true,
	},
	LibraryCard = {
		id = "LibraryCard",
		name = "Library Card",
		blurb = "+10 max SP. A gift from Ms. Okafor. It never expires.",
		slot = "charm",
		bonus = { maxSp = 10 },
		price = nil,
		rare = false,
		gift = true,
	},
	LuckyKey = {
		id = "LuckyKey",
		name = "Lucky Key",
		blurb = "+25 max HP, +4 SP. A gift from Pip. Nobody knows what it opens.",
		slot = "charm",
		bonus = { maxHp = 25, maxSp = 4 },
		price = nil,
		rare = false,
		gift = true,
	},
	Joystick = {
		id = "Joystick",
		name = "Joystick",
		blurb = "+4 attack, +2 speed. A gift from Mr. Hollis. Still clicky.",
		slot = "weapon",
		bonus = { attack = 4, speed = 2 },
		price = nil,
		rare = false,
		gift = true,
	},
	BigLadle = {
		id = "BigLadle",
		name = "Big Ladle",
		blurb = "+5 attack, +10 max HP. A gift from Mrs. Lim. Smells a little like soup.",
		slot = "weapon",
		bonus = { attack = 5, maxHp = 10 },
		price = nil,
		rare = false,
		gift = true,
	},
	StopSign = {
		id = "StopSign",
		name = "Stop Sign",
		blurb = "+6 attack. A gift from Grandpa Joe. Enemies have to stop. It's the law.",
		slot = "weapon",
		bonus = { attack = 6 },
		price = nil,
		rare = false,
		gift = true,
	},
	CircuitBracelet = {
		id = "CircuitBracelet",
		name = "Circuit Band",
		blurb = "+2 speed, +6 max SP. A gift from Dex. The little light blinks when you're brave.",
		slot = "charm",
		bonus = { speed = 2, maxSp = 6 },
		price = nil,
		rare = false,
		gift = true,
	},
}

return Gear
