--!strict
-- Enemies by world. World 1 is the Underside that comes from Juno's problem: a looping, empty after-party.
-- Cartoon party leftovers that came to life. Nothing scary, nothing gross.
-- Stats are a first pass for CombatMath (attack vs defense, speed sets turn order). Tune freely.
-- Affinities: anything not listed is "normal". Every enemy has at least one weakness (tests check).

export type EnemySkill = {
	id: string,
	name: string,
	element: string,
	power: number,
	target: "one" | "all",
}

export type EnemyDef = {
	id: string,
	name: string,
	world: number,
	blurb: string,
	level: number,
	hp: number,
	attack: number,
	defense: number,
	speed: number,
	affinities: { [string]: "weak" | "resist" | "null" },
	skills: { EnemySkill },
	xp: number,
	marks: number,
	drops: { string }?, -- Data/Items ids it can drop after a win (Logic/Loot picks one)
	dropChance: number?, -- percent; Loot.DROP_CHANCE if missing. Bosses always drop (100)
	boss: boolean?, -- the world's boss: only waits at the top of the Underside, never in normal fights
}

local Enemies: { [string]: EnemyDef } = {
	PartyPopper = {
		id = "PartyPopper",
		name = "Party Popper",
		world = 1,
		blurb = "Goes off at the worst moment. Every time.",
		level = 1,
		hp = 40,
		attack = 12,
		defense = 8,
		speed = 14,
		affinities = { Frost = "weak", Blaze = "resist" },
		skills = {
			{ id = "confettiBurst", name = "Confetti Burst", element = "Blaze", power = 30, target = "one" },
			{ id = "pop", name = "Pop!", element = "Physical", power = 18, target = "all" },
		},
		xp = 8,
		marks = 5,
		drops = { "JuiceBox", "FizzyPop" },
	},
	Wallflower = {
		id = "Wallflower",
		name = "Wallflower",
		world = 1,
		blurb = "A potted plant that hides in the corner and hopes nobody asks it to dance.",
		level = 1,
		hp = 50,
		attack = 9,
		defense = 12,
		speed = 6,
		affinities = { Blaze = "weak", Gale = "resist" },
		skills = {
			{ id = "shyPetal", name = "Shy Petal", element = "Gale", power = 26, target = "one" },
			{
				id = "rootedSpot",
				name = "Rooted to the Spot",
				element = "Physical",
				power = 22,
				target = "one",
			},
		},
		xp = 9,
		marks = 6,
		drops = { "JuiceBox" },
	},
	SkipTrack = {
		id = "SkipTrack",
		name = "Skip Track",
		world = 1,
		blurb = "A scratched record that never plays a song all the way through.",
		level = 2,
		hp = 46,
		attack = 14,
		defense = 9,
		speed = 16,
		affinities = { Gale = "weak", Volt = "null" },
		skills = {
			{ id = "needleScratch", name = "Needle Scratch", element = "Volt", power = 34, target = "one" },
			{ id = "skipAhead", name = "Skip Ahead", element = "Physical", power = 24, target = "one" },
		},
		xp = 11,
		marks = 7,
		drops = { "FizzyPop" },
	},
	GhostGuest = {
		id = "GhostGuest",
		name = "Ghost Guest",
		world = 1,
		blurb = "A bedsheet in a party hat. Always leaves without saying goodbye.",
		level = 2,
		hp = 44,
		attack = 15,
		defense = 10,
		speed = 12,
		affinities = { Radiant = "weak", Physical = "resist" },
		skills = {
			{ id = "leaveEarly", name = "Leave Early", element = "Void", power = 32, target = "one" },
			{ id = "coldShoulder", name = "Cold Shoulder", element = "Frost", power = 22, target = "all" },
		},
		xp = 12,
		marks = 8,
		drops = { "FizzyPop", "JuiceBox" },
	},
	PunchBowl = {
		id = "PunchBowl",
		name = "Punch Bowl",
		world = 1,
		blurb = "Sloshy, sugary, and way too excited. Gets everyone a little too hyper.",
		level = 3,
		hp = 64,
		attack = 13,
		defense = 14,
		speed = 8,
		affinities = { Volt = "weak", Frost = "resist" },
		skills = {
			{ id = "brainFreeze", name = "Brain Freeze", element = "Frost", power = 30, target = "one" },
			{ id = "sugarRush", name = "Sugar Rush", element = "Physical", power = 20, target = "all" },
		},
		xp = 14,
		marks = 10,
		drops = { "JuiceBox", "TrailMix" },
	},
	-- World 1 boss. The party can't end while the song keeps playing, so nobody ever has to leave.
	LonelyJukebox = {
		id = "LonelyJukebox",
		name = "Lonely Jukebox",
		world = 1,
		blurb = "Plays the last song on repeat so the party never ends. It just doesn't want everyone to go.",
		level = 4,
		hp = 200,
		attack = 14,
		defense = 14,
		speed = 9,
		affinities = { Radiant = "weak", Frost = "weak", Volt = "resist" },
		skills = {
			{ id = "sameSong", name = "Same Song Again", element = "Volt", power = 32, target = "one" },
			{ id = "bassDrop", name = "Bass Drop", element = "Physical", power = 20, target = "all" },
		},
		xp = 60,
		marks = 40,
		drops = { "TrailMix" },
		dropChance = 100,
		boss = true,
	},
}

return Enemies
