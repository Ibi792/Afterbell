--!strict
-- Furniture and detail recipes (see Logic/Decor). Each kit is a list of pieces around its own origin:
-- floor kits sit on the floor at y = 0, wall kits hang on a wall with +Z pointing into the room.
-- Data/Decor says where each one goes. Placeholder art: change colors and shapes freely.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Parent.Logic.Decor) else require("../Logic/Decor")

type Piece = Decor.Piece

local WOOD = { 214, 174, 124 }
local WOOD_DARK = { 140, 96, 62 }
local METAL = { 82, 88, 102 }
local STEEL = { 160, 168, 180 }
local WHITE = { 250, 248, 242 }
local CREAM = { 245, 238, 222 }
local LEAF = { 96, 172, 98 }
local CHAIR = { 86, 170, 186 } -- default seat color, placements can pass an accent
local BOOKS = {
	{ 222, 86, 86 },
	{ 74, 128, 214 },
	{ 246, 196, 72 },
	{ 96, 176, 120 },
	{ 170, 110, 220 },
	{ 240, 140, 70 },
	{ 90, 190, 200 },
}

local Kits: { [string]: { Piece } } = {}

-- Small helpers so the recipes below stay readable.
local function block(name: string, pos: { number }, size: { number }, color: { number }, extra: any?): Piece
	local piece: any = { name = name, pos = pos, size = size, color = color }
	for k, v in extra or {} do
		piece[k] = v
	end
	return piece :: Piece
end

