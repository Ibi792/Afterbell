--!strict
-- What each enemy looks like in battle: a recipe of parts (same pieces as Data/Kits), standing on the
-- ground at y = 0 and facing +Z (toward the crew). Logic/BattleStage places them on the stage.
-- Cartoon party leftovers come to life: big eyes, bold shapes, a little neon. Change freely; tests check
-- every enemy has a look and that it fits on the stage. Words go on the Back face: in Roblox that's +Z.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Parent.Logic.Decor) else require("../Logic/Decor")

type Piece = Decor.Piece

local WHITE = { 250, 248, 242 }
local INK = { 27, 21, 48 }
local GOLD = { 255, 204, 64 }
local GREY = { 150, 154, 162 }

local function block(name: string, pos: { number }, size: { number }, color: { number }, extra: any?): Piece
	local piece: any = { name = name, pos = pos, size = size, color = color, collide = false }
	for k, v in extra or {} do
		piece[k] = v
	end
	return piece :: Piece
end

local function ball(name: string, pos: { number }, size: number, color: { number }, extra: any?): Piece
	local piece = block(name, pos, { size, size, size }, color, extra)
	piece.shape = "Ball"
	return piece
end

-- An upright cylinder (Roblox cylinders run along X, so it's stood on its end).
local function post(
	name: string,
	pos: { number },
	height: number,
	width: number,
	color: { number },
	extra: any?
): Piece
	local piece = block(name, pos, { height, width, width }, color, extra)
	piece.shape = "Cylinder"
	piece.rot = { 0, 0, 90 }
	return piece
end

-- A disc facing the crew (+Z): records, clock faces, lenses.
local function disc(
	name: string,
	pos: { number },
	thick: number,
	width: number,
	color: { number },
	extra: any?
): Piece
	local piece = block(name, pos, { thick, width, width }, color, extra)
	piece.shape = "Cylinder"
	piece.rot = { 0, 90, 0 }
	return piece
end

-- Two cartoon eyes on a face at height y, front surface z. `look` nudges the pupils sideways.
local function eyes(
	list: { Piece },
	y: number,
	z: number,
	spread: number,
	size: number,
	look: number?,
	cx: number?
)
	for _, side in { -1, 1 } do
		local x = (cx or 0) + side * spread
		table.insert(list, ball("Eye", { x, y, z }, size, WHITE))
		table.insert(
			list,
			ball("Pupil", { x + (look or 0) * size * 0.2, y, z + size * 0.32 }, size * 0.5, INK)
		)
	end
end

-- Angry or worried brows over the eyes. tilt > 0 is cross, < 0 is sad.
local function brows(list: { Piece }, y: number, z: number, spread: number, width: number, tilt: number)
	for _, side in { -1, 1 } do
		table.insert(
			list,
			block(
				"Brow",
				{ side * spread, y, z },
				{ width, width * 0.22, 0.3 },
				INK,
				{ rot = { 0, 0, -side * tilt } }
			)
		)
	end
end

local Looks: { [string]: { Piece } } = {}

-- World 1: the After-Party --------------------------------------------------------------------------

do -- A party popper with streamers bursting out the top.
	local PINK, PINK_DARK = { 255, 95, 190 }, { 200, 50, 140 }
	local l: { Piece } = {
		post("Base", { 0, 0.6, 0 }, 1.2, 3.6, PINK_DARK),
		post("Body", { 0, 2.2, 0 }, 2.2, 3, PINK),
		post("Stripe", { 0, 2.2, 0 }, 0.4, 3.1, GOLD),
		post("Neck", { 0, 3.9, 0 }, 1.2, 2.2, PINK),
		post("Lip", { 0, 4.6, 0 }, 0.3, 2.5, GOLD),
		block(
			"Streamer",
			{ -0.9, 5.8, 0 },
			{ 0.25, 2.4, 0.25 },
			{ 79, 240, 255 },
			{ material = "Neon", rot = { 0, 0, 25 } }
		),
		block(
			"Streamer",
			{ 0.9, 5.9, 0.2 },
			{ 0.25, 2.6, 0.25 },
			{ 200, 255, 77 },
			{ material = "Neon", rot = { 0, 0, -30 } }
		),
		block(
			"Streamer",
			{ 0, 6.1, -0.3 },
			{ 0.25, 2.8, 0.25 },
			GOLD,
			{ material = "Neon", rot = { 15, 0, 5 } }
		),
		ball("Confetti", { -1.6, 6.6, 0.4 }, 0.4, { 79, 240, 255 }, { material = "Neon" }),
		ball("Confetti", { 1.7, 6.9, -0.2 }, 0.4, { 255, 95, 190 }, { material = "Neon" }),
		ball("Confetti", { 0.3, 7.4, 0.3 }, 0.35, { 200, 255, 77 }, { material = "Neon" }),
	}
	eyes(l, 3.1, 1.35, 0.6, 0.9)
	brows(l, 3.75, 1.5, 0.6, 0.8, 18)
	Looks.PartyPopper = l
end

do -- A shy potted plant, flower face turned a little away.
	local POT, LEAF, PETAL = { 214, 110, 70 }, { 96, 200, 110 }, { 255, 140, 200 }
	local l: { Piece } = {
		post("Pot", { 0, 0.9, 0 }, 1.8, 2.6, POT),
		post("PotRim", { 0, 1.9, 0 }, 0.4, 2.9, { 240, 140, 96 }),
		post("Soil", { 0, 2.12, 0 }, 0.1, 2.5, { 90, 60, 40 }),
		block("Stem", { 0, 3.4, 0 }, { 0.3, 2.6, 0.3 }, LEAF),
		block("Leaf", { -0.8, 3.1, 0 }, { 1.4, 0.2, 0.7 }, LEAF, { rot = { 0, 0, 25 } }),
		block("Leaf", { 0.8, 3.6, 0 }, { 1.4, 0.2, 0.7 }, LEAF, { rot = { 0, 0, -25 } }),
		disc("Face", { 0, 5.2, 0 }, 0.5, 2.2, GOLD, { rot = { 0, 70, 0 } }),
	}
	for i = 0, 5 do
		local a = math.rad(i * 60)
		table.insert(l, ball("Petal", { math.cos(a) * 1.35, 5.2 + math.sin(a) * 1.35, -0.1 }, 1.1, PETAL))
	end
	eyes(l, 5.3, 0.35, 0.45, 0.6, -1)
	table.insert(l, ball("Blush", { -0.75, 4.85, 0.3 }, 0.35, { 255, 120, 150 }))
	table.insert(l, ball("Blush", { 0.75, 4.85, 0.3 }, 0.35, { 255, 120, 150 }))
	Looks.Wallflower = l
end

do -- A scratched record on little legs.
	local l: { Piece } = {
		block("Leg", { -0.8, 0.7, 0 }, { 0.35, 1.4, 0.35 }, INK),
		block("Leg", { 0.8, 0.7, 0 }, { 0.35, 1.4, 0.35 }, INK),
		block("Shoe", { -0.8, 0.2, 0.25 }, { 0.8, 0.4, 1 }, { 255, 95, 190 }),
		block("Shoe", { 0.8, 0.2, 0.25 }, { 0.8, 0.4, 1 }, { 255, 95, 190 }),
		disc("Record", { 0, 4.3, 0 }, 0.4, 6, { 30, 26, 40 }),
		disc("Groove", { 0, 4.3, 0.05 }, 0.4, 4.6, { 52, 46, 66 }),
		disc("Groove", { 0, 4.3, 0.1 }, 0.4, 3.6, { 30, 26, 40 }),
		disc("Label", { 0, 4.3, 0.15 }, 0.4, 2.4, { 255, 80, 90 }),
		disc("Hole", { 0, 4.3, 0.2 }, 0.4, 0.3, INK),
		block(
			"Scratch",
			{ 1.6, 5.6, 0.25 },
			{ 2.2, 0.15, 0.1 },
			{ 79, 240, 255 },
			{ material = "Neon", rot = { 0, 0, -35 } }
		),
		block(
			"Scratch",
			{ -1.7, 3, 0.25 },
			{ 1.4, 0.15, 0.1 },
			{ 79, 240, 255 },
			{ material = "Neon", rot = { 0, 0, 20 } }
		),
	}
	eyes(l, 4.6, 0.5, 0.5, 0.6)
	brows(l, 5.1, 0.6, 0.5, 0.6, -15)
	Looks.SkipTrack = l
end

do -- A bedsheet ghost in a party hat.
	local SHEET = { 236, 240, 255 }
	local l: { Piece } = {
		ball("Head", { 0, 4.6, 0 }, 3.2, SHEET),
		block("Sheet", { 0, 2.6, 0 }, { 3.2, 3, 3 }, SHEET),
		ball("Hem", { -1.1, 1.1, 0.4 }, 1.2, SHEET),
		ball("Hem", { 0, 1.0, 0.6 }, 1.2, SHEET),
		ball("Hem", { 1.1, 1.1, 0.4 }, 1.2, SHEET),
		post("Hat", { 0.4, 6.4, 0 }, 0.8, 1.1, { 79, 240, 255 }, { rot = { 0, 0, 78 } }),
		post("Hat", { 0.55, 7.1, 0 }, 0.7, 0.7, { 255, 95, 190 }, { rot = { 0, 0, 78 } }),
		post("Hat", { 0.7, 7.7, 0 }, 0.6, 0.35, { 79, 240, 255 }, { rot = { 0, 0, 78 } }),
		ball("Pom", { 0.8, 8.1, 0 }, 0.5, GOLD, { material = "Neon" }),
		ball("Eye", { -0.55, 4.7, 1.45 }, 0.6, INK),
		ball("Eye", { 0.55, 4.7, 1.45 }, 0.6, INK),
		ball("Mouth", { 0, 3.95, 1.5 }, 0.45, INK),
	}
	Looks.GhostGuest = l
end

do -- A glass punch bowl sloshing with neon punch and a ladle.
	local GLASS = { 200, 235, 255 }
	local l: { Piece } = {
		post("Foot", { 0, 0.3, 0 }, 0.6, 2, GLASS, { material = "Glass", transparency = 0.2 }),
		post("Stem", { 0, 1, 0 }, 1, 0.9, GLASS, { material = "Glass", transparency = 0.2 }),
		post("Bowl", { 0, 2.5, 0 }, 2, 5, GLASS, { material = "Glass", transparency = 0.35 }),
		post("Punch", { 0, 2.8, 0 }, 1.6, 4.6, { 255, 60, 140 }, { material = "Neon", transparency = 0.15 }),
		block(
			"Ice",
			{ -1, 3.7, 0.6 },
			{ 0.8, 0.8, 0.8 },
			GLASS,
			{ material = "Glass", transparency = 0.3, rot = { 20, 30, 10 } }
		),
		block(
			"Ice",
			{ 0.9, 3.7, -0.5 },
			{ 0.7, 0.7, 0.7 },
			GLASS,
			{ material = "Glass", transparency = 0.3, rot = { 10, 50, 30 } }
		),
		block(
			"Ladle",
			{ 1.6, 4.4, -0.4 },
			{ 0.2, 3.2, 0.2 },
			{ 220, 220, 230 },
			{ material = "Metal", rot = { 0, 0, -25 } }
		),
		ball("LadleCup", { 2.3, 5.9, -0.4 }, 0.8, { 220, 220, 230 }, { material = "Metal" }),
	}
	eyes(l, 2.6, 2.45, 0.8, 0.9, 1)
	table.insert(l, block("Grin", { 0, 1.85, 2.4 }, { 1.4, 0.25, 0.2 }, INK))
	Looks.PunchBowl = l
end

do -- The world 1 boss: a huge glowing jukebox that won't let the song end.
	local WOOD, CHROME = { 120, 60, 140 }, { 230, 230, 240 }
	local l: { Piece } = {
		block("Base", { 0, 0.8, 0 }, { 9, 1.6, 5 }, { 80, 40, 100 }),
		block("Body", { 0, 5.6, 0 }, { 8, 8, 4.4 }, WOOD),
		disc("Arch", { 0, 9.6, 0 }, 4.4, 8, WOOD, { rot = { 0, 90, 0 } }),
		block("Grille", { 0, 3.6, 2.25 }, { 6, 3.4, 0.2 }, { 40, 24, 50 }),
		block(
			"Window",
			{ 0, 8.4, 2.25 },
			{ 5, 3.2, 0.2 },
			{ 255, 230, 160 },
			{ material = "Neon", transparency = 0.1 }
		),
		disc("Record", { 0, 8.4, 2.4 }, 0.15, 2.4, INK),
		block("Buttons", { 0, 6.1, 2.3 }, { 5.4, 0.7, 0.3 }, CHROME, { material = "Metal" }),
		block("Tube", { -4.15, 6, 2.1 }, { 0.5, 9, 0.5 }, { 255, 95, 210 }, { material = "Neon" }),
		block("Tube", { 4.15, 6, 2.1 }, { 0.5, 9, 0.5 }, { 255, 95, 210 }, { material = "Neon" }),
		disc("TubeArch", { 0, 10.4, 2.1 }, 0.5, 8.6, { 79, 240, 255 }, { material = "Neon" }),
		disc("TubeArchInside", { 0, 10.4, 2.15 }, 0.5, 7.6, WOOD),
	}
	for i = -2, 2 do
		table.insert(
			l,
			block("Slat", { i * 1.1, 3.6, 2.4 }, { 0.3, 3, 0.15 }, { 255, 95, 210 }, { material = "Neon" })
		)
	end
	eyes(l, 8.6, 2.5, 1.2, 1.4)
	brows(l, 9.7, 2.6, 1.2, 1.3, -18)
	table.insert(l, ball("Tear", { 1.9, 7.6, 2.7 }, 0.5, { 79, 240, 255 }, { material = "Neon" }))
	Looks.LonelyJukebox = l
end

-- World 2: the Endless Exam ---------------------------------------------------------------------------

do -- A sheet of paper jumping out yelling QUESTION ONE.
	local PAPER = { 252, 250, 240 }
	local l: { Piece } = {
		block("Leg", { -0.7, 0.8, 0 }, { 0.3, 1.6, 0.3 }, INK),
		block("Leg", { 0.7, 0.8, 0 }, { 0.3, 1.6, 0.3 }, INK, { rot = { 0, 0, -15 } }),
		block("Sheet", { 0, 4.2, 0 }, { 3.8, 5, 0.3 }, PAPER, { rot = { 0, 0, -6 } }),
		block("Fold", { 1.6, 6.5, 0.1 }, { 0.8, 0.8, 0.25 }, { 225, 222, 210 }, { rot = { 0, 0, 39 } }),
		block("Title", { -0.1, 5.7, 0.2 }, { 2.6, 1.1, 0.1 }, PAPER, {
			rot = { 0, 0, -6 },
			text = { text = "Q1!", color = { 220, 40, 60 }, font = "LuckiestGuy" },
		}),
		block("Arm", { -2.3, 4.6, 0 }, { 1.6, 0.25, 0.25 }, INK, { rot = { 0, 0, 40 } }),
		block("Arm", { 2.3, 4.2, 0 }, { 1.6, 0.25, 0.25 }, INK, { rot = { 0, 0, -30 } }),
	}
	for i = 0, 2 do
		table.insert(
			l,
			block(
				"Line",
				{ 0, 2.4 + i * 0.5, 0.2 },
				{ 3, 0.08, 0.05 },
				{ 120, 160, 230 },
				{ rot = { 0, 0, -6 } }
			)
		)
	end
	eyes(l, 4.4, 0.35, 0.65, 0.8)
	brows(l, 5, 0.45, 0.65, 0.7, 20)
	table.insert(l, ball("Mouth", { 0, 3.5, 0.3 }, 0.7, INK))
	Looks.PopQuiz = l
end

do -- A cross red pen with its own circle of shame floating behind it.
	local RED = { 230, 40, 60 }
	local l: { Piece } = {
		post("Barrel", { 0, 3.6, 0 }, 5.6, 1.6, RED),
		post("Grip", { 0, 1.4, 0 }, 1.2, 1.7, { 60, 60, 70 }),
		post("TipCone", { 0, 0.55, 0 }, 0.5, 1, { 220, 220, 230 }, { material = "Metal" }),
		ball("Tip", { 0, 0.25, 0 }, 0.5, RED, { material = "Neon" }),
		post("Cap", { 0, 6.8, 0 }, 1, 1.8, { 180, 20, 40 }),
		block("Clip", { 0, 5.9, 0.95 }, { 0.3, 2.2, 0.2 }, { 220, 220, 230 }, { material = "Metal" }),
	}
	for i = 0, 9 do
		local a = math.rad(i * 36)
		table.insert(
			l,
			ball(
				"Circle",
				{ math.cos(a) * 3.2, 4.2 + math.sin(a) * 3.2, -1.2 },
				0.6,
				RED,
				{ material = "Neon" }
			)
		)
	end
	eyes(l, 4.4, 0.8, 0.45, 0.65, 1)
	brows(l, 5, 0.9, 0.45, 0.6, 25)
	Looks.RedPen = l
end

do -- A school bell that rings the second you sit down.
	local BRASS = { 240, 190, 70 }
	local l: { Piece } = {
		block("Pole", { 0, 2.2, -1 }, { 0.5, 4.4, 0.5 }, GREY, { material = "Metal" }),
		block("Plate", { 0, 5.2, -0.9 }, { 2.4, 2.4, 0.4 }, { 120, 124, 134 }, { material = "Metal" }),
		ball("Dome", { 0, 5.2, 0.4 }, 3.4, BRASS, { material = "Metal" }),
		ball("Clapper", { 0, 3.5, 0.9 }, 0.8, { 120, 124, 134 }, { material = "Metal" }),
		block("Ring", { -2.8, 6, 0.5 }, { 1.2, 0.2, 0.2 }, GOLD, { material = "Neon", rot = { 0, 0, -30 } }),
		block("Ring", { -2.9, 4.8, 0.5 }, { 1.2, 0.2, 0.2 }, GOLD, { material = "Neon", rot = { 0, 0, 15 } }),
		block("Ring", { 2.8, 6, 0.5 }, { 1.2, 0.2, 0.2 }, GOLD, { material = "Neon", rot = { 0, 0, 30 } }),
		block("Ring", { 2.9, 4.8, 0.5 }, { 1.2, 0.2, 0.2 }, GOLD, { material = "Neon", rot = { 0, 0, -15 } }),
	}
	eyes(l, 5.6, 1.95, 0.6, 0.8)
	brows(l, 6.3, 2, 0.6, 0.7, 22)
	Looks.LateBell = l
end

do -- A library book so stuffed with homework it can barely open.
	local COVER, PAGES = { 60, 120, 200 }, { 250, 244, 225 }
	local l: { Piece } = {
		block("Pages", { 0, 2.4, 0 }, { 3.6, 4.4, 2 }, PAGES),
		block("Cover", { 0, 2.5, 1.15 }, { 4, 4.8, 0.3 }, COVER),
		block("Cover", { 0, 2.5, -1.15 }, { 4, 4.8, 0.3 }, COVER),
		block("Spine", { -2, 2.5, 0 }, { 0.3, 4.8, 2.6 }, { 40, 90, 160 }),
		block("Homework", { 0.4, 4.9, 0.2 }, { 3, 0.4, 1.8 }, WHITE, { rot = { 0, 10, 6 } }),
		block("Homework", { 0.2, 5.3, -0.1 }, { 2.8, 0.4, 1.6 }, { 255, 246, 168 }, { rot = { 0, -14, -4 } }),
		block("Homework", { 0.5, 5.7, 0.1 }, { 2.6, 0.4, 1.5 }, WHITE, { rot = { 0, 20, 3 } }),
		block("Ribbon", { 1.2, 0.75, 1.3 }, { 0.3, 1.4, 0.1 }, { 230, 40, 60 }),
		block("Stamp", { 0.6, 1.5, 1.32 }, { 2.4, 0.9, 0.05 }, COVER, {
			text = { text = "LATE", color = { 230, 40, 60 }, font = "LuckiestGuy" },
		}),
	}
	eyes(l, 3.2, 1.45, 0.7, 0.85, -1)
	brows(l, 3.9, 1.55, 0.7, 0.7, -20)
	Looks.OverdueBook = l
end

do -- A wobbly line that keeps moving the goal up.
	local LINE = { 107, 227, 160 }
	local l: { Piece } = {}
	local points = { { -2.6, 0.6 }, { -1.4, 2.2 }, { -0.4, 1.6 }, { 0.6, 3.6 }, { 1.6, 3.0 }, { 2.4, 5.2 } }
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local length = math.sqrt(dx * dx + dy * dy)
		local angle = math.deg(math.atan2(dy, dx))
		table.insert(
			l,
			block("Line", { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0 }, { length + 0.4, 0.5, 0.5 }, LINE, {
				material = "Neon",
				rot = { 0, 0, angle },
			})
		)
	end
	table.insert(l, ball("Head", { 2.4, 6.2, 0 }, 2, LINE))
	table.insert(l, block("Goal", { 2.4, 8.1, -0.2 }, { 1.8, 0.25, 0.25 }, GOLD, { material = "Neon" }))
	table.insert(l, block("Arrow", { 2.4, 7.6, 0 }, { 0.3, 0.9, 0.3 }, GOLD, { material = "Neon" }))
	eyes(l, 6.35, 0.85, 0.4, 0.6, -1, 2.4)
	Looks.GradeCurve = l
end

do -- The world 2 boss: a giant test booklet with a ticking clock for a face, pencils for arms.
	local BOOK, CLOCK = { 245, 242, 230 }, { 255, 255, 250 }
	local l: { Piece } = {
		block("Legs", { 0, 1, 0 }, { 6, 2, 3 }, { 60, 60, 70 }),
		block("Booklet", { 0, 7.5, 0 }, { 10, 11, 3 }, BOOK),
		block("Cover", { 0, 7.5, 1.55 }, { 10.2, 11.2, 0.2 }, { 90, 140, 110 }),
		block("Title", { 0, 12, 1.7 }, { 8, 1.4, 0.1 }, { 90, 140, 110 }, {
			text = { text = "FINAL EXAM", color = { 255, 246, 168 }, font = "LuckiestGuy" },
		}),
		disc("Clock", { 0, 7.4, 1.8 }, 0.4, 6.4, CLOCK),
		disc("ClockRim", { 0, 7.4, 1.7 }, 0.4, 7, { 255, 211, 77 }, { material = "Neon" }),
		block("HandHour", { 0.6, 7.9, 2.1 }, { 0.3, 1.8, 0.1 }, INK, { rot = { 0, 0, -35 } }),
		block("HandMinute", { -0.9, 8.6, 2.1 }, { 0.25, 2.8, 0.1 }, { 230, 40, 60 }, { rot = { 0, 0, 30 } }),
		block("Pencil", { -6.6, 7.2, 0 }, { 0.8, 6, 0.8 }, GOLD, { rot = { 0, 0, 35 } }),
		block("Pencil", { 6.6, 7.2, 0 }, { 0.8, 6, 0.8 }, GOLD, { rot = { 0, 0, -35 } }),
		ball("Eraser", { -8.3, 9.7, 0 }, 1, { 255, 140, 170 }),
		ball("Eraser", { 8.3, 9.7, 0 }, 1, { 255, 140, 170 }),
	}
	for i = 0, 11 do
		local a = math.rad(i * 30)
		table.insert(
			l,
			block("Tick", { math.sin(a) * 2.75, 7.4 + math.cos(a) * 2.75, 2.05 }, { 0.2, 0.5, 0.1 }, INK, {
				rot = { 0, 0, -i * 30 },
			})
		)
	end
	eyes(l, 6.6, 2.2, 1.3, 1.2)
	brows(l, 7.6, 2.3, 1.3, 1.2, 25)
	Looks.FinalExam = l
end

-- World 3: the Big Stage -------------------------------------------------------------------------------

do -- A stage light that hogs the attention, on a tripod.
	local CAN = { 50, 50, 60 }
	local l: { Piece } = {
		block("Leg", { -1, 1.4, -0.6 }, { 0.25, 3, 0.25 }, GREY, { material = "Metal", rot = { 0, 0, 20 } }),
		block("Leg", { 1, 1.4, -0.6 }, { 0.25, 3, 0.25 }, GREY, { material = "Metal", rot = { 0, 0, -20 } }),
		block("Leg", { 0, 1.4, 0.6 }, { 0.25, 3, 0.25 }, GREY, { material = "Metal", rot = { 20, 0, 0 } }),
		block("Yoke", { 0, 3.6, 0 }, { 3.4, 0.3, 0.4 }, GREY, { material = "Metal" }),
		block("YokeSide", { -1.6, 4.4, 0 }, { 0.3, 1.8, 0.4 }, GREY, { material = "Metal" }),
		block("YokeSide", { 1.6, 4.4, 0 }, { 0.3, 1.8, 0.4 }, GREY, { material = "Metal" }),
		disc("Can", { 0, 4.8, 0 }, 3.6, 2.9, CAN, { rot = { -12, 90, 0 } }),
		disc(
			"Lens",
			{ 0, 5.2, 1.8 },
			0.3,
			2.5,
			{ 255, 246, 168 },
			{ material = "Neon", rot = { -12, 90, 0 } }
		),
		block(
			"Beam",
			{ 0, 5.9, 5 },
			{ 3, 0.4, 6 },
			{ 255, 246, 168 },
			{ material = "Neon", transparency = 0.75, rot = { -12, 0, 0 } }
		),
	}
	eyes(l, 6.6, 0.6, 0.55, 0.7)
	brows(l, 7.2, 0.7, 0.55, 0.6, 25)
	Looks.SpotlightHog = l
end

do -- A grumpy red velvet theater seat that boos everything.
	local VELVET, TRIM = { 180, 30, 60 }, { 255, 204, 64 }
	local l: { Piece } = {
		block("Seat", { 0, 1.6, 0.4 }, { 3.6, 1, 3 }, VELVET),
		block("Back", { 0, 4, -1 }, { 3.6, 4.6, 0.8 }, VELVET),
		block("Arm", { -2.1, 2.4, 0.2 }, { 0.6, 0.4, 3.4 }, TRIM, { material = "Metal" }),
		block("Arm", { 2.1, 2.4, 0.2 }, { 0.6, 0.4, 3.4 }, TRIM, { material = "Metal" }),
		block("Leg", { -1.6, 0.55, 0.4 }, { 0.4, 1.1, 2.6 }, INK),
		block("Leg", { 1.6, 0.55, 0.4 }, { 0.4, 1.1, 2.6 }, INK),
		block("Number", { 0, 6.5, -1 }, { 1.6, 0.6, 0.3 }, TRIM, { material = "Metal" }),
		block("Mouth", { 0, 3.2, -0.55 }, { 1.6, 0.9, 0.2 }, INK),
		block("Boo", { 0, 8, -0.6 }, { 3.6, 1.4, 0.1 }, { 26, 7, 12 }, {
			rot = { 0, 0, 6 },
			text = { text = "BOOO!", color = { 255, 77, 109 }, font = "LuckiestGuy" },
		}),
	}
	eyes(l, 4.7, -0.5, 0.8, 0.85)
	brows(l, 5.45, -0.42, 0.8, 0.8, 28)
	Looks.Heckler = l
end

do -- An APPLAUSE sign ringed with bulbs, unlit and sulking.
	local FRAME = { 60, 40, 50 }
	local l: { Piece } = {
		block("Post", { -2.6, 1.8, 0 }, { 0.3, 3.6, 0.3 }, INK),
		block("Post", { 2.6, 1.8, 0 }, { 0.3, 3.6, 0.3 }, INK),
		block("Box", { 0, 4.8, 0 }, { 7, 2.6, 1.2 }, FRAME),
		block("Face", { 0, 4.8, 0.62 }, { 6.2, 1.8, 0.05 }, { 90, 70, 80 }, {
			text = { text = "APPLAUSE", color = { 140, 120, 125 }, font = "LuckiestGuy" },
		}),
	}
	for i = -3, 3 do
		table.insert(
			l,
			ball(
				"Bulb",
				{ i * 1, 6.25, 0.5 },
				0.4,
				{ 255, 246, 168 },
				{ material = if i % 2 == 0 then "Neon" else "SmoothPlastic" }
			)
		)
		table.insert(
			l,
			ball(
				"Bulb",
				{ i * 1, 3.35, 0.5 },
				0.4,
				{ 255, 246, 168 },
				{ material = if i % 2 ~= 0 then "Neon" else "SmoothPlastic" }
			)
		)
	end
	eyes(l, 6.9, 0.1, 0.7, 0.8, 1)
	brows(l, 7.5, 0.2, 0.7, 0.6, -15)
	Looks.ApplauseSign = l
end

do -- A microphone on a stand that screeches.
	local l: { Piece } = {
		post("Base", { 0, 0.15, 0 }, 0.3, 2.6, INK, { material = "Metal" }),
		block("Pole", { 0, 2.5, 0 }, { 0.3, 4.6, 0.3 }, GREY, { material = "Metal" }),
		post("Handle", { 0, 5.6, 0 }, 2, 0.9, { 40, 40, 50 }),
		ball("Grille", { 0, 7.2, 0 }, 2.4, { 200, 204, 214 }, { material = "DiamondPlate" }),
		block("Band", { 0, 6.45, 0 }, { 1.4, 0.3, 1.4 }, { 255, 77, 109 }, { material = "Neon" }),
	}
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			table.insert(
				l,
				block(
					"Screech",
					{ side * (2 + i * 0.7), 7.2 + (if i % 2 == 0 then 0.4 else -0.4), 0 },
					{ 0.9, 0.2, 0.2 },
					{ 255, 77, 109 },
					{
						material = "Neon",
						rot = { 0, 0, side * (if i % 2 == 0 then 45 else -45) },
					}
				)
			)
		end
	end
	eyes(l, 7.4, 1.05, 0.45, 0.6)
	brows(l, 7.95, 1.1, 0.45, 0.5, 25)
	table.insert(l, ball("Mouth", { 0, 6.8, 1.1 }, 0.5, INK))
	Looks.MicFeedback = l
end

do -- A trembling stage curtain, peeking out between its folds.
	local VELVET, GOLD_TRIM = { 170, 20, 50 }, { 255, 204, 64 }
	local l: { Piece } = {
		block("Valance", { 0, 7.6, 0.3 }, { 6.6, 1, 1 }, GOLD_TRIM, { material = "Fabric" }),
		block("Rod", { 0, 8.2, 0 }, { 7, 0.3, 0.3 }, GREY, { material = "Metal" }),
	}
	for i = -3, 3 do
		local deep = if i % 2 == 0 then 0.4 else 0
		table.insert(
			l,
			block("Fold", { i * 0.9, 3.6, deep }, { 0.95, 7.2, 0.8 }, VELVET, { material = "Fabric" })
		)
	end
	table.insert(l, block("Gap", { 0.45, 3.6, 0.6 }, { 0.2, 6.8, 0.2 }, INK))
	eyes(l, 5, 0.9, 0.4, 0.55, 1)
	brows(l, 5.55, 1, 0.4, 0.45, -25)
	Looks.StageFright = l
end

do -- The world 3 boss: giant opera glasses holding a scorecard that never says ten.
	local BRASS, VELVET = { 230, 180, 70 }, { 120, 20, 40 }
	local l: { Piece } = {
		block(
			"Stick",
			{ 4.4, 4.5, -0.4 },
			{ 0.8, 9, 0.8 },
			BRASS,
			{ material = "Metal", rot = { 0, 0, -12 } }
		),
		disc("Barrel", { -2.6, 10, 0 }, 3, 4.6, VELVET),
		disc("Barrel", { 2.6, 10, 0 }, 3, 4.6, VELVET),
		disc("Rim", { -2.6, 10, 1.55 }, 0.4, 5, BRASS, { material = "Metal" }),
		disc("Rim", { 2.6, 10, 1.55 }, 0.4, 5, BRASS, { material = "Metal" }),
		disc(
			"Lens",
			{ -2.6, 10, 1.7 },
			0.2,
			4.2,
			{ 200, 240, 255 },
			{ material = "Glass", transparency = 0.2 }
		),
		disc(
			"Lens",
			{ 2.6, 10, 1.7 },
			0.2,
			4.2,
			{ 200, 240, 255 },
			{ material = "Glass", transparency = 0.2 }
		),
		block("Bridge", { 0, 10.6, 0 }, { 1.6, 1, 1.4 }, BRASS, { material = "Metal" }),
		ball("Pupil", { -2.4, 9.6, 1.9 }, 1.6, INK),
		ball("Pupil", { 2.8, 9.6, 1.9 }, 1.6, INK),
		ball("Glint", { -2, 10.1, 2.4 }, 0.5, WHITE, { material = "Neon" }),
		ball("Glint", { 3.2, 10.1, 2.4 }, 0.5, WHITE, { material = "Neon" }),
		block("Card", { -6.6, 6.6, 0.6 }, { 4, 5, 0.3 }, WHITE, {
			rot = { 0, 15, 8 },
			text = { text = "3", color = { 230, 40, 60 }, font = "LuckiestGuy" },
		}),
		block(
			"CardArm",
			{ -4.6, 7.8, 0 },
			{ 2.6, 0.4, 0.4 },
			BRASS,
			{ material = "Metal", rot = { 0, 0, 20 } }
		),
	}
	brows(l, 13.1, 1.4, 2.6, 2.4, 22)
	Looks.TheCritic = l
end

-- World 4: the Dark Arcade --------------------------------------------------------------------------------

local NAVY = { 48, 56, 112 }
local AMBER = { 255, 160, 50 }
local SCREEN_BLUE = { 90, 190, 255 }

do -- An arcade cabinet stuck on GAME OVER, with a sulky face on the screen.
	local l: { Piece } = {
		block("Cabinet", { 0, 3.4, -0.2 }, { 3.6, 6.8, 2.6 }, NAVY),
		block("Side", { -1.85, 3.4, -0.2 }, { 0.15, 6.9, 2.7 }, AMBER, { material = "Neon" }),
		block("Side", { 1.85, 3.4, -0.2 }, { 0.15, 6.9, 2.7 }, AMBER, { material = "Neon" }),
		block("Deck", { 0, 3, 1.4 }, { 3.6, 0.4, 1.2 }, { 50, 56, 96 }, { rot = { 15, 0, 0 } }),
		block("Stick", { -0.8, 3.5, 1.5 }, { 0.15, 0.8, 0.15 }, GREY, { material = "Metal" }),
		ball("Knob", { -0.8, 3.95, 1.5 }, 0.45, { 230, 50, 70 }),
		ball("Button", { 0.5, 3.3, 1.6 }, 0.35, SCREEN_BLUE, { material = "Neon" }),
		ball("Button", { 1.1, 3.3, 1.6 }, 0.35, AMBER, { material = "Neon" }),
		block("Screen", { 0, 5, 1.12 }, { 3, 2.4, 0.1 }, { 14, 18, 40 }, {
			text = { text = "GAME OVER", color = { 255, 77, 109 }, font = "LuckiestGuy" },
		}),
		block("Marquee", { 0, 7.05, 0.6 }, { 3.6, 1.1, 0.3 }, AMBER, { material = "Neon" }),
	}
	eyes(l, 7.05, 0.85, 0.6, 0.7, -1)
	brows(l, 7.75, 0.9, 0.6, 0.55, -20)
	Looks.GameOverScreen = l
end

do -- A claw machine with a teddy inside it will never let you win.
	local GLASS = { 190, 220, 255 }
	local l: { Piece } = {
		block("Base", { 0, 1.4, 0 }, { 4, 2.8, 3.2 }, NAVY),
		block("Chute", { 1.2, 1.4, 1.62 }, { 1, 1, 0.1 }, INK),
		block("Glass", { 0, 4.6, 0 }, { 3.8, 3.6, 3 }, GLASS, { material = "Glass", transparency = 0.6 }),
		block("Top", { 0, 6.75, 0 }, { 4.2, 0.9, 3.4 }, AMBER, { material = "Neon" }),
		block("Cable", { -0.3, 5.6, 0 }, { 0.1, 1.4, 0.1 }, GREY, { material = "Metal" }),
		block(
			"Claw",
			{ -0.6, 4.8, 0 },
			{ 0.15, 0.8, 0.15 },
			GREY,
			{ material = "Metal", rot = { 0, 0, -25 } }
		),
		block("Claw", { 0, 4.8, 0 }, { 0.15, 0.8, 0.15 }, GREY, { material = "Metal", rot = { 0, 0, 25 } }),
		ball("Prize", { 0.9, 3.3, 0.3 }, 1, { 250, 170, 200 }),
		ball("Prize", { -0.8, 3.2, -0.4 }, 0.9, { 160, 230, 170 }),
		ball("Prize", { 0, 3.2, 0.6 }, 0.8, SCREEN_BLUE),
	}
	eyes(l, 6.75, 1.75, 0.8, 0.75)
	brows(l, 7.35, 1.8, 0.8, 0.6, 22)
	table.insert(l, block("Grin", { 0, 2.2, 1.62 }, { 1.4, 0.3, 0.1 }, AMBER, { material = "Neon" }))
	Looks.ClawGrabber = l
end

do -- A coin door that eats tokens: the slot is its mouth.
	local l: { Piece } = {
		block("Box", { 0, 2.8, 0 }, { 3.8, 5.6, 2.4 }, { 60, 60, 80 }, { material = "Metal" }),
		block("Door", { 0, 2.4, 1.22 }, { 2.8, 3, 0.1 }, GREY, { material = "DiamondPlate" }),
		block("Slot", { 0, 3, 1.3 }, { 1.6, 0.35, 0.1 }, AMBER, { material = "Neon" }),
		block("Lip", { 0, 2.65, 1.32 }, { 1.8, 0.2, 0.15 }, INK),
		block("Return", { 0, 1.3, 1.3 }, { 1.2, 0.7, 0.1 }, INK),
		block("Sign", { 0, 5.9, 0.8 }, { 3.2, 0.8, 0.2 }, { 14, 18, 40 }, {
			text = { text = "OUT OF ORDER", color = AMBER, font = "LuckiestGuy" },
		}),
	}
	for i, x in { -1.6, 1.4, -0.2 } do
		table.insert(
			l,
			disc("Token", { x, 0.5 + i * 0.9, 1.8 }, 0.15, 0.7, { 255, 204, 64 }, { material = "Metal" })
		)
	end
	eyes(l, 4.4, 1.25, 0.65, 0.75)
	brows(l, 5, 1.3, 0.65, 0.6, 18)
	Looks.TokenGobbler = l
end

do -- A dusty high score board, proud of names nobody remembers.
	local DUST = { 120, 124, 140 }
	local l: { Piece } = {
		block("Leg", { -1.6, 1.3, 0 }, { 0.3, 2.6, 0.3 }, INK),
		block("Leg", { 1.6, 1.3, 0 }, { 0.3, 2.6, 0.3 }, INK),
		block("Board", { 0, 5, 0 }, { 4.6, 5, 0.6 }, { 14, 18, 40 }),
		block("Frame", { 0, 5, -0.05 }, { 4.9, 5.3, 0.5 }, DUST),
		block("Header", { 0, 7.1, 0.32 }, { 4, 0.8, 0.05 }, SCREEN_BLUE, {
			material = "Neon",
			text = { text = "HI SCORE", color = NAVY, font = "LuckiestGuy" },
		}),
	}
	for i, row in { "1 AAA 99999", "2 ??? 88888", "3 ??? 77777" } do
		table.insert(
			l,
			block("Row", { 0, 5.4 - (i - 1) * 0.9, 0.32 }, { 4, 0.7, 0.05 }, { 14, 18, 40 }, {
				text = { text = row, color = { 160, 255, 120 }, font = "Code" },
			})
		)
	end
	table.insert(
		l,
		block(
			"Cobweb",
			{ 2, 7.4, 0.35 },
			{ 0.9, 0.9, 0.05 },
			{ 220, 224, 235 },
			{ transparency = 0.5, rot = { 0, 0, 45 } }
		)
	)
	eyes(l, 8.2, 0.3, 0.7, 0.75, 1)
	brows(l, 8.8, 0.35, 0.7, 0.6, -12)
	Looks.OldHighScore = l
end

do -- A joystick and two big buttons on a little control panel, wiggling with nowhere to go.
	local l: { Piece } = {
		block("Panel", { 0, 1.3, 0 }, { 5, 2.6, 2.8 }, NAVY),
		block("Top", { 0, 2.7, 0.2 }, { 5, 0.3, 2.8 }, { 50, 56, 96 }, { rot = { 10, 0, 0 } }),
		block("Trim", { 0, 2.6, 1.42 }, { 5.05, 0.25, 0.1 }, AMBER, { material = "Neon" }),
		block("Shaft", { -1.2, 3.8, 0.2 }, { 0.3, 2, 0.3 }, GREY, { material = "Metal" }),
		ball("Knob", { -1.2, 5.2, 0.2 }, 1.6, { 230, 50, 70 }),
		post("Button", { 0.8, 3, 0.4 }, 0.4, 1, SCREEN_BLUE, { material = "Neon" }),
		post("Button", { 1.9, 3, 0.1 }, 0.4, 1, AMBER, { material = "Neon" }),
	}
	eyes(l, 5.4, 0.85, 0.35, 0.5, 1, -1.2)
	table.insert(l, ball("Mouth", { -1.2, 4.85, 0.95 }, 0.3, INK))
	Looks.ButtonMasher = l
end

do -- The world 4 boss: a giant cabinet holding its own pulled plug, saying goodbye on its screen.
	local l: { Piece } = {
		block("Cabinet", { 0, 6.5, -0.6 }, { 8, 13, 4 }, NAVY),
		block("Side", { -4.1, 6.5, -0.6 }, { 0.3, 13.2, 4.2 }, AMBER, { material = "Neon" }),
		block("Side", { 4.1, 6.5, -0.6 }, { 0.3, 13.2, 4.2 }, AMBER, { material = "Neon" }),
		block("Screen", { 0, 8.6, 1.45 }, { 6.6, 4.6, 0.1 }, { 14, 18, 40 }),
		block("Words", { 0, 7.1, 1.52 }, { 6.2, 1.4, 0.05 }, { 14, 18, 40 }, {
			text = { text = "THANKS FOR PLAYING", color = SCREEN_BLUE, font = "LuckiestGuy" },
		}),
		block("Marquee", { 0, 12.4, 1 }, { 8, 1.6, 0.4 }, AMBER, {
			material = "Neon",
			text = { text = "CLOSING", color = NAVY, font = "LuckiestGuy" },
		}),
		block("Deck", { 0, 5.4, 2.2 }, { 8, 0.6, 2 }, { 50, 56, 96 }, { rot = { 15, 0, 0 } }),
		block("Stick", { -2, 6.1, 2.4 }, { 0.3, 1.4, 0.3 }, GREY, { material = "Metal" }),
		ball("Knob", { -2, 6.9, 2.4 }, 0.9, { 230, 50, 70 }),
		ball("Button", { 1, 5.8, 2.5 }, 0.7, SCREEN_BLUE, { material = "Neon" }),
		ball("Button", { 2.4, 5.8, 2.5 }, 0.7, AMBER, { material = "Neon" }),
		block("CoinDoor", { 0, 2.4, 1.45 }, { 3, 2.6, 0.1 }, GREY, { material = "DiamondPlate" }),
		-- Its own cord, looping out of the side into its hand, the plug held up like it's about to let go.
		block("Arm", { 4.9, 8, 0.6 }, { 0.8, 5, 0.8 }, AMBER, { material = "Neon", rot = { 0, 0, -25 } }),
		block("Cord", { 6.5, 5.4, 0.9 }, { 0.25, 9.6, 0.25 }, INK, { rot = { 0, 0, -3 } }),
		block("Plug", { 6.1, 11, 0.9 }, { 1.3, 1.5, 0.9 }, { 230, 232, 240 }),
		block("Prong", { 5.8, 12.05, 0.9 }, { 0.15, 0.6, 0.3 }, GREY, { material = "Metal" }),
		block("Prong", { 6.4, 12.05, 0.9 }, { 0.15, 0.6, 0.3 }, GREY, { material = "Metal" }),
	}
	eyes(l, 9.4, 1.6, 1.5, 1.4, -1)
	brows(l, 10.45, 1.7, 1.5, 1.3, -18)
	Looks.ClosingTime = l
end

-- World 5: the Library Archive ------------------------------------------------------------------------------

local OXBLOOD = { 120, 36, 52 }
local BRASS = { 240, 200, 120 }
local LAMP_GREEN = { 70, 170, 110 }
local PAPER = { 245, 232, 204 }
local DUST = { 190, 170, 255 }

do -- A green banker's lamp with a sulky face on its shade, going "shhh".
	local l: { Piece } = {
		post("Base", { 0, 0.4, 0 }, 0.8, 3.4, BRASS, { material = "Metal" }),
		post("Stem", { 0, 2.6, -0.4 }, 3.6, 0.4, BRASS, { material = "Metal" }),
		block(
			"Shade",
			{ 0, 5, 0.2 },
			{ 5.4, 2.2, 2.6 },
			LAMP_GREEN,
			{ material = "Glass", transparency = 0.1 }
		),
		block("ShadeTop", { 0, 6.2, 0.2 }, { 4.6, 0.3, 2 }, LAMP_GREEN),
		block("Bulb", { 0, 3.8, 0.2 }, { 4.4, 0.4, 1.6 }, { 255, 236, 170 }, { material = "Neon" }),
		post("Chain", { 2, 3.2, 1.3 }, 1.4, 0.12, BRASS, { material = "Metal" }),
		ball("Pull", { 2, 2.4, 1.3 }, 0.35, BRASS, { material = "Metal" }),
		-- Its mouth is a little round "shh", with a brass finger held up to it.
		ball("Mouth", { 0, 4.45, 1.52 }, 0.45, INK),
		block("Finger", { 0, 4.6, 1.75 }, { 0.3, 1.3, 0.3 }, BRASS, { material = "Metal" }),
	}
	eyes(l, 5.35, 1.5, 1.1, 0.75, 0)
	brows(l, 6, 1.55, 1.1, 0.6, 20)
	Looks.ShushingLamp = l
end

do -- A big rubber stamp on a wooden handle, ink pad face down, OVERDUE on its side.
	local l: { Piece } = {
		block("Pad", { 0, 0.3, 0 }, { 4.2, 0.6, 3.2 }, { 60, 40, 60 }),
		block("Rubber", { 0, 0.75, 0 }, { 3.6, 0.3, 2.6 }, { 235, 80, 90 }),
		block("Mount", { 0, 1.6, 0 }, { 3.8, 1.4, 2.8 }, BRASS, { material = "Metal" }),
		block("Label", { 0, 1.6, 1.42 }, { 3.4, 0.9, 0.05 }, PAPER, {
			text = { text = "OVERDUE", color = { 235, 80, 90 }, font = "LuckiestGuy" },
		}),
		post("Neck", { 0, 3, 0 }, 1.6, 1, { 150, 96, 62 }, { material = "Wood" }),
		ball("Handle", { 0, 5, 0 }, 2.8, { 150, 96, 62 }, { material = "Wood" }),
		ball("Ink", { 1.6, 0.9, 1.3 }, 0.4, { 235, 80, 90 }),
		ball("Ink", { -1.4, 0.9, 1.4 }, 0.3, { 235, 80, 90 }),
	}
	eyes(l, 5.2, 1.3, 0.55, 0.7, 1)
	brows(l, 5.8, 1.3, 0.55, 0.55, 24)
	Looks.DueDateStamp = l
end

do -- An empty book cover flapping like wings. Nothing inside but dust.
	local l: { Piece } = {
		block("Spine", { 0, 4, 0 }, { 0.6, 4.4, 0.6 }, OXBLOOD),
		block("Cover", { -1.9, 4, 0.5 }, { 3.4, 4.4, 0.2 }, OXBLOOD, { rot = { 0, 25, 0 } }),
		block("Cover", { 1.9, 4, 0.5 }, { 3.4, 4.4, 0.2 }, OXBLOOD, { rot = { 0, -25, 0 } }),
		block("Title", { 0, 5.4, 0.35 }, { 0.5, 1.6, 0.05 }, BRASS, { material = "Metal" }),
		block("Flap", { -3.4, 4, 1.25 }, { 0.2, 4.2, 0.8 }, BRASS, { rot = { 0, 25, 0 } }),
		block("Flap", { 3.4, 4, 1.25 }, { 0.2, 4.2, 0.8 }, BRASS, { rot = { 0, -25, 0 } }),
		ball("Dust", { -0.8, 1.2, 0.8 }, 0.6, DUST, { material = "Neon", transparency = 0.5 }),
		ball("Dust", { 0.9, 1.6, 0.5 }, 0.5, DUST, { material = "Neon", transparency = 0.5 }),
		ball("Dust", { 0.1, 0.7, 1.2 }, 0.4, DUST, { material = "Neon", transparency = 0.5 }),
	}
	eyes(l, 4.4, 0.75, 0.9, 0.8, -1)
	brows(l, 5.1, 0.8, 0.9, 0.6, -15)
	Looks.DustJacket = l
end

do -- A wooden card catalog on stubby legs. One drawer hangs open like a tongue.
	local WOOD = { 150, 96, 62 }
	local l: { Piece } = {
		block("Leg", { -1.8, 0.6, -0.8 }, { 0.4, 1.2, 0.4 }, INK),
		block("Leg", { 1.8, 0.6, -0.8 }, { 0.4, 1.2, 0.4 }, INK),
		block("Leg", { -1.8, 0.6, 0.8 }, { 0.4, 1.2, 0.4 }, INK),
		block("Leg", { 1.8, 0.6, 0.8 }, { 0.4, 1.2, 0.4 }, INK),
		block("Chest", { 0, 4, 0 }, { 4.6, 5.6, 2.4 }, WOOD, { material = "Wood" }),
		block("Top", { 0, 6.9, 0 }, { 4.9, 0.3, 2.7 }, { 110, 70, 46 }, { material = "Wood" }),
	}
	for row = 0, 2 do
		for col = -1, 1 do
			local open = row == 0 and col == 0
			table.insert(
				l,
				block(
					if open then "OpenDrawer" else "Drawer",
					{ col * 1.45, 2 + row * 1.1, if open then 1.6 else 1.22 },
					{ 1.3, 0.9, if open then 1 else 0.1 },
					if open then PAPER else { 176, 120, 80 },
					{ material = "Wood" }
				)
			)
			table.insert(l, block("Knob", { col * 1.45, 2 + row * 1.1, 1.32 }, { 0.3, 0.15, 0.15 }, BRASS))
		end
	end
	table.insert(l, block("Card", { 0, 2.35, 1.7 }, { 1, 0.7, 0.05 }, WHITE, { rot = { -15, 0, 0 } }))
	eyes(l, 5.7, 1.3, 0.9, 0.9, 1)
	brows(l, 6.4, 1.35, 0.9, 0.7, 14)
	Looks.CardCatalog = l
end

do -- A squeaky library cart piled with books it's taking away for good.
	local l: { Piece } = {
		ball("Wheel", { -1.8, 0.5, -1 }, 1, INK),
		ball("Wheel", { 1.8, 0.5, -1 }, 1, INK),
		ball("Wheel", { -1.8, 0.5, 1 }, 1, INK),
		ball("Wheel", { 1.8, 0.5, 1 }, 1, INK),
		block("Shelf", { 0, 1.3, 0 }, { 4.8, 0.3, 2.6 }, GREY, { material = "Metal" }),
		block("Shelf", { 0, 3.5, 0 }, { 4.8, 0.3, 2.6 }, GREY, { material = "Metal" }),
		block("Post", { -2.3, 2.6, 0 }, { 0.25, 2.8, 2.6 }, GREY, { material = "Metal" }),
		block("Post", { 2.3, 2.6, 0 }, { 0.25, 2.8, 2.6 }, GREY, { material = "Metal" }),
		block("Handle", { 2.9, 4.3, 0 }, { 0.2, 0.2, 2.4 }, BRASS, { material = "Metal" }),
		block("Sign", { 0, 2.4, 1.35 }, { 3.6, 0.8, 0.05 }, PAPER, {
			text = { text = "ARCHIVE", color = OXBLOOD, font = "LuckiestGuy" },
		}),
	}
	for i, c in { OXBLOOD, LAMP_GREEN, DUST, BRASS, { 90, 130, 200 } } do
		table.insert(l, block("Book", { -2.4 + i * 0.8, 4.5, -0.2 }, { 0.6, 1.7, 2 }, c))
	end
	eyes(l, 1.7, 1.45, 1, 0.65, 0)
	brows(l, 2.25, 1.45, 1, 0.5, -14)
	Looks.SortingCart = l
end

do -- The world 5 boss: a giant book locked shut, its ribbon bookmark held to its lips. "Shhh."
	local l: { Piece } = {
		block("Pages", { 0, 7, 0 }, { 11, 13.6, 3.6 }, PAPER),
		block("Cover", { 0, 7, 1.9 }, { 11.6, 14, 0.4 }, OXBLOOD),
		block("Cover", { 0, 7, -1.9 }, { 11.6, 14, 0.4 }, OXBLOOD),
		block("Spine", { -5.9, 7, 0 }, { 0.6, 14, 4.2 }, { 90, 24, 38 }),
		block("Corner", { 5.4, 13.6, 2.15 }, { 1, 1, 0.1 }, BRASS, { material = "Metal" }),
		block("Corner", { 5.4, 0.4, 2.15 }, { 1, 1, 0.1 }, BRASS, { material = "Metal" }),
		block("Title", { 0, 11.6, 2.15 }, { 8, 1.4, 0.05 }, OXBLOOD, {
			text = { text = "THE END", color = BRASS, font = "LuckiestGuy" },
		}),
		-- The clasp locks the book shut across its front.
		block("Clasp", { 4.6, 7, 2.2 }, { 3.4, 1.8, 0.3 }, BRASS, { material = "Metal" }),
		block("Lock", { 4.6, 7, 2.45 }, { 1.2, 1.4, 0.3 }, { 200, 160, 80 }, { material = "Metal" }),
		block("Keyhole", { 4.6, 6.9, 2.62 }, { 0.3, 0.6, 0.05 }, INK),
		-- The ribbon bookmark hangs out of the top and curls round to its lips like a finger.
		block("Ribbon", { -2, 14.6, 0 }, { 0.8, 2, 0.1 }, { 235, 80, 90 }, { material = "Fabric" }),
		block("Ribbon", { -0.4, 6.4, 2.25 }, { 0.8, 3.6, 0.1 }, { 235, 80, 90 }, { material = "Fabric" }),
		ball("Mouth", { -0.4, 6.6, 2.15 }, 0.9, INK),
		ball("Dust", { -4, 1.2, 3 }, 0.8, DUST, { material = "Neon", transparency = 0.5 }),
		ball("Dust", { 3, 15.2, 1.2 }, 0.6, DUST, { material = "Neon", transparency = 0.5 }),
	}
	eyes(l, 9.2, 2.2, 1.9, 1.5, 0)
	brows(l, 10.4, 2.25, 1.9, 1.3, -16)
	Looks.TheBigHush = l
end

-- World 6: the Still Lake ----------------------------------------------------------------------------------

local LAKE = { 70, 130, 146 }
local LAKE_LIGHT = { 150, 220, 230 }
local LANTERN = { 255, 170, 80 }
local PIER_WOOD = { 120, 96, 80 }
local NOODLE = { 250, 230, 170 }
local DUCK = { 255, 214, 80 }

do -- A splash frozen halfway up: a crown of water round a tall column, one drop stuck in the air.
	local glass = { material = "Glass", transparency = 0.2 }
	local l: { Piece } = {
		post("Pool", { 0, 0.2, 0 }, 0.4, 6, LAKE, glass),
		post("Ring", { 0, 0.6, 0 }, 0.6, 4.4, LAKE_LIGHT, { material = "Glass", transparency = 0.3 }),
		block(
			"Crest",
			{ 0, 3, 0 },
			{ 2.2, 4.4, 1.6 },
			LAKE_LIGHT,
			{ material = "Glass", transparency = 0.1 }
		),
		ball("Drop", { 0, 6, 0 }, 0.8, LAKE_LIGHT, { material = "Neon", transparency = 0.3 }),
	}
	for i = 0, 7 do
		local a = i * math.pi / 4
		table.insert(
			l,
			block(
				"Crown",
				{ 2.1 * math.cos(a), 1.5, 2.1 * math.sin(a) },
				{ 0.5, 1.8, 0.5 },
				LAKE_LIGHT,
				{ material = "Glass", transparency = 0.25, rot = { 0, -math.deg(a), 15 } }
			)
		)
	end
	eyes(l, 3.7, 0.85, 0.5, 0.6, 0)
	brows(l, 4.25, 0.9, 0.5, 0.5, 0)
	Looks.FlatRipple = l
end

do -- A round paper lantern that never got lit, hanging from its string and sulking. A tiny ember waits inside.
	local l: { Piece } = {
		block("String", { 0, 7, 0 }, { 0.1, 1.4, 0.1 }, INK),
		block("Cap", { 0, 6.2, 0 }, { 1.8, 0.4, 1.8 }, { 210, 60, 50 }),
		ball("Lantern", { 0, 4, 0 }, 4.4, PAPER, { material = "Fabric", transparency = 0.05 }),
		post("Rib", { 0, 4, 0 }, 0.12, 4.45, { 210, 60, 50 }),
		post("Rib", { 0, 5, 0 }, 0.12, 3.95, { 210, 60, 50 }),
		post("Rib", { 0, 3, 0 }, 0.12, 3.95, { 210, 60, 50 }),
		block("Bottom", { 0, 1.75, 0 }, { 1.6, 0.3, 1.6 }, { 210, 60, 50 }),
		block("Tassel", { 0, 0.9, 0 }, { 0.3, 1.4, 0.3 }, { 210, 60, 50 }, { material = "Fabric" }),
		ball("Glow", { 0, 2.6, 1.6 }, 0.5, LANTERN, { material = "Neon" }),
		block("Mouth", { 0, 3.5, 2.15 }, { 0.8, 0.15, 0.1 }, INK, { rot = { 0, 0, 0 } }),
	}
	eyes(l, 4.4, 2.05, 0.8, 0.8, -1)
	brows(l, 5.1, 2.1, 0.8, 0.6, -20)
	Looks.UnlitLantern = l
end

do -- A barnacled pier post with a NO SWIMMING sign for a face, and a gull who won't leave.
	local l: { Piece } = {
		post("Post", { 0, 3.5, 0 }, 7, 2.2, PIER_WOOD, { material = "Wood" }),
		post("Cap", { 0, 7.05, 0 }, 0.1, 2.3, { 90, 70, 60 }),
		post("Rope", { 0, 2, 0 }, 0.6, 2.5, { 210, 190, 150 }, { material = "Fabric" }),
		ball("Barnacle", { 0.8, 0.7, 0.8 }, 0.45, { 200, 210, 214 }),
		ball("Barnacle", { -0.9, 1.1, 0.6 }, 0.35, { 200, 210, 214 }),
		ball("Barnacle", { 0.4, 0.4, 1 }, 0.3, LAKE_LIGHT),
		block("Sign", { 0, 4.4, 1.2 }, { 3.4, 1.6, 0.1 }, { 222, 230, 236 }, {
			text = { text = "NO SWIMMING", color = { 70, 90, 110 }, font = "LuckiestGuy" },
		}),
		ball("Gull", { 0.3, 7.6, 0 }, 1, WHITE),
		block("Gull", { 0.3, 7.6, 0.6 }, { 0.3, 0.2, 0.5 }, GOLD),
	}
	eyes(l, 5.9, 1.1, 0.5, 0.6, 0)
	brows(l, 6.4, 1.15, 0.5, 0.5, 22)
	Looks.PierPost = l
end

do -- A duck floatie nobody blew up: a floppy ring, a droopy head, little puffs of air as it wheezes.
	local l: { Piece } = {
		post("Ring", { 0, 0.45, 0 }, 0.8, 5, DUCK, { material = "SmoothPlastic" }),
		post("Hole", { 0, 0.5, -0.3 }, 0.84, 2.2, { 40, 70, 80 }),
		block("Neck", { 0, 1.4, 1.6 }, { 0.9, 1.6, 0.8 }, DUCK, { rot = { 20, 0, 0 } }),
		ball("Head", { 0, 2.5, 1.9 }, 2, DUCK),
		block("Beak", { 0, 2.2, 2.95 }, { 0.9, 0.3, 0.7 }, LANTERN, { rot = { 15, 0, 0 } }),
		block("Patch", { 1.6, 0.6, 1.6 }, { 0.8, 0.5, 0.1 }, { 200, 200, 190 }, { rot = { 0, 45, 0 } }),
		ball("Air", { 0.7, 2.4, 3.6 }, 0.4, WHITE, { transparency = 0.4 }),
		ball("Air", { 1.2, 2.8, 4 }, 0.3, WHITE, { transparency = 0.5 }),
	}
	eyes(l, 2.85, 2.75, 0.45, 0.5, 0)
	brows(l, 3.25, 2.75, 0.45, 0.4, -18)
	Looks.DeflatedFloatie = l
end

do -- A bowl of Mrs. Lim's noodles, tangled into a knot and gone cold, chopsticks stuck in the top.
	local l: { Piece } = {
		post("Bowl", { 0, 1.2, 0 }, 2.4, 5, { 245, 238, 222 }),
		post("Band", { 0, 1.8, 0 }, 0.4, 5.05, { 210, 60, 50 }),
		post("Broth", { 0, 2.42, 0 }, 0.05, 4.4, { 190, 200, 200 }),
		block("Chopstick", { 0.8, 4.6, -0.4 }, { 0.15, 4, 0.15 }, PIER_WOOD, { rot = { 0, 0, -12 } }),
		block("Chopstick", { 1.2, 4.6, -0.4 }, { 0.15, 4, 0.15 }, PIER_WOOD, { rot = { 0, 0, -18 } }),
		ball("Frost", { -1.6, 2.7, 1 }, 0.4, LAKE_LIGHT, { material = "Neon", transparency = 0.3 }),
		ball("Frost", { 1.5, 2.6, 1.3 }, 0.3, LAKE_LIGHT, { material = "Neon", transparency = 0.3 }),
	}
	for i = 0, 7 do
		table.insert(
			l,
			block(
				"Noodle",
				{ math.cos(i * 1.3) * 1.1, 3 + (i % 4) * 0.35, math.sin(i * 1.3) * 0.9 },
				{ 3, 0.22, 0.22 },
				NOODLE,
				{ rot = { (i * 37) % 60 - 30, i * 47, (i * 29) % 50 - 25 } }
			)
		)
	end
	eyes(l, 1.3, 2.5, 0.9, 0.8, 0)
	brows(l, 2, 2.55, 0.9, 0.6, 14)
	Looks.ColdNoodleKnot = l
end

do -- The world 6 boss: a dark Ferris wheel standing in still water, every car empty, CLOSED FOR CALM.
	local DARKSTEEL = { 60, 76, 86 }
	local CX, CY, R = 0, 9, 6.2
	local l: { Piece } = {
		post("Water", { 0, 0.15, 0 }, 0.3, 16, LAKE, { material = "Glass", transparency = 0.25 }),
		block(
			"Leg",
			{ -2.6, 4.6, -0.9 },
			{ 0.6, 9.6, 0.6 },
			DARKSTEEL,
			{ material = "Metal", rot = { 0, 0, -16 } }
		),
		block(
			"Leg",
			{ 2.6, 4.6, -0.9 },
			{ 0.6, 9.6, 0.6 },
			DARKSTEEL,
			{ material = "Metal", rot = { 0, 0, 16 } }
		),
		block(
			"Leg",
			{ -2.6, 4.6, 0.9 },
			{ 0.6, 9.6, 0.6 },
			DARKSTEEL,
			{ material = "Metal", rot = { 0, 0, -16 } }
		),
		block(
			"Leg",
			{ 2.6, 4.6, 0.9 },
			{ 0.6, 9.6, 0.6 },
			DARKSTEEL,
			{ material = "Metal", rot = { 0, 0, 16 } }
		),
		disc("Hub", { CX, CY, 0.4 }, 0.6, 3.6, DARKSTEEL, { material = "Metal" }),
		block("Sign", { CX, CY - 0.6, 0.75 }, { 3.4, 1, 0.1 }, { 222, 230, 236 }, {
			text = { text = "CLOSED FOR CALM", color = { 70, 90, 110 }, font = "LuckiestGuy" },
		}),
	}
	for i = 0, 15 do
		local a = 2 * math.pi * i / 16
		table.insert(
			l,
			block(
				"Rim",
				{ CX + R * math.cos(a), CY + R * math.sin(a), 0 },
				{ 2 * R * math.sin(math.pi / 16) + 0.05, 0.35, 0.35 },
				DARKSTEEL,
				{ material = "Metal", rot = { 0, 0, math.deg(a) + 90 } }
			)
		)
		if i % 2 == 0 then
			table.insert(
				l,
				ball(
					"Bulb",
					{ CX + R * math.cos(a), CY + R * math.sin(a), 0.3 },
					0.45,
					if i == 0 then LANTERN else { 120, 130, 136 },
					{ material = "Neon" }
				)
			)
		end
	end
	for i = 0, 3 do
		table.insert(
			l,
			block(
				"Spoke",
				{ CX, CY, -0.1 },
				{ 2 * R, 0.2, 0.2 },
				DARKSTEEL,
				{ material = "Metal", rot = { 0, 0, i * 45 } }
			)
		)
	end
	for i = 0, 7 do
		local a = 2 * math.pi * i / 8 + math.pi / 8
		table.insert(
			l,
			block(
				"Car",
				{ CX + R * math.cos(a), CY + R * math.sin(a) - 0.9, 0.2 },
				{ 1.5, 1.2, 1.2 },
				if i % 3 == 0 then { 210, 60, 50 } else LAKE,
				{ material = "SmoothPlastic" }
			)
		)
	end
	eyes(l, CY + 0.8, 0.85, 0.75, 0.9, 0)
	brows(l, CY + 1.55, 0.9, 0.75, 0.75, -16)
	Looks.LastLakeday = l
end

-- World 7: the Blank Canvas ------------------------------------------------------------------------------

local OFFICE_GREY = { 150, 152, 160 }
local OFFICE_DARK = { 90, 92, 100 }
local CANVAS = { 236, 234, 226 }
local SPLASH = { 70, 220, 200 }
local FRAME_GOLD = { 240, 200, 90 }
local STAMP_RED = { 235, 80, 90 }
local NOTE_YELLOW = { 255, 230, 110 }

do -- A paint roller standing on its handle, its roller soaked in sensible grey, one teal drip it missed.
	local l: { Piece } = {
		post("Handle", { 0, 1.6, 0 }, 3.2, 0.5, OFFICE_DARK, { material = "SmoothPlastic" }),
		block("Arm", { 0, 3.3, 0 }, { 0.3, 0.4, 0.3 }, { 200, 204, 210 }, { material = "Metal" }),
		block("Bar", { 0, 3.5, 0 }, { 4.6, 0.25, 0.25 }, { 200, 204, 210 }, { material = "Metal" }),
		block(
			"Roller",
			{ 0, 4.8, 0 },
			{ 5.2, 2.6, 2.6 },
			OFFICE_GREY,
			{ material = "Fabric", shape = "Cylinder" }
		),
		block("Stripe", { 0, 3.5, 1.25 }, { 5.2, 0.4, 0.1 }, OFFICE_DARK),
		block("Drip", { 1.6, 3.2, 1.25 }, { 0.35, 0.9, 0.12 }, SPLASH, { material = "Neon" }),
		post("Tray", { 0, 0.15, 0 }, 0.3, 4.4, OFFICE_DARK, { material = "Metal" }),
	}
	eyes(l, 5, 1.3, 0.9, 0.8, 0)
	brows(l, 5.65, 1.35, 0.9, 0.6, 8)
	Looks.GreyRoller = l
end

do -- A folded permission slip standing up like a tent, a red NOT APPROVED stamp across its front.
	local l: { Piece } = {
		block("Flap", { 0, 2.6, 0.7 }, { 4.2, 5, 0.12 }, CANVAS, { rot = { -14, 0, 0 } }),
		block("Back", { 0, 2.6, -0.7 }, { 4.2, 5, 0.12 }, CANVAS, { rot = { 14, 0, 0 } }),
		block("Line", { 0, 2.4, 1.32 }, { 3.2, 0.08, 0.05 }, OFFICE_GREY, { rot = { -14, 0, 0 } }),
		block("Line", { 0, 1.9, 1.45 }, { 3.2, 0.08, 0.05 }, OFFICE_GREY, { rot = { -14, 0, 0 } }),
		block("Line", { 0, 1.4, 1.57 }, { 2.4, 0.08, 0.05 }, OFFICE_GREY, { rot = { -14, 0, 0 } }),
		block("Stamp", { 0.4, 1.4, 1.7 }, { 3.4, 0.8, 0.08 }, STAMP_RED, {
			rot = { -14, 0, 12 },
			text = { text = "NOT APPROVED", color = CANVAS, font = "LuckiestGuy" },
		}),
		block("Clip", { -1.5, 5.1, 0 }, { 0.5, 0.9, 1.6 }, { 200, 204, 210 }, { material = "Metal" }),
	}
	eyes(l, 3.7, 1.25, 0.75, 0.7, 0)
	brows(l, 4.3, 1.15, 0.75, 0.55, 20)
	Looks.PermissionSlip = l
end

do -- A buzzing cloud of sticky notes round a fat yellow one with a face. Every note says TO DO.
	local l: { Piece } = {
		block("Body", { 0, 3.6, 0 }, { 3.2, 3.2, 0.3 }, NOTE_YELLOW),
		block("Label", { 0, 2.6, 0.17 }, { 2.4, 0.7, 0.05 }, NOTE_YELLOW, {
			text = { text = "TO DO", color = INK, font = "LuckiestGuy" },
		}),
		block("Curl", { 1.3, 2.2, 0.25 }, { 0.8, 0.5, 0.1 }, { 235, 210, 90 }, { rot = { 30, 0, 45 } }),
	}
	local colors = { NOTE_YELLOW, { 255, 150, 190 }, { 140, 220, 255 }, { 180, 240, 140 } }
	for i = 0, 9 do
		local a = i * 2 * math.pi / 10
		local r = 2.6 + (i % 3) * 0.45
		table.insert(
			l,
			block(
				"Note",
				{ r * math.cos(a), 3.6 + r * 0.8 * math.sin(a), -0.4 + (i % 2) * 0.6 },
				{ 1.1, 1.1, 0.08 },
				colors[i % 4 + 1],
				{ rot = { 0, (i * 23) % 40 - 20, (i * 37) % 50 - 25 } }
			)
		)
	end
	eyes(l, 4.1, 0.25, 0.7, 0.75, 0)
	brows(l, 4.7, 0.3, 0.7, 0.55, 14)
	Looks.StickyNoteSwarm = l
end

do -- An old paintbrush left in the jar too long: stiff grey bristles, a cracked handle, flakes of paint.
	local l: { Piece } = {
		post("Jar", { 0, 1, 0 }, 2, 2.6, { 200, 220, 220 }, { material = "Glass", transparency = 0.4 }),
		post("Water", { 0, 0.8, 0 }, 1.4, 2.4, { 130, 136, 140 }, { material = "Glass", transparency = 0.3 }),
		post("Handle", { 0, 4, 0 }, 4.4, 0.6, { 170, 110, 70 }, { material = "Wood" }),
		block("Crack", { 0.31, 4.6, 0 }, { 0.05, 1.4, 0.2 }, INK, { rot = { 0, 0, 12 } }),
		post("Ferrule", { 0, 6.5, 0 }, 0.8, 1, { 200, 204, 210 }, { material = "Metal" }),
		block("Bristles", { 0, 7.8, 0 }, { 1.6, 2, 0.9 }, OFFICE_GREY, { material = "Fabric" }),
		block("Tip", { 0, 8.85, 0 }, { 0.9, 0.3, 0.6 }, SPLASH, { material = "Neon" }),
		block("Flake", { -1, 6.2, 0.3 }, { 0.3, 0.3, 0.05 }, OFFICE_GREY, { rot = { 0, 0, 30 } }),
		block("Flake", { 1.1, 7, 0.2 }, { 0.25, 0.25, 0.05 }, SPLASH, { rot = { 0, 0, -20 } }),
	}
	eyes(l, 5.2, 0.4, 0.45, 0.55, 0)
	brows(l, 5.65, 0.4, 0.45, 0.45, 24)
	Looks.DriedBrush = l
end

do -- A fancy gold frame with nothing in it, standing on its little easel, sparkling smugly.
	local l: { Piece } = {
		block(
			"Leg",
			{ -1.6, 2, 0.4 },
			{ 0.3, 4.2, 0.3 },
			{ 170, 110, 70 },
			{ material = "Wood", rot = { -8, 0, -10 } }
		),
		block(
			"Leg",
			{ 1.6, 2, 0.4 },
			{ 0.3, 4.2, 0.3 },
			{ 170, 110, 70 },
			{ material = "Wood", rot = { -8, 0, 10 } }
		),
		block(
			"Leg",
			{ 0, 2, -0.8 },
			{ 0.3, 4.2, 0.3 },
			{ 170, 110, 70 },
			{ material = "Wood", rot = { 14, 0, 0 } }
		),
		block("Frame", { 0, 6.9, 0 }, { 5, 0.6, 0.5 }, FRAME_GOLD, { material = "Metal" }),
		block("Frame", { 0, 3.3, 0 }, { 5, 0.6, 0.5 }, FRAME_GOLD, { material = "Metal" }),
		block("Frame", { -2.2, 5.1, 0 }, { 0.6, 3.6, 0.5 }, FRAME_GOLD, { material = "Metal" }),
		block("Frame", { 2.2, 5.1, 0 }, { 0.6, 3.6, 0.5 }, FRAME_GOLD, { material = "Metal" }),
		block("Inside", { 0, 5.1, -0.1 }, { 3.8, 3, 0.1 }, { 60, 62, 70 }),
		block("Plate", { 0, 3.3, 0.28 }, { 1.6, 0.35, 0.05 }, { 255, 236, 170 }, {
			text = { text = "UNTITLED", color = INK, font = "LuckiestGuy" },
		}),
		ball("Sparkle", { 2.5, 7.3, 0.3 }, 0.4, WHITE, { material = "Neon" }),
		ball("Sparkle", { -2.5, 3, 0.3 }, 0.3, WHITE, { material = "Neon" }),
	}
	eyes(l, 7.6, 0.4, 0.8, 0.7, 0)
	brows(l, 8.2, 0.4, 0.8, 0.55, -6)
	Looks.EmptyFrame = l
end

do -- The world 7 boss: a giant tidy desk with a desk lamp for a head, IN and OUT trays for hands, and a
	-- sketchbook locked in the drawer with a teal corner sticking out.
	local DESK = { 110, 112, 122 }
	local l: { Piece } = {
		block("Top", { 0, 4.2, 0 }, { 11, 0.5, 5 }, DESK, { material = "SmoothPlastic" }),
		block("Pedestal", { -4, 2, 0 }, { 2.8, 4, 4.6 }, OFFICE_DARK),
		block("Pedestal", { 4, 2, 0 }, { 2.8, 4, 4.6 }, OFFICE_DARK),
		block("Drawer", { 0, 3.3, 2.3 }, { 4.4, 1.2, 0.2 }, OFFICE_GREY),
		block("Lock", { 0, 3.3, 2.45 }, { 0.5, 0.5, 0.1 }, FRAME_GOLD, { material = "Metal" }),
		block("Sketchbook", { 1.6, 3.65, 2.45 }, { 0.8, 0.25, 0.1 }, SPLASH, { material = "Neon" }),
		block("Plate", { -4, 2.6, 2.35 }, { 2.4, 0.7, 0.1 }, { 222, 230, 236 }, {
			text = { text = "OFFICE HOURS", color = { 70, 90, 110 }, font = "LuckiestGuy" },
		}),
		-- the lamp head
		post("Base", { 0, 4.6, -0.6 }, 0.3, 2, OFFICE_DARK, { material = "Metal" }),
		block("Neck", { 0, 6.4, -0.6 }, { 0.35, 3.4, 0.35 }, OFFICE_DARK, { material = "Metal" }),
		block(
			"Shade",
			{ 0, 9, 0 },
			{ 4.4, 2.6, 3.2 },
			{ 70, 140, 120 },
			{ material = "Metal", rot = { 12, 0, 0 } }
		),
		ball("Bulb", { 0, 7.7, 1 }, 1.1, { 255, 244, 200 }, { material = "Neon" }),
		-- the IN and OUT trays for hands, papers stacked high
		block("Tray", { -6.6, 5.2, 1 }, { 2.4, 0.4, 2 }, { 200, 204, 210 }, {
			material = "Metal",
			text = { text = "IN", color = INK, font = "LuckiestGuy" },
		}),
		block("Tray", { 6.6, 5.2, 1 }, { 2.4, 0.4, 2 }, { 200, 204, 210 }, {
			material = "Metal",
			text = { text = "OUT", color = INK, font = "LuckiestGuy" },
		}),
		block("Paper", { -6.6, 6, 1 }, { 2, 1.2, 1.6 }, CANVAS),
		block("Paper", { 6.6, 5.6, 1 }, { 2, 0.4, 1.6 }, CANVAS),
		block("Stamp", { 3, 4.9, 1 }, { 0.8, 0.9, 0.8 }, STAMP_RED),
	}
	eyes(l, 9, 1.75, 1, 0.9, 0)
	brows(l, 9.75, 1.8, 1, 0.75, 14)
	Looks.OfficeHours = l
end

-- World 8: the Silent City ------------------------------------------------------------------------------

local CITY_GREY = { 160, 164, 172 }
local CITY_DARK = { 92, 96, 106 }
local DRAFT_PAPER = { 232, 234, 236 }
local PENCIL = { 120, 124, 134 }
local PENCIL_YELLOW = { 250, 210, 80 }
local CALM_BLUE = { 190, 210, 225 }

do -- A chunky TV remote standing on its end, one giant MUTE button where its face should be.
	local l: { Piece } = {
		block("Body", { 0, 3.6, 0 }, { 3.2, 7.2, 1.4 }, CITY_DARK, { material = "SmoothPlastic" }),
		block("Top", { 0, 7.3, 0 }, { 2.6, 0.4, 1.2 }, { 70, 72, 80 }),
		ball("Light", { 0, 7.3, 0.55 }, 0.4, { 255, 80, 90 }, { material = "Neon" }),
		disc("Button", { 0, 3.2, 0.8 }, 0.35, 2.4, { 235, 80, 90 }),
		block("Label", { 0, 3.2, 1.0 }, { 1.8, 0.6, 0.05 }, { 235, 80, 90 }, {
			text = { text = "MUTE", color = WHITE, font = "LuckiestGuy" },
		}),
		block("Key", { -0.8, 1.3, 0.75 }, { 0.6, 0.4, 0.1 }, CITY_GREY),
		block("Key", { 0, 1.3, 0.75 }, { 0.6, 0.4, 0.1 }, CITY_GREY),
		block("Key", { 0.8, 1.3, 0.75 }, { 0.6, 0.4, 0.1 }, CITY_GREY),
	}
	eyes(l, 5.6, 0.8, 0.75, 0.8, 0)
	brows(l, 6.25, 0.85, 0.75, 0.6, 10)
	Looks.MuteButton = l
end

do -- A walking can of Calm: grey and blue label, little legs, a pull tab it keeps flicking. No fizz.
	local l: { Piece } = {
		block("Leg", { -0.7, 0.8, 0 }, { 0.5, 1.6, 0.5 }, CITY_DARK),
		block("Leg", { 0.7, 0.8, 0 }, { 0.5, 1.6, 0.5 }, CITY_DARK),
		post("Can", { 0, 4.1, 0 }, 5, 3.4, CITY_GREY, { material = "Metal" }),
		post("Label", { 0, 4.1, 0 }, 2.6, 3.5, CALM_BLUE),
		block("Word", { 0, 3.6, 1.75 }, { 2.4, 0.7, 0.05 }, CALM_BLUE, {
			text = { text = "CALM", color = CITY_DARK, font = "LuckiestGuy" },
		}),
		post("Lid", { 0, 6.7, 0 }, 0.2, 3, { 200, 204, 210 }, { material = "Metal" }),
		block("Tab", { 0.4, 6.95, 0.3 }, { 1, 0.1, 0.6 }, { 200, 204, 210 }, { material = "Metal" }),
		ball("Bubble", { -0.9, 7.6, 0.2 }, 0.35, DRAFT_PAPER, { transparency = 0.5 }),
	}
	eyes(l, 5, 1.6, 0.7, 0.75, 0)
	brows(l, 5.6, 1.65, 0.7, 0.55, -8)
	Looks.GreyCan = l
end

do -- A tidy little grey house on a porch, shuffling around. Windows for eyes, and no door anywhere.
	local l: { Piece } = {
		block("Porch", { 0, 0.3, 0.4 }, { 6, 0.6, 5 }, CITY_DARK),
		block("Walls", { 0, 3.3, 0 }, { 5, 5.4, 4 }, CITY_GREY, { material = "SmoothPlastic" }),
		block("Roof", { -1.35, 7, 0 }, { 3.4, 0.5, 4.6 }, CITY_DARK, { rot = { 0, 0, 38 } }),
		block("Roof", { 1.35, 7, 0 }, { 3.4, 0.5, 4.6 }, CITY_DARK, { rot = { 0, 0, -38 } }),
		block("Chimney", { 1.6, 8, -0.8 }, { 0.8, 1.6, 0.8 }, CITY_DARK),
		block("WhereTheDoorWas", { 0, 1.9, 2.02 }, { 1.6, 2.6, 0.05 }, { 176, 180, 188 }),
		block("Mat", { 0, 0.62, 2.4 }, { 1.8, 0.05, 0.9 }, DRAFT_PAPER, {
			text = { text = "GO AWAY", color = CITY_DARK, font = "LuckiestGuy" },
		}),
	}
	eyes(l, 4.6, 2.05, 1.3, 1.1, 0)
	brows(l, 5.5, 2.1, 1.3, 0.9, 12)
	Looks.DoorlessHouse = l
end

do -- A long, ruler-straight pencil line hovering across the room, the pencil that drew it at one end.
	local l: { Piece } = {
		block("Line", { 0, 3.2, 0 }, { 7.2, 0.35, 0.35 }, PENCIL, { material = "SmoothPlastic" }),
		block("Shadow", { 0, 0.05, 0 }, { 7.2, 0.05, 0.6 }, { 60, 62, 70 }, { transparency = 0.5 }),
		block("Ruler", { 0, 2.55, -0.3 }, { 7.4, 0.2, 0.9 }, { 220, 200, 150 }, { material = "Wood" }),
		post("Pencil", { 3.1, 4.6, 0 }, 3.2, 0.9, PENCIL_YELLOW, { material = "Wood" }),
		block("Tip", { 3.1, 2.85, 0 }, { 0.5, 0.5, 0.5 }, { 230, 200, 160 }, { rot = { 0, 45, 0 } }),
		post("Eraser", { 3.1, 6.4, 0 }, 0.5, 0.9, { 255, 150, 170 }),
	}
	for i = 0, 4 do
		table.insert(l, block("Tick", { -3 + i * 1.5, 2.7, 0.2 }, { 0.08, 0.15, 0.5 }, INK))
	end
	eyes(l, 3.9, 0.35, 0.7, 0.75, 0, -1.2)
	brows(l, 4.5, 0.4, 0.7, 0.55, 16)
	Looks.PencilLine = l
end

do -- A round ceiling speaker on a pole, playing the same calm loop. Little grey notes float off it.
	local l: { Piece } = {
		post("Stand", { 0, 0.2, 0 }, 0.4, 3, CITY_DARK, { material = "Metal" }),
		post("Pole", { 0, 2.6, 0 }, 4.4, 0.4, CITY_DARK, { material = "Metal" }),
		disc("Box", { 0, 6, 0 }, 1.2, 4.6, CITY_GREY),
		disc("Grille", { 0, 6, 0.62 }, 0.1, 4, { 200, 204, 210 }, { material = "Metal" }),
		block("Note", { 2.6, 8.4, 0.3 }, { 0.5, 0.7, 0.1 }, DRAFT_PAPER),
		block("Note", { -2.4, 7.8, 0.2 }, { 0.4, 0.6, 0.1 }, DRAFT_PAPER),
		block("Note", { 1.4, 9.2, 0.1 }, { 0.45, 0.65, 0.1 }, CALM_BLUE),
	}
	eyes(l, 6.6, 0.8, 0.9, 0.8, 0)
	brows(l, 7.3, 0.85, 0.9, 0.6, -10)
	Looks.ElevatorMusic = l
end

do -- The world 8 boss: a huge figure of drafting paper and grey rooftops, a pencil held like a baton,
	-- little lit windows down its chest where the town's color is getting in.
	local l: { Piece } = {
		block("Leg", { -2.2, 2, 0 }, { 2.6, 4, 2.6 }, CITY_DARK),
		block("Leg", { 2.2, 2, 0 }, { 2.6, 4, 2.6 }, CITY_DARK),
		block("Body", { 0, 7, 0 }, { 8, 6, 3.6 }, DRAFT_PAPER, { material = "SmoothPlastic" }),
		block("Head", { 0, 11.4, 0 }, { 5, 2.8, 3.2 }, DRAFT_PAPER, { material = "SmoothPlastic" }),
		block("Roof", { -1.6, 13.5, 0 }, { 3.8, 0.6, 3.6 }, CITY_DARK, { rot = { 0, 0, 30 } }),
		block("Roof", { 1.6, 13.5, 0 }, { 3.8, 0.6, 3.6 }, CITY_DARK, { rot = { 0, 0, -30 } }),
		block("Arm", { -5.4, 7.4, 0 }, { 2, 5.4, 2 }, DRAFT_PAPER, { rot = { 0, 0, -12 } }),
		block("Arm", { 5.6, 8.6, 1 }, { 2, 4.6, 2 }, DRAFT_PAPER, { rot = { -30, 0, 20 } }),
		block(
			"Baton",
			{ 7.6, 11, 2.6 },
			{ 0.7, 6, 0.7 },
			PENCIL_YELLOW,
			{ material = "Wood", rot = { 0, 0, -30 } }
		),
		block("Shoulder", { -4.4, 10, 0 }, { 2.6, 1.6, 3 }, CITY_GREY),
		block("Shoulder", { 4.4, 10, 0 }, { 2.6, 1.6, 3 }, CITY_GREY),
	}
	-- Grid lines like drafting paper, then a few lit windows on the chest.
	for i = 0, 3 do
		table.insert(l, block("Grid", { -3 + i * 2, 7, 1.82 }, { 0.06, 5.6, 0.04 }, CALM_BLUE))
		table.insert(l, block("Grid", { 0, 4.6 + i * 1.6, 1.82 }, { 7.6, 0.06, 0.04 }, CALM_BLUE))
	end
	for i, c in { { 255, 200, 90 }, { 90, 200, 230 }, { 240, 120, 170 } } do
		table.insert(
			l,
			block("Window", { -2.4 + (i - 1) * 2.4, 6, 1.86 }, { 1, 1.2, 0.05 }, c, { material = "Neon" })
		)
	end
	eyes(l, 11.4, 1.65, 1.1, 1, 0)
	brows(l, 12.3, 1.7, 1.1, 0.8, 10)
	Looks.QuietArchitect = l
end

-- The Collector: a grey suit with no face, holding an empty jar. Same in every world.
do
	local SUIT, DARK = { 150, 152, 160 }, { 100, 102, 110 }
	local l: { Piece } = {
		block("Leg", { -0.6, 1.4, 0 }, { 0.9, 2.8, 0.9 }, DARK),
		block("Leg", { 0.6, 1.4, 0 }, { 0.9, 2.8, 0.9 }, DARK),
		block("Jacket", { 0, 4.4, 0 }, { 2.8, 3.4, 1.4 }, SUIT),
		block("Tie", { 0, 4.8, 0.72 }, { 0.4, 2, 0.1 }, DARK),
		block("Arm", { -1.7, 4.2, 0 }, { 0.7, 3, 0.8 }, SUIT),
		block("Arm", { 1.6, 4.6, 0.8 }, { 0.7, 0.8, 2 }, SUIT),
		ball("Head", { 0, 6.9, 0 }, 1.8, { 170, 172, 178 }),
		post("HatBrim", { 0, 7.75, 0 }, 0.15, 2.6, DARK),
		post("Hat", { 0, 8.25, 0 }, 0.9, 1.6, DARK),
		post(
			"Jar",
			{ 1.6, 4.8, 2.1 },
			1.8,
			1.5,
			{ 220, 226, 235 },
			{ material = "Glass", transparency = 0.45 }
		),
		post("Lid", { 1.6, 5.8, 2.1 }, 0.3, 1.6, DARK, { material = "Metal" }),
	}
	Looks.CollectorW1 = l
	Looks.CollectorW2 = l
	Looks.CollectorW3 = l
	Looks.CollectorW4 = l
	Looks.CollectorW5 = l
	Looks.CollectorW6 = l
	Looks.CollectorW7 = l
	Looks.CollectorW8 = l
end

return Looks