-- An upright cylinder (Roblox cylinders run along X, so it's turned onto its end).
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

local function ball(name: string, pos: { number }, size: number, color: { number }, extra: any?): Piece
	local piece = block(name, pos, { size, size, size }, color, extra)
	piece.shape = "Ball"
	return piece
end

local DECO = { collide = false } -- small details nobody should trip on

-- A student desk with its chair behind it (+Z). The student faces -Z.
Kits.SchoolDesk = {
	block("DeskTop", { 0, 2.85, 0 }, { 4, 0.3, 2.6 }, WOOD, { material = "Wood" }),
	block("BookBox", { 0, 2.3, -0.1 }, { 3.6, 0.7, 2.2 }, STEEL, { material = "Metal" }),
	block("Leg", { -1.75, 1.1, -1.05 }, { 0.25, 2.2, 0.25 }, METAL, { material = "Metal" }),
	block("Leg", { 1.75, 1.1, -1.05 }, { 0.25, 2.2, 0.25 }, METAL, { material = "Metal" }),
	block("Leg", { -1.75, 1.1, 1.05 }, { 0.25, 2.2, 0.25 }, METAL, { material = "Metal" }),
	block("Leg", { 1.75, 1.1, 1.05 }, { 0.25, 2.2, 0.25 }, METAL, { material = "Metal" }),
	block("Seat", { 0, 1.7, 2.3 }, { 2.2, 0.25, 2 }, CHAIR, { accent = true }),
	block("SeatBack", { 0, 3, 3.2 }, { 2.2, 1.5, 0.25 }, CHAIR, { accent = true }),
	block("ChairLeg", { -0.95, 0.8, 1.45 }, { 0.2, 1.6, 0.2 }, METAL, { material = "Metal" }),
	block("ChairLeg", { 0.95, 0.8, 1.45 }, { 0.2, 1.6, 0.2 }, METAL, { material = "Metal" }),
	block("ChairPost", { -0.95, 1.6, 3.15 }, { 0.2, 3.2, 0.2 }, METAL, { material = "Metal" }),
	block("ChairPost", { 0.95, 1.6, 3.15 }, { 0.2, 3.2, 0.2 }, METAL, { material = "Metal" }),
}

-- A notebook and pencil for a desk top (place it with y = 3).
Kits.DeskStuff = {
	block(
		"Notebook",
		{ -0.6, 0.07, 0.1 },
		{ 1.2, 0.12, 0.9 },
		BOOKS[2],
		{ collide = false, accent = true, rot = { 0, 8, 0 } }
	),
	block(
		"Pencil",
		{ 0.7, 0.07, 0.2 },
		{ 0.9, 0.12, 0.12 },
		{ 246, 196, 72 },
		{ collide = false, shape = "Cylinder", rot = { 0, 35, 0 } }
	),
}

-- The teacher's desk. The teacher sits on the -Z side, the class is on the +Z side.
Kits.TeacherDesk = {
	block("Top", { 0, 2.95, 0 }, { 8.4, 0.3, 3.4 }, WOOD_DARK, { material = "Wood" }),
	block("DrawersL", { -2.8, 1.4, 0 }, { 2.6, 2.8, 3.2 }, { 162, 114, 76 }, { material = "Wood" }),
	block("DrawersR", { 2.8, 1.4, 0 }, { 2.6, 2.8, 3.2 }, { 162, 114, 76 }, { material = "Wood" }),
	block("FrontPanel", { 0, 1.9, 1.45 }, { 3, 1.8, 0.2 }, { 162, 114, 76 }, { material = "Wood" }),
	block("Seam", { -2.8, 1.45, -1.62 }, { 2.3, 0.08, 0.06 }, WOOD_DARK, DECO),
	block("Seam", { 2.8, 1.45, -1.62 }, { 2.3, 0.08, 0.06 }, WOOD_DARK, DECO),
	block(
		"Handle",
		{ -2.8, 2.2, -1.68 },
		{ 0.9, 0.14, 0.14 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block(
		"Handle",
		{ -2.8, 0.8, -1.68 },
		{ 0.9, 0.14, 0.14 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block("Handle", { 2.8, 2.2, -1.68 }, { 0.9, 0.14, 0.14 }, STEEL, { collide = false, material = "Metal" }),
	block("Handle", { 2.8, 0.8, -1.68 }, { 0.9, 0.14, 0.14 }, STEEL, { collide = false, material = "Metal" }),
	ball("Apple", { 2.7, 3.45, 0.7 }, 0.7, { 222, 60, 60 }, DECO),
	block("Stem", { 2.7, 3.9, 0.7 }, { 0.08, 0.3, 0.08 }, WOOD_DARK, DECO),
	block("Leaf", { 2.85, 3.88, 0.7 }, { 0.32, 0.05, 0.2 }, LEAF, { collide = false, rot = { 0, 0, -25 } }),
	block("Book", { -2.7, 3.28, 0.2 }, { 1.7, 0.36, 1.2 }, BOOKS[1], DECO),
	block("Book", { -2.65, 3.64, 0.2 }, { 1.6, 0.36, 1.1 }, BOOKS[3], { collide = false, rot = { 0, 9, 0 } }),
	block("Book", { -2.7, 4, 0.18 }, { 1.5, 0.36, 1.05 }, BOOKS[2], { collide = false, rot = { 0, -6, 0 } }),
	post("Mug", { -0.8, 3.45, -0.7 }, 0.7, 0.55, WHITE, DECO),
	post("GlobeBase", { 1, 3.17, -0.6 }, 0.14, 0.8, WOOD_DARK, DECO),
	block("GlobePost", { 1, 3.5, -0.6 }, { 0.1, 0.6, 0.1 }, STEEL, DECO),
	ball("Globe", { 1, 4.15, -0.6 }, 1.05, { 84, 152, 222 }, DECO),
	ball("Land", { 1.22, 4.35, -0.45 }, 0.55, { 110, 186, 110 }, DECO),
	block("ChairSeat", { 0, 1.9, -2.8 }, { 2.4, 0.4, 2.2 }, { 60, 74, 120 }, { material = "Fabric" }),
	block("ChairBack", { 0, 3.4, -3.85 }, { 2.4, 2.6, 0.4 }, { 60, 74, 120 }, { material = "Fabric" }),
	post("ChairStem", { 0, 0.9, -2.8 }, 1.4, 0.3, METAL, { material = "Metal" }),
	block("ChairFoot", { 0, 0.12, -2.8 }, { 2, 0.24, 0.3 }, METAL, { material = "Metal" }),
	block("ChairFoot", { 0, 0.12, -2.8 }, { 0.3, 0.24, 2 }, METAL, { material = "Metal" }),
}

-- A tall bookshelf against a wall, full of books in a made-up but steady pattern.
local shelf: { Piece } = {
	block("Side", { -3.9, 3.5, 0.75 }, { 0.3, 7, 1.5 }, WOOD_DARK, { material = "Wood" }),
	block("Side", { 3.9, 3.5, 0.75 }, { 0.3, 7, 1.5 }, WOOD_DARK, { material = "Wood" }),
	block("Top", { 0, 6.85, 0.75 }, { 8.1, 0.3, 1.5 }, WOOD_DARK, { material = "Wood" }),
	block("Bottom", { 0, 0.15, 0.75 }, { 7.5, 0.3, 1.5 }, WOOD_DARK, { material = "Wood" }),
	block("Back", { 0, 3.5, 0.08 }, { 7.5, 6.4, 0.15 }, { 186, 140, 98 }, { material = "Wood" }),
	block("Shelf", { 0, 2.35, 0.75 }, { 7.5, 0.2, 1.4 }, WOOD_DARK, { material = "Wood" }),
	block("Shelf", { 0, 4.55, 0.75 }, { 7.5, 0.2, 1.4 }, WOOD_DARK, { material = "Wood" }),
}
for row, base in { 0.3, 2.45, 4.65 } do
	local x = -3.6
	local n = row * 3
	while x < 3.4 do
		n += 1
		local width = 0.3 + (n * 7 % 4) * 0.08
		local height = 1.3 + (n * 5 % 4) * 0.15
		if n % 9 == 4 then
			x += 0.5 -- a gap, like someone borrowed one
		elseif x + width <= 3.6 then
			table.insert(
				shelf,
				block(
					"Book",
					{ x + width / 2, base + height / 2, 0.85 },
					{ width, height, 1.05 },
					BOOKS[n % #BOOKS + 1],
					DECO
				)
			)
		end
		x += width + 0.04
	end
end
Kits.Bookshelf = shelf

-- A window on a wall: sky-blue glass, a white frame, curtains (accent color), and warm light coming in.
-- Place it with y = the sill height.
Kits.Window = {
	block("Glass", { 0, 2.75, 0.06 }, { 5.6, 5.1, 0.12 }, { 176, 214, 242 }, {
		collide = false,
		material = "Glass",
		transparency = 0.1,
		reflectance = 0.15,
		light = { kind = "Surface", face = "Back", range = 14, brightness = 0.9, color = { 255, 236, 200 } },
	}),
	block("FrameTop", { 0, 5.55, 0.15 }, { 6.2, 0.3, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("Sill", { 0, -0.1, 0.3 }, { 6.6, 0.3, 0.6 }, WHITE, { collide = false, material = "Wood" }),
	block("FrameL", { -2.95, 2.75, 0.15 }, { 0.3, 5.5, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("FrameR", { 2.95, 2.75, 0.15 }, { 0.3, 5.5, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("Mullion", { 0, 2.75, 0.15 }, { 0.2, 5.1, 0.2 }, WHITE, { collide = false, material = "Wood" }),
	block("Transom", { 0, 3.4, 0.15 }, { 5.6, 0.2, 0.2 }, WHITE, { collide = false, material = "Wood" }),
	block("Curtain", { -3.45, 2.9, 0.35 }, { 0.9, 5.9, 0.25 }, { 246, 196, 72 }, {
		collide = false,
		material = "Fabric",
		accent = true,
	}),
	block("Curtain", { 3.45, 2.9, 0.35 }, { 0.9, 5.9, 0.25 }, { 246, 196, 72 }, {
		collide = false,
		material = "Fabric",
		accent = true,
	}),
	block("Rod", { 0, 6, 0.35 }, { 8, 0.15, 0.15 }, WOOD_DARK, DECO),
}

-- A round wall clock. Place it with y = the center height.
Kits.WallClock = {
	block(
		"Rim",
		{ 0, 0, 0.15 },
		{ 0.3, 2.2, 2.2 },
		{ 222, 86, 86 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block(
		"Face",
		{ 0, 0, 0.18 },
		{ 0.36, 1.85, 1.85 },
		WHITE,
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block("HourHand", { 0, 0.28, 0.4 }, { 0.16, 0.56, 0.05 }, { 30, 30, 40 }, DECO),
	block(
		"MinuteHand",
		{ 0.37, 0.1, 0.42 },
		{ 0.1, 0.8, 0.05 },
		{ 30, 30, 40 },
		{ collide = false, rot = { 0, 0, -75 } }
	),
	ball("Pin", { 0, 0, 0.42 }, 0.16, { 222, 86, 86 }, DECO),
}

-- A poster. Placements pass their own `text`, and the accent color is the paper.
Kits.Poster = {
	block("Paper", { 0, 0, 0.06 }, { 3.2, 4, 0.1 }, { 255, 214, 120 }, {
		collide = false,
		accent = true,
		text = { text = "Be kind!", font = "FredokaOne", color = { 40, 40, 60 } },
	}),
	ball("Pin", { 0, 1.75, 0.14 }, 0.22, { 222, 60, 60 }, DECO),
}

-- Frame, chalk tray, chalk and writing for the classroom chalkboard (a HubLayout prop).
-- Place it on the board's front with y = the board's middle.
Kits.ChalkboardTrim = {
	block("Writing", { 0, 0.2, 0.04 }, { 22, 5, 0.05 }, WHITE, {
		collide = false,
		transparency = 1,
		text = {
			text = "Good morning, 2-B!\nPop quiz today :)",
			font = "PatrickHand",
			color = { 242, 242, 236 },
		},
	}),
	block(
		"FrameTop",
		{ 0, 3.15, -0.05 },
		{ 24.6, 0.3, 0.45 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block(
		"FrameL",
		{ -12.15, 0, -0.05 },
		{ 0.3, 6.6, 0.45 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block(
		"FrameR",
		{ 12.15, 0, -0.05 },
		{ 0.3, 6.6, 0.45 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block("Tray", { 0, -3.05, 0.2 }, { 24.4, 0.25, 0.6 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Chalk", { -4, -2.86, 0.25 }, { 0.5, 0.13, 0.13 }, WHITE, DECO),
	block("Chalk", { -3.2, -2.86, 0.3 }, { 0.4, 0.13, 0.13 }, { 250, 170, 200 }, DECO),
	block("Chalk", { -2.5, -2.86, 0.22 }, { 0.45, 0.13, 0.13 }, { 250, 230, 140 }, DECO),
	block(
		"Eraser",
		{ 5, -2.78, 0.25 },
		{ 1, 0.3, 0.4 },
		{ 90, 90, 110 },
		{ collide = false, material = "Fabric" }
	),
}

-- Trim around a doorway in a wall, with a name plaque on the +Z side. Place it at the door's center.
Kits.DoorFrame = {
	block("Lintel", { 0, 10.25, 0 }, { 8, 3.5, 2 }, CREAM, { material = "Concrete" }),
	block("Header", { 0, 8.65, 0 }, { 9, 0.4, 2.3 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Jamb", { -4.3, 4.25, 0 }, { 0.3, 8.5, 2.3 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Jamb", { 4.3, 4.25, 0 }, { 0.3, 8.5, 2.3 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Plaque", { 0, 10.1, 1.08 }, { 2.6, 1.3, 0.12 }, WHITE, {
		collide = false,
		text = { text = "2-B", font = "FredokaOne", color = { 60, 74, 120 } },
	}),
}

-- A potted plant.
Kits.Plant = {
	post("Pot", { 0, 0.75, 0 }, 1.5, 1.6, { 204, 112, 80 }, { material = "Concrete" }),
	post("Soil", { 0, 1.52, 0 }, 0.06, 1.4, { 100, 70, 50 }, DECO),
	ball("Leaves", { 0, 2.5, 0 }, 2.2, LEAF, { collide = false, material = "Grass" }),
	ball("Leaves", { 0.6, 3.2, 0.3 }, 1.6, { 110, 186, 104 }, { collide = false, material = "Grass" }),
	ball("Leaves", { -0.5, 3, -0.4 }, 1.5, { 84, 156, 90 }, { collide = false, material = "Grass" }),
}

-- Rosa's easel with a half-done painting (the canvas faces +Z), and paint cans.
local function onCanvas(name: string, u: number, v: number, size: { number }, color: { number }): Piece
	local tilt = math.rad(10) -- the canvas leans back 10 degrees
	return block(name, {
		u,
		3.6 + v * math.cos(tilt),
		0.25 - v * math.sin(tilt) + 0.08 * math.cos(tilt),
	}, size, color, { collide = false, rot = { -10, 0, 0 } })
end
Kits.Easel = {
	block(
		"Leg",
		{ -0.9, 2.5, 0.4 },
		{ 0.2, 5.2, 0.2 },
		WOOD,
		{ collide = false, material = "Wood", rot = { -10, 0, 0 } }
	),
	block(
		"Leg",
		{ 0.9, 2.5, 0.4 },
		{ 0.2, 5.2, 0.2 },
		WOOD,
		{ collide = false, material = "Wood", rot = { -10, 0, 0 } }
	),
	block(
		"Leg",
		{ 0, 2.4, -1.05 },
		{ 0.2, 5, 0.2 },
		WOOD,
		{ collide = false, material = "Wood", rot = { 15, 0, 0 } }
	),
	block("Ledge", { 0, 2.2, 0.55 }, { 2.6, 0.15, 0.5 }, WOOD, { collide = false, material = "Wood" }),
	block(
		"Canvas",
		{ 0, 3.6, 0.25 },
		{ 2.8, 2.6, 0.12 },
		WHITE,
		{ collide = false, material = "Fabric", rot = { -10, 0, 0 } }
	),
	onCanvas("Sky", 0, 0.55, { 2.5, 1.2, 0.04 }, { 140, 200, 240 }),
	onCanvas("Sun", 0.75, 0.75, { 0.6, 0.6, 0.05 }, { 250, 210, 80 }),
	onCanvas("Hill", -0.3, -0.5, { 2.5, 0.8, 0.04 }, { 120, 190, 110 }),
	onCanvas("Splat", -0.7, -0.2, { 0.5, 0.4, 0.05 }, { 240, 120, 170 }),
	post("PaintCan", { 1.7, 0.4, 0.9 }, 0.8, 0.7, { 74, 128, 214 }, DECO),
	post("PaintCan", { 2.2, 0.35, 0.3 }, 0.7, 0.65, { 240, 120, 170 }, DECO),
	block(
		"Brush",
		{ 1.7, 0.86, 0.9 },
		{ 0.08, 0.6, 0.08 },
		WOOD_DARK,
		{ collide = false, rot = { 0, 0, 20 } }
	),
}

-- Bolt, Dex's tiny robot, waving, plus his toolbox. Place it on the robot table's top, facing the room.
Kits.RobotBolt = {
	block("Treads", { 0, 0.2, 0 }, { 1.2, 0.4, 0.8 }, METAL, { collide = false, material = "Metal" }),
	block("Body", { 0, 0.8, 0 }, { 1, 0.8, 0.7 }, { 250, 206, 80 }, DECO),
	ball("Head", { 0, 1.5, 0 }, 0.75, STEEL, { collide = false, material = "Metal" }),
	block(
		"Eye",
		{ -0.16, 1.55, 0.34 },
		{ 0.15, 0.15, 0.08 },
		{ 90, 230, 255 },
		{ collide = false, material = "Neon" }
	),
	block(
		"Eye",
		{ 0.16, 1.55, 0.34 },
		{ 0.15, 0.15, 0.08 },
		{ 90, 230, 255 },
		{ collide = false, material = "Neon" }
	),
	block("Antenna", { 0, 2.05, 0 }, { 0.06, 0.5, 0.06 }, METAL, DECO),
	ball("Bulb", { 0, 2.35, 0 }, 0.22, { 255, 110, 110 }, {
		collide = false,
		material = "Neon",
		light = { range = 6, brightness = 1, color = { 255, 140, 140 } },
	}),
	block("Arm", { -0.62, 0.75, 0 }, { 0.15, 0.55, 0.15 }, STEEL, { collide = false, rot = { 0, 0, 15 } }),
	block(
		"WavingArm",
		{ 0.66, 1.25, 0 },
		{ 0.15, 0.6, 0.15 },
		STEEL,
		{ collide = false, rot = { 0, 0, -25 } }
	),
	block(
		"Toolbox",
		{ -1.6, 0.3, 0 },
		{ 1.3, 0.6, 0.8 },
		{ 222, 70, 70 },
		{ collide = false, material = "Metal" }
	),
	block(
		"Wrench",
		{ 1.5, 0.05, 0.1 },
		{ 0.9, 0.08, 0.18 },
		STEEL,
		{ collide = false, material = "Metal", rot = { 0, 30, 0 } }
	),
}

-- Papers, a name plate and a tiny flag for Priya's student council table (place on its top).
Kits.CouncilStuff = {
	block("Papers", { -1.6, 0.1, 0 }, { 1.2, 0.2, 0.9 }, WHITE, DECO),
	block(
		"Papers",
		{ -1.5, 0.25, 0.05 },
		{ 1.2, 0.1, 0.9 },
		{ 236, 236, 228 },
		{ collide = false, rot = { 0, 14, 0 } }
	),
	block("NamePlate", { 0.3, 0.22, 0.6 }, { 1.8, 0.44, 0.15 }, { 60, 74, 120 }, {
		collide = false,
		text = { text = "PRESIDENT", font = "GothamBlack", color = { 250, 248, 242 } },
	}),
	block("FlagPole", { 2.4, 1, -0.5 }, { 0.08, 2, 0.08 }, STEEL, DECO),
	block("Flag", { 2.97, 1.62, -0.5 }, { 1.1, 0.7, 0.05 }, { 120, 150, 255 }, {
		collide = false,
		text = { text = "★", font = "GothamBlack", color = { 250, 220, 90 } },
	}),
}

-- A small rug (accent color) and a bean bag for the reading corner.
Kits.Rug = {
	block(
		"Rug",
		{ 0, 0.03, 0 },
		{ 3, 0.06, 7 },
		{ 240, 150, 120 },
		{ collide = false, material = "Fabric", accent = true }
	),
}
Kits.BeanBag = {
	ball("Bag", { 0, 0.85, 0 }, 1.9, { 120, 150, 255 }, { material = "Fabric", accent = true }),
}

-- A trash can.
Kits.Bin = {
	post("Can", { 0, 0.7, 0 }, 1.4, 1.1, { 90, 120, 170 }, { material = "Metal" }),
	post("Lid", { 0, 1.44, 0 }, 0.1, 1.2, { 70, 96, 140 }, { collide = false, material = "Metal" }),
}

return Kits
