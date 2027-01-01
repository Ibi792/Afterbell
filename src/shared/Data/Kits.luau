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

-- Hallway ------------------------------------------------------------------------------------------

local PAPER = { 255, 250, 236 }
local INK = { 40, 40, 60 }
local GOLD = { 246, 196, 72 }

-- A bank of five lockers standing against a wall (doors take the accent color).
local lockers: { Piece } = {
	block("Body", { 0, 3.5, 1 }, { 8, 7, 1.9 }, METAL, { material = "Metal" }),
	block(
		"Cap",
		{ 0, 7.1, 1.02 },
		{ 8.2, 0.2, 2.05 },
		{ 60, 66, 80 },
		{ collide = false, material = "Metal" }
	),
	block(
		"Kick",
		{ 0, 0.3, 1.97 },
		{ 8, 0.6, 0.06 },
		{ 60, 66, 80 },
		{ collide = false, material = "Metal" }
	),
}
for i = 1, 5 do
	local x = -3.2 + (i - 1) * 1.6
	table.insert(
		lockers,
		block("Door", { x, 3.85, 1.99 }, { 1.45, 6.3, 0.1 }, { 90, 120, 170 }, {
			collide = false,
			material = "Metal",
			accent = true,
		})
	)
	table.insert(lockers, block("Vent", { x, 6.3, 2.06 }, { 0.9, 0.55, 0.04 }, { 50, 56, 70 }, DECO))
	table.insert(
		lockers,
		block(
			"Handle",
			{ x + 0.45, 3.7, 2.09 },
			{ 0.14, 0.8, 0.12 },
			STEEL,
			{ collide = false, material = "Metal" }
		)
	)
end
Kits.LockerBank = lockers

-- A cork notice board with notes pinned on it. Place it on a wall with y = its middle.
local function note(text: string, x: number, y: number, tilt: number, color: { number }): { Piece }
	return {
		block("Note", { x, y, 0.2 }, { 1.6, 1.3, 0.04 }, color, {
			collide = false,
			rot = { 0, 0, tilt },
			text = { text = text, font = "PatrickHand", color = INK },
		}),
		ball("Pin", { x, y + 0.5, 0.25 }, 0.18, { 222, 60, 60 }, DECO),
	}
end
local board: { Piece } = {
	block(
		"Cork",
		{ 0, 0, 0.08 },
		{ 6, 3.6, 0.15 },
		{ 196, 150, 100 },
		{ collide = false, material = "Fabric" }
	),
	block(
		"FrameTop",
		{ 0, 1.9, 0.12 },
		{ 6.4, 0.2, 0.24 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block(
		"FrameBottom",
		{ 0, -1.9, 0.12 },
		{ 6.4, 0.2, 0.24 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block("FrameL", { -3.1, 0, 0.12 }, { 0.2, 3.6, 0.24 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("FrameR", { 3.1, 0, 0.12 }, { 0.2, 3.6, 0.24 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Header", { 0, 2.45, 0.1 }, { 3, 0.7, 0.1 }, { 60, 74, 120 }, {
		collide = false,
		text = { text = "NOTICES", font = "FredokaOne", color = PAPER },
	}),
}
for _, n in
	{
		note("Student council vote Friday!", -1.9, 0.65, 4, PAPER),
		note("Bake sale at lunch", 0.1, 0.75, -3, { 255, 214, 120 }),
		note("Robot club: room 2-B", 2, 0.45, 5, { 190, 230, 170 }),
		note("Art show next week", -1, -0.95, -5, { 250, 180, 210 }),
		note("Lost: blue scarf", 1.3, -1, 3, { 170, 210, 255 }),
	}
do
	for _, piece in n do
		table.insert(board, piece)
	end
end
Kits.NoticeBoard = board

-- A glass trophy case against a wall, lit from inside.
local function cup(name: string, x: number, y: number, size: number): { Piece }
	local shiny = { collide = false, material = "Metal", reflectance = 0.25 }
	return {
		post(name .. "Base", { x, y + 0.15 * size, 1 }, 0.3 * size, 0.8 * size, WOOD_DARK, DECO),
		post(name .. "Stem", { x, y + 0.55 * size, 1 }, 0.5 * size, 0.22 * size, GOLD, shiny),
		ball(name .. "Bowl", { x, y + 1.15 * size, 1 }, 0.9 * size, GOLD, shiny),
		block(
			name .. "Handle",
			{ x - 0.55 * size, y + 1.2 * size, 1 },
			{ 0.15, 0.5 * size, 0.15 },
			GOLD,
			shiny
		),
		block(
			name .. "Handle",
			{ x + 0.55 * size, y + 1.2 * size, 1 },
			{ 0.15, 0.5 * size, 0.15 },
			GOLD,
			shiny
		),
	}
end
local case: { Piece } = {
	block("Cabinet", { 0, 1.25, 1 }, { 8, 2.5, 2 }, WOOD_DARK, { material = "Wood" }),
	block("Back", { 0, 5, 0.1 }, { 7.6, 5, 0.2 }, { 54, 70, 130 }, { collide = false, material = "Fabric" }),
	block("Side", { -3.9, 5, 1 }, { 0.2, 5, 2 }, WOOD_DARK, { material = "Wood" }),
	block("Side", { 3.9, 5, 1 }, { 0.2, 5, 2 }, WOOD_DARK, { material = "Wood" }),
	block("Top", { 0, 7.6, 1.05 }, { 8.2, 0.2, 2.1 }, WOOD_DARK, {
		material = "Wood",
		light = { range = 7, brightness = 0.8, color = { 255, 232, 190 } },
	}),
	block("Shelf", { 0, 5, 1 }, { 7.6, 0.12, 1.8 }, { 200, 220, 235 }, {
		collide = false,
		material = "Glass",
		transparency = 0.5,
	}),
	block("Front", { 0, 5, 1.95 }, { 7.6, 5, 0.1 }, { 200, 220, 235 }, {
		material = "Glass",
		transparency = 0.8,
		reflectance = 0.1,
	}),
	block("Plaque", { 0, 8.15, 0.6 }, { 3.2, 0.9, 0.12 }, GOLD, {
		collide = false,
		material = "Metal",
		text = { text = "Trophies", font = "FredokaOne", color = INK },
	}),
	-- Bottom shelf: a big cup, a star trophy and a spelling bee plaque.
	post("StarBase", { 0, 2.8, 1 }, 0.6, 1, WOOD_DARK, DECO),
	post("StarPost", { 0, 3.6, 1 }, 1, 0.3, GOLD, { collide = false, material = "Metal" }),
	block("Star", { 0, 4.45, 1.05 }, { 1.1, 1.1, 0.1 }, WHITE, {
		collide = false,
		transparency = 1,
		text = { text = "★", font = "GothamBlack", color = GOLD },
	}),
	block("BeePlaque", { 2.5, 3.7, 0.3 }, { 1.8, 2, 0.15 }, WOOD, {
		collide = false,
		material = "Wood",
		text = { text = "Spelling Bee\n1st", font = "FredokaOne", color = INK },
	}),
	-- Top shelf: a small cup, a medal and a ball.
	block("Ribbon", { -2.3, 6.3, 0.25 }, { 0.4, 1.3, 0.05 }, { 222, 70, 70 }, DECO),
	block(
		"Medal",
		{ -2.3, 5.6, 0.3 },
		{ 0.08, 0.7, 0.7 },
		GOLD,
		{ collide = false, shape = "Cylinder", material = "Metal", rot = { 0, 90, 0 } }
	),
	ball("Ball", { 2.3, 5.5, 1 }, 0.9, WHITE, DECO),
	ball("Patch", { 2.45, 5.65, 1.25 }, 0.35, INK, DECO),
}
for _, list in { cup("Cup", -2.4, 2.5, 1.3), cup("SmallCup", 0, 5.06, 0.8) } do
	for _, piece in list do
		table.insert(case, piece)
	end
end
Kits.TrophyCase = case

-- Ms. Okafor's book cart: two shelves of books on wheels, handle on the +X end.
local cart: { Piece } = {
	block("Tray", { 0, 3, 0 }, { 4, 0.2, 1.8 }, WOOD, { material = "Wood" }),
	block("Shelf", { 0, 1, 0 }, { 4, 0.2, 1.8 }, WOOD, { material = "Wood" }),
	block("End", { -1.95, 2, 0 }, { 0.15, 2.4, 1.8 }, { 70, 120, 170 }, { material = "Metal" }),
	block("End", { 1.95, 2, 0 }, { 0.15, 2.4, 1.8 }, { 70, 120, 170 }, { material = "Metal" }),
	block(
		"HandlePost",
		{ 2.1, 3.4, -0.7 },
		{ 0.12, 0.8, 0.12 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block(
		"HandlePost",
		{ 2.1, 3.4, 0.7 },
		{ 0.12, 0.8, 0.12 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block("Handle", { 2.1, 3.85, 0 }, { 0.15, 0.15, 1.6 }, STEEL, { collide = false, material = "Metal" }),
}
for _, w in { { -1.6, -0.7 }, { 1.6, -0.7 }, { -1.6, 0.7 }, { 1.6, 0.7 } } do
	table.insert(
		cart,
		block("Wheel", { w[1], 0.3, w[2] }, { 0.2, 0.6, 0.6 }, INK, { collide = false, shape = "Cylinder" })
	)
end
local bx = -1.7
for i = 1, 6 do
	local width = 0.3 + (i * 7 % 3) * 0.08
	local height = 1.1 + (i * 5 % 4) * 0.12
	table.insert(
		cart,
		block(
			"Book",
			{ bx + width / 2, 3.1 + height / 2, 0 },
			{ width, height, 1.3 },
			BOOKS[i % #BOOKS + 1],
			DECO
		)
	)
	bx += width + 0.06
end
table.insert(
	cart,
	block("Book", { 1.35, 3.25, 0 }, { 1, 0.3, 1 }, BOOKS[4], { collide = false, rot = { 0, 12, 0 } })
)
for i, y in { 1.25, 1.55, 1.85 } do
	table.insert(cart, block("Book", { -0.8, y, 0 }, { 1.4, 0.3, 1.1 }, BOOKS[i + 1], DECO))
end
table.insert(cart, block("Book", { 0.9, 1.25, 0 }, { 1.3, 0.3, 1 }, BOOKS[6], DECO))
Kits.BookCart = cart

-- Pip's lost and found: a box of stuff against a wall, a sign and a hoodie on a hook.
Kits.LostAndFound = {
	block("Box", { 0, 1.2, 1.2 }, { 3.4, 2.4, 2 }, { 196, 160, 110 }, { material = "Fabric" }),
	block(
		"Flap",
		{ -1.95, 2.55, 1.2 },
		{ 0.8, 0.08, 2 },
		{ 180, 144, 98 },
		{ collide = false, rot = { 0, 0, 40 } }
	),
	block(
		"Flap",
		{ 1.95, 2.55, 1.2 },
		{ 0.8, 0.08, 2 },
		{ 180, 144, 98 },
		{ collide = false, rot = { 0, 0, -40 } }
	),
	ball("Ball", { 0.8, 2.6, 1.3 }, 1.1, { 240, 120, 70 }, DECO),
	block("Scarf", { -0.2, 2.45, 1.8 }, { 2.4, 0.25, 0.45 }, { 74, 128, 214 }, {
		collide = false,
		material = "Fabric",
		rot = { 0, 0, -12 },
	}),
	post("Bottle", { -1, 2.8, 0.8 }, 1.1, 0.45, { 90, 190, 200 }, DECO),
	post("Cap", { -0.4, 2.55, 1.1 }, 0.5, 0.9, { 96, 176, 120 }, { collide = false, material = "Fabric" }),
	block("Sneaker", { 2.5, 0.35, 1.5 }, { 0.6, 0.5, 1.3 }, WHITE, { collide = false, rot = { 0, 20, 0 } }),
	block(
		"Sole",
		{ 2.5, 0.06, 1.5 },
		{ 0.65, 0.12, 1.35 },
		{ 222, 86, 86 },
		{ collide = false, rot = { 0, 20, 0 } }
	),
	block("Sign", { 0, 5.4, 0.06 }, { 4, 1.2, 0.1 }, { 255, 214, 120 }, {
		collide = false,
		text = { text = "LOST & FOUND", font = "FredokaOne", color = INK },
	}),
	block(
		"HookRack",
		{ 0, 4.2, 0.08 },
		{ 3.6, 0.3, 0.14 },
		WOOD_DARK,
		{ collide = false, material = "Wood" }
	),
	block("Hoodie", { 1.1, 3.4, 0.25 }, { 1.3, 1.5, 0.3 }, { 170, 110, 220 }, {
		collide = false,
		material = "Fabric",
		accent = true,
	}),
	ball(
		"Hood",
		{ 1.1, 4.1, 0.25 },
		0.7,
		{ 170, 110, 220 },
		{ collide = false, material = "Fabric", accent = true }
	),
}

-- Mrs. Lim's lunch counter against a wall: food trays behind a sneeze guard, the kitchen hatch and a menu.
local counter: { Piece } = {
	block("Counter", { 0, 1.6, 1.3 }, { 10, 3.2, 2.2 }, { 250, 214, 140 }),
	block(
		"Stripe",
		{ 0, 2.4, 2.42 },
		{ 10, 0.4, 0.05 },
		{ 240, 140, 70 },
		{ collide = false, accent = true }
	),
	block("Kick", { 0, 0.25, 2.42 }, { 10, 0.5, 0.05 }, METAL, { collide = false, material = "Metal" }),
	block("Top", { 0, 3.3, 1.35 }, { 10.4, 0.2, 2.5 }, STEEL, { collide = false, material = "Metal" }),
	block("Guard", { 0, 4.5, 1.9 }, { 9.6, 1.3, 0.08 }, { 200, 220, 235 }, {
		collide = false,
		material = "Glass",
		transparency = 0.6,
	}),
	block(
		"GuardPost",
		{ -4.7, 4.1, 1.9 },
		{ 0.12, 1.6, 0.12 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block(
		"GuardPost",
		{ 4.7, 4.1, 1.9 },
		{ 0.12, 1.6, 0.12 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block("Hatch", { 0, 6.2, 0.06 }, { 7.4, 2.8, 0.06 }, { 255, 236, 200 }, {
		collide = false,
		light = { kind = "Surface", face = "Back", range = 10, brightness = 0.6, color = { 255, 226, 180 } },
	}),
	block("HatchTop", { 0, 7.7, 0.15 }, { 8, 0.3, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("HatchL", { -3.85, 6.1, 0.15 }, { 0.3, 3, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("HatchR", { 3.85, 6.1, 0.15 }, { 0.3, 3, 0.3 }, WHITE, { collide = false, material = "Wood" }),
	block("Menu", { 0, 9.3, 0.08 }, { 6, 2, 0.12 }, { 40, 70, 55 }, {
		collide = false,
		text = { text = "TODAY\nPasta, fruit cup, milk", font = "PatrickHand", color = PAPER },
	}),
	block("Tray", { -3, 3.47, 1.1 }, { 2.4, 0.14, 1.4 }, { 96, 176, 120 }, DECO),
	block("Tray", { 0, 3.47, 1.1 }, { 2.4, 0.14, 1.4 }, { 74, 128, 214 }, DECO),
	block("Tray", { 3, 3.47, 1.1 }, { 2.4, 0.14, 1.4 }, { 240, 140, 70 }, DECO),
	ball("Bell", { 4.4, 3.55, 2.2 }, 0.4, GOLD, { collide = false, material = "Metal" }),
}
for _, x in { -3.7, -3, -2.3 } do
	table.insert(counter, ball("Apple", { x, 3.85, 1.1 }, 0.6, { 222, 60, 60 }, DECO))
end
for _, x in { -0.6, 0.6 } do
	table.insert(counter, block("Bread", { x, 3.75, 1.1 }, { 0.9, 0.4, 0.9 }, { 236, 200, 140 }, DECO))
	table.insert(counter, block("Filling", { x, 3.75, 1.1 }, { 0.92, 0.1, 0.92 }, { 110, 186, 110 }, DECO))
end
for _, x in { 2.4, 3, 3.6 } do
	table.insert(counter, block("Milk", { x, 3.95, 1.1 }, { 0.45, 0.8, 0.45 }, WHITE, DECO))
	table.insert(counter, block("MilkTop", { x, 4.4, 1.1 }, { 0.45, 0.12, 0.45 }, { 74, 128, 214 }, DECO))
end
Kits.LunchCounter = counter

-- The front of the snack machine (the HubLayout prop named "SnackMachine" is its body).
-- Place it on the machine's front face, facing the hallway. Nothing here may be named "SnackMachine".
local snack: { Piece } = {
	block("Inside", { -0.5, 4.2, 0.03 }, { 3.2, 4.4, 0.05 }, { 40, 44, 60 }, DECO),
	block("Glass", { -0.5, 4.2, 0.35 }, { 3.3, 4.5, 0.08 }, { 200, 220, 235 }, {
		collide = false,
		material = "Glass",
		transparency = 0.7,
		reflectance = 0.15,
		light = { kind = "Surface", face = "Back", range = 6, brightness = 0.5, color = { 220, 235, 255 } },
	}),
	block("Keypad", { 1.6, 4.6, 0.08 }, { 1, 2, 0.12 }, { 60, 66, 80 }, {
		collide = false,
		text = { text = "1 2 3\n4 5 6\n7 8 9", font = "GothamBlack", color = PAPER },
	}),
	block("CoinSlot", { 1.6, 3.2, 0.12 }, { 0.3, 0.5, 0.06 }, STEEL, { collide = false, material = "Metal" }),
	block("Pickup", { -0.5, 1.1, 0.08 }, { 3.2, 1, 0.12 }, { 40, 44, 60 }, DECO),
	block("Sign", { 0, 6.65, 0.08 }, { 4.6, 0.6, 0.1 }, { 255, 120, 170 }, {
		collide = false,
		material = "Neon",
		text = { text = "SNACKS", font = "FredokaOne", color = PAPER },
	}),
}
for row = 0, 3 do
	table.insert(snack, block("Rail", { -0.5, 2.4 + row * 1.05, 0.12 }, { 3.1, 0.06, 0.2 }, STEEL, DECO))
	for col = 0, 2 do
		table.insert(
			snack,
			block(
				"Snack",
				{ -1.5 + col * 1, 2.75 + row * 1.05, 0.15 },
				{ 0.7, 0.6, 0.15 },
				BOOKS[(row * 3 + col) % #BOOKS + 1],
				DECO
			)
		)
	end
end
Kits.SnackFront = snack

-- The gear stand's pegboard and goods (the HubLayout prop named "GearStand" is the counter).
-- Place it on the wall behind the counter. Nothing here may be named "GearStand".
Kits.GearDisplay = {
	block("CounterTop", { 0, 4.1, 1.5 }, { 6.4, 0.2, 2.2 }, WOOD, { collide = false, material = "Wood" }),
	block("Trim", { 0, 2, 2.53 }, { 6.05, 0.5, 0.06 }, GOLD, { collide = false, accent = true }),
	block(
		"Pegboard",
		{ 0, 7, 0.08 },
		{ 6, 4.6, 0.15 },
		{ 222, 196, 150 },
		{ collide = false, material = "Wood" }
	),
	block("Header", { 0, 9.75, 0.12 }, { 4, 0.9, 0.12 }, { 60, 170, 160 }, {
		collide = false,
		text = { text = "GEAR", font = "FredokaOne", color = PAPER },
	}),
	block(
		"FoamBat",
		{ -1.9, 7, 0.4 },
		{ 3.4, 0.5, 0.5 },
		{ 240, 140, 70 },
		{ collide = false, shape = "Cylinder", material = "Fabric", rot = { 0, 0, 65 } }
	),
	block("Ruler", { -0.4, 7, 0.27 }, { 0.5, 3.8, 0.1 }, GOLD, {
		collide = false,
		material = "Wood",
		text = { text = "1\n2\n3\n4\n5", font = "GothamBlack", color = INK },
	}),
	block("WandStick", { 0.8, 6.4, 0.27 }, { 0.12, 2.2, 0.12 }, { 250, 160, 200 }, DECO),
	ball("Bubble", { 0.8, 7.95, 0.35 }, 0.9, { 150, 220, 250 }, {
		collide = false,
		material = "Glass",
		transparency = 0.5,
	}),
	block(
		"Megaphone",
		{ 2.1, 7.7, 0.6 },
		{ 1.4, 0.9, 0.9 },
		{ 222, 70, 70 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block("MegaphoneGrip", { 2.1, 7, 0.6 }, { 0.25, 0.7, 0.25 }, INK, DECO),
	block("Star", { -1.8, 4.6, 1.2 }, { 0.9, 0.9, 0.1 }, WHITE, {
		collide = false,
		transparency = 1,
		text = { text = "★", font = "GothamBlack", color = GOLD },
	}),
	block(
		"Bracelet",
		{ -0.2, 4.25, 1.3 },
		{ 0.12, 0.8, 0.8 },
		{ 120, 250, 160 },
		{ collide = false, shape = "Cylinder", material = "Neon", rot = { 0, 0, 90 } }
	),
	block("Eraser", { 1.5, 4.38, 1.3 }, { 0.8, 0.35, 0.45 }, { 250, 160, 200 }, DECO),
	block(
		"Laces",
		{ 2.5, 4.25, 1.1 },
		{ 0.9, 0.1, 0.25 },
		{ 90, 190, 200 },
		{ collide = false, rot = { 0, 30, 0 } }
	),
}

-- Stairs and rooftop ---------------------------------------------------------------------------

-- A metal railing along X, `length` long, for the top of a low wall (place it with y = the wall's top).
-- Posts stay a little inside the ends so a railing can stop right at a doorway.
local function railing(length: number): { Piece }
	local rail = { material = "Metal" }
	local out: { Piece } = {
		block("TopRail", { 0, 1.5, 0 }, { length, 0.3, 0.3 }, { 70, 120, 170 }, rail),
		block(
			"MidRail",
			{ 0, 0.75, 0 },
			{ length - 0.6, 0.15, 0.15 },
			STEEL,
			{ collide = false, material = "Metal" }
		),
	}
	local posts = math.max(1, math.round(length / 5))
	local step = (length - 0.6) / posts
	for i = 0, posts do
		table.insert(
			out,
			block("Post", { -length / 2 + 0.3 + i * step, 0.7, 0 }, { 0.25, 1.4, 0.25 }, STEEL, rail)
		)
	end
	return out
end
Kits.Railing40 = railing(40)
Kits.Railing38 = railing(38)
Kits.Railing15 = railing(15)

-- A handrail up the stairs, on a side wall (+Z into the stairwell). The stairs climb toward -X,
-- 1 stud up for every 2 across, and the kit's origin is the floor height at its middle.
local SLOPE = math.deg(math.atan(0.5))
local function handrailKit(dir: number): { Piece }
	-- dir 1: on a north wall (yaw 0). dir -1: on a south wall (yaw 180), where the kit's X is flipped.
	local out: { Piece } = {
		block("Handrail", { 0, 3, 0.45 }, { 35.8, 0.3, 0.3 }, WOOD, {
			collide = false,
			material = "Wood",
			rot = { 0, 0, -SLOPE * dir },
		}),
	}
	for _, dx in { -14, -7, 0, 7, 14 } do
		table.insert(
			out,
			block(
				"Bracket",
				{ dx, 2.5 - dir * dx / 2, 0.25 },
				{ 0.15, 1, 0.4 },
				STEEL,
				{ collide = false, material = "Metal" }
			)
		)
	end
	return out
end
Kits.HandrailN = handrailKit(1)
Kits.HandrailS = handrailKit(-1)

-- A big arrow sign for the stairwell wall. Place it with y = its middle; `text` changes the words.
Kits.ArrowSign = {
	block("Sign", { 0, 0, 0.06 }, { 5, 1.4, 0.1 }, { 70, 120, 200 }, {
		collide = false,
		text = { text = "Roof", font = "FredokaOne", color = WHITE },
	}),
}

-- A rooftop water tank on legs, with a ladder on its +Z side.
local tank: { Piece } = {
	block("Deck", { 0, 3.1, 0 }, { 7, 0.3, 7 }, METAL, { material = "Metal" }),
	post("Tank", { 0, 7.2, 0 }, 8, 6.4, { 150, 172, 190 }, { material = "Metal" }),
	post("Band", { 0, 5.5, 0 }, 0.3, 6.6, METAL, { collide = false, material = "Metal" }),
	post("Band", { 0, 9, 0 }, 0.3, 6.6, METAL, { collide = false, material = "Metal" }),
	post("Lid", { 0, 11.4, 0 }, 0.4, 7, { 130, 150, 168 }, { collide = false, material = "Metal" }),
	ball("Cap", { 0, 11.6, 0 }, 1.2, METAL, { collide = false, material = "Metal" }),
	block("RailL", { -0.7, 6, 3.55 }, { 0.15, 9, 0.15 }, STEEL, { collide = false, material = "Metal" }),
	block("RailR", { 0.7, 6, 3.55 }, { 0.15, 9, 0.15 }, STEEL, { collide = false, material = "Metal" }),
}
for _, c in { { -3, -3 }, { 3, -3 }, { -3, 3 }, { 3, 3 } } do
	table.insert(tank, block("Leg", { c[1], 1.5, c[2] }, { 0.5, 3, 0.5 }, METAL, { material = "Metal" }))
end
for y = 2, 10, 1.6 do
	table.insert(
		tank,
		block("Rung", { 0, y, 3.55 }, { 1.4, 0.12, 0.12 }, STEEL, { collide = false, material = "Metal" })
	)
end
Kits.WaterTank = tank

-- A park bench (sit side is +Z).
Kits.Bench = {
	block("Seat", { 0, 1.7, 0.2 }, { 7, 0.25, 1.6 }, WOOD, { material = "Wood" }),
	block("Back", { 0, 2.9, -0.65 }, { 7, 1.2, 0.2 }, WOOD, { material = "Wood", rot = { -10, 0, 0 } }),
	block("Leg", { -3, 0.8, 0 }, { 0.3, 1.6, 1.6 }, METAL, { material = "Metal" }),
	block("Leg", { 3, 0.8, 0 }, { 0.3, 1.6, 1.6 }, METAL, { material = "Metal" }),
	block("Arm", { -3.4, 2.3, 0.1 }, { 0.25, 0.2, 1.6 }, METAL, { collide = false, material = "Metal" }),
	block("Arm", { 3.4, 2.3, 0.1 }, { 0.25, 0.2, 1.6 }, METAL, { collide = false, material = "Metal" }),
}

-- A long planter box with bushes and flowers (accent color).
local planter: { Piece } = {
	block("Box", { 0, 0.9, 0 }, { 6, 1.8, 2 }, WOOD_DARK, { material = "Wood" }),
	block("Soil", { 0, 1.82, 0 }, { 5.6, 0.06, 1.6 }, { 100, 70, 50 }, DECO),
}
for i, x in { -2, 0, 2 } do
	table.insert(
		planter,
		ball("Bush", { x, 2.4, 0 }, 1.7 - (i % 2) * 0.3, LEAF, { collide = false, material = "Grass" })
	)
end
for _, f in { { -1, 3.1, 0.5 }, { 1, 3, -0.4 }, { 2.6, 2.7, 0.5 }, { -2.6, 2.8, -0.3 } } do
	table.insert(planter, ball("Flower", f, 0.5, { 250, 150, 190 }, { collide = false, accent = true }))
end
Kits.Planter = planter

-- An air vent box, the kind every school roof has.
Kits.RoofVent = {
	block("Box", { 0, 1.2, 0 }, { 3, 2.4, 2.4 }, { 190, 196, 204 }, { material = "Metal" }),
	block("Grille", { 0, 1.2, 1.22 }, { 2.4, 1.6, 0.05 }, METAL, { collide = false, material = "Metal" }),
	post("Fan", { 0, 2.5, 0 }, 0.2, 1.8, METAL, { collide = false, material = "Metal" }),
}

-- The town seen from the rooftop: a row of simple buildings and hills far off toward -X, on the ground.
-- Place it at the roof's edge with y = minus the roof's height so it sits on the ground.
local town: { Piece } = {}
local TOWN = {
	{ 70, 100, 12, 28, { 236, 180, 150 } },
	{ 66, 60, 18, 20, { 170, 200, 230 } },
	{ 76, 30, 10, 24, { 250, 220, 150 } },
	{ 68, 0, 22, 22, { 200, 180, 230 } },
	{ 74, -32, 14, 26, { 180, 220, 180 } },
	{ 64, -62, 16, 18, { 240, 190, 200 } },
	{ 72, -96, 12, 30, { 220, 210, 190 } },
	{ 96, 80, 26, 24, { 190, 200, 220 } },
	{ 100, 20, 30, 30, { 210, 190, 170 } },
	{ 98, -50, 24, 26, { 200, 220, 230 } },
}
for _, b in TOWN do
	local x, z, h, w, c = -b[1], b[2], b[3], b[4], b[5]
	table.insert(
		town,
		block("Building", { x, h / 2, z }, { 14, h, w }, c, { collide = false, material = "Concrete" })
	)
	for y = 4, h - 4, 5 do
		table.insert(
			town,
			block("Windows", { x + 7.05, y, z }, { 0.1, 1.8, w - 4 }, { 255, 236, 180 }, {
				collide = false,
				material = "Glass",
				transparency = 0.2,
			})
		)
	end
	table.insert(town, block("RoofTop", { x, h + 0.3, z }, { 15, 0.6, w + 1 }, { 120, 110, 110 }, DECO))
end
for _, h in { { -150, -90 }, { -165, 0 }, { -150, 90 } } do
	table.insert(
		town,
		ball("Hill", { h[1], -12, h[2] }, 70, { 140, 190, 120 }, { collide = false, material = "Grass" })
	)
end
Kits.TownView = town

-- Town street ----------------------------------------------------------------------------------

local LINE = { 245, 245, 240 }
local PAVE = { 196, 192, 186 }

-- A flat strip on the ground (sidewalks, road lines, crosswalk stripes). Not solid, so it never trips anyone.
-- Place it with `y` for layering: sidewalks 0, lines 0.02 and so on.
local function flat(
	name: string,
	pos: { number },
	w: number,
	d: number,
	color: { number },
	extra: any?
): Piece
	local piece = block(name, { pos[1], (pos[2] or 0) + 0.03, pos[3] }, { w, 0.06, d }, color, extra)
	piece.collide = false
	return piece
end

-- Sidewalks along both sides of the town street's road. Placed at the road's middle (raw x = 98.5,
-- z = 3 in HubBase, which the spread hub puts at x = 137.9). The road runs from the school's front door
-- (spread x 85.4) to the park (spread x 190.4), so the kit is STREET_ROAD long. Kits keep their real
-- size when the hub spreads out, so this length is in final studs.
local STREET_ROAD = 105
local STREET_CROSSWALK = -35.7 -- the Crosswalk kit's spot (raw x 73 = spread 102.2), from the middle
Kits.Sidewalks = {
	flat("Sidewalk", { 0, 0, -11.5 }, STREET_ROAD, 13, PAVE, { material = "Concrete" }),
	flat("Curb", { 0, 0.02, -5.1 }, STREET_ROAD, 0.4, { 225, 222, 215 }, { material = "Concrete" }),
	flat("Sidewalk", { 0, 0, 8.5 }, STREET_ROAD, 7, PAVE, { material = "Concrete" }),
	flat("Curb", { 0, 0.02, 5.2 }, STREET_ROAD, 0.4, { 225, 222, 215 }, { material = "Concrete" }),
}

-- Road markings: a dashed middle line and solid edge lines. Same origin and length as Sidewalks.
local road: { Piece } = {
	flat("EdgeLine", { 0, 0.02, -4.6 }, STREET_ROAD, 0.3, LINE),
	flat("EdgeLine", { 0, 0.02, 4.6 }, STREET_ROAD, 0.3, { 250, 214, 90 }),
}
for x = -STREET_ROAD / 2 + 4, STREET_ROAD / 2 - 3, 6 do
	if math.abs(x - STREET_CROSSWALK) > 4 then -- no dash on the crosswalk
		table.insert(road, flat("Dash", { x, 0.02, 0 }, 3, 0.3, LINE))
	end
end
Kits.RoadLines = road

-- Zebra stripes across the road (place at the crosswalk's middle on the road).
local zebra: { Piece } = {}
for i = 0, 5 do
	table.insert(zebra, flat("Stripe", { 0, 0.04, -4.2 + i * 1.7 }, 4, 0.8, LINE))
end
Kits.Crosswalk = zebra

-- A crossing sign on a pole.
Kits.CrossingSign = {
	post("Pole", { 0, 3.5, 0 }, 7, 0.3, STEEL, { material = "Metal" }),
	block("Sign", { 0, 6.3, 0.2 }, { 1.8, 1.8, 0.1 }, { 250, 214, 90 }, {
		collide = false,
		rot = { 0, 0, 45 },
	}),
	block("Words", { 0, 6.3, 0.27 }, { 1.6, 0.8, 0.05 }, WHITE, {
		collide = false,
		transparency = 1,
		text = { text = "SLOW\nKIDS", font = "GothamBlack", color = INK },
	}),
}

-- A street light. The arm reaches toward +Z, over the road.
Kits.StreetLight = {
	post("Pole", { 0, 4.5, 0 }, 9, 0.4, { 60, 74, 90 }, { material = "Metal" }),
	post("Foot", { 0, 0.3, 0 }, 0.6, 0.8, { 60, 74, 90 }, { collide = false, material = "Metal" }),
	block("Arm", { 0, 8.9, 1.2 }, { 0.2, 0.2, 2.6 }, { 60, 74, 90 }, { collide = false, material = "Metal" }),
	block(
		"Hood",
		{ 0, 8.8, 2.4 },
		{ 1.2, 0.3, 1.2 },
		{ 60, 74, 90 },
		{ collide = false, material = "Metal" }
	),
	block("Lamp", { 0, 8.55, 2.4 }, { 0.9, 0.2, 0.9 }, { 255, 236, 190 }, {
		collide = false,
		material = "Neon",
		light = { range = 16, brightness = 0.8, color = { 255, 226, 180 } },
	}),
}

-- A street tree in a little square of dirt.
Kits.Tree = {
	flat("Pit", { 0, 0.01, 0 }, 3, 3, { 120, 90, 64 }),
	post("Trunk", { 0, 2.6, 0 }, 5.2, 0.8, WOOD_DARK, { material = "Wood" }),
	ball("Leaves", { 0, 6.2, 0 }, 4.6, LEAF, { collide = false, material = "Grass" }),
	ball("Leaves", { 1.2, 7.2, 0.6 }, 3.4, { 110, 186, 104 }, { collide = false, material = "Grass" }),
	ball("Leaves", { -1, 7.4, -0.8 }, 3.2, { 84, 156, 90 }, { collide = false, material = "Grass" }),
}

-- The arcade's front (the HubLayout prop "Arcade" is the building). Place it on the front face.
local arcade: { Piece } = {
	block("Window", { -3.5, 3.6, 0.06 }, { 7, 4.4, 0.1 }, { 70, 40, 120 }, {
		collide = false,
		material = "Glass",
		text = { text = "GAMES\nPRIZES", font = "FredokaOne", color = { 120, 250, 240 } },
		light = { kind = "Surface", face = "Back", range = 10, brightness = 0.7, color = { 200, 120, 255 } },
	}),
	block("Door", { 4, 3.5, 0.06 }, { 3, 7, 0.1 }, { 40, 30, 70 }, { collide = false, material = "Glass" }),
	block("Handle", { 2.9, 3.5, 0.15 }, { 0.15, 1.2, 0.15 }, STEEL, { collide = false, material = "Metal" }),
	block("Sign", { 0, 9.4, 0.3 }, { 12, 2.4, 0.4 }, { 255, 90, 170 }, {
		collide = false,
		material = "Neon",
		text = { text = "ARCADE", font = "FredokaOne", color = WHITE },
	}),
}
for i = 0, 7 do
	table.insert(
		arcade,
		ball(
			"Bulb",
			{ -5.6 + i * 1.6, 7.8, 0.3 },
			0.45,
			if i % 2 == 0 then { 255, 230, 120 } else { 120, 240, 255 },
			{ collide = false, material = "Neon" }
		)
	)
end
Kits.ArcadeFront = arcade

-- The sneaker shop's front (the HubLayout prop "SneakerShop" is the building): a display window
-- with shoes on shelves, a striped awning and a sign.
local shop: { Piece } = {
	block("Back", { -3, 3.6, 0.06 }, { 7, 4.4, 0.1 }, { 250, 240, 225 }, DECO),
	block("ShelfLow", { -3, 2.5, 0.5 }, { 6.6, 0.15, 0.8 }, WOOD, { collide = false, material = "Wood" }),
	block("ShelfHigh", { -3, 4.2, 0.5 }, { 6.6, 0.15, 0.8 }, WOOD, { collide = false, material = "Wood" }),
	block("Glass", { -3, 3.6, 1.0 }, { 7.2, 4.6, 0.1 }, { 200, 220, 235 }, {
		collide = false,
		material = "Glass",
		transparency = 0.75,
	}),
	block("Sill", { -3, 1.25, 0.55 }, { 7.6, 0.3, 1.2 }, { 230, 120, 60 }, { collide = false }),
	block(
		"Door",
		{ 4.5, 3.5, 0.06 },
		{ 3, 7, 0.1 },
		{ 170, 200, 220 },
		{ collide = false, material = "Glass" }
	),
	block("Handle", { 3.4, 3.5, 0.15 }, { 0.15, 1.2, 0.15 }, STEEL, { collide = false, material = "Metal" }),
	block("Sign", { 0, 10, 0.25 }, { 12, 2, 0.3 }, WHITE, {
		collide = false,
		text = { text = "SNEAKERS", font = "FredokaOne", color = { 230, 120, 60 } },
	}),
}
for row, y in { 2.82, 4.52 } do
	for i = 0, 3 do
		table.insert(
			shop,
			block(
				"Sneaker",
				{ -5.4 + i * 1.6, y, 0.5 },
				{ 1.1, 0.5, 0.5 },
				BOOKS[(row * 4 + i) % #BOOKS + 1],
				DECO
			)
		)
	end
end
for i = 0, 5 do
	table.insert(
		shop,
		block(
			"Awning",
			{ -6.67 + i * 2.67, 7.9, 1.2 },
			{ 2.67, 0.15, 2.6 },
			if i % 2 == 0 then { 230, 120, 60 } else WHITE,
			{ collide = false, material = "Fabric", rot = { 20, 0, 0 } }
		)
	)
end
Kits.SneakerFront = shop

-- Mr. Hollis's prize counter between the shops. Its counter front is at the origin, facing +Z.
local kiosk: { Piece } = {
	block("Counter", { 0, 1.6, -1.3 }, { 5, 3.2, 2.6 }, { 120, 80, 200 }),
	block("Top", { 0, 3.3, -1.2 }, { 5.4, 0.2, 2.9 }, WOOD, { collide = false, material = "Wood" }),
	block("Stripe", { 0, 2.2, 0.03 }, { 5, 0.5, 0.06 }, { 255, 230, 120 }, DECO),
	block("Roof", { 0, 7.6, -1.2 }, { 5.6, 0.3, 3.2 }, { 255, 90, 170 }, { collide = false }),
	block("Post", { -2.6, 5.4, -0.1 }, { 0.2, 4.2, 0.2 }, STEEL, { collide = false, material = "Metal" }),
	block("Post", { 2.6, 5.4, -0.1 }, { 0.2, 4.2, 0.2 }, STEEL, { collide = false, material = "Metal" }),
	block("Sign", { 0, 8.3, 0.2 }, { 4, 1, 0.15 }, WHITE, {
		collide = false,
		text = { text = "PRIZES", font = "FredokaOne", color = { 120, 80, 200 } },
	}),
	ball("Plush", { -1.6, 3.85, -1.8 }, 0.9, { 250, 180, 210 }, DECO),
	ball("Plush", { -0.6, 3.8, -1.9 }, 0.8, { 170, 210, 255 }, DECO),
	ball("Plush", { 1.5, 3.85, -1.8 }, 0.9, { 190, 230, 170 }, DECO),
	block("TicketRoll", { 0.6, 3.6, -0.6 }, { 0.6, 0.5, 0.5 }, { 250, 120, 100 }, DECO),
}
Kits.PrizeCounter = kiosk

-- Bleachers: three rising rows of seats, facing +Z.
local bleachers: { Piece } = {}
for i = 0, 2 do
	local z = 1.1 - i * 1.1
	table.insert(
		bleachers,
		block("Step", { 0, (i + 1) / 2, z }, { 14, i + 1, 1.1 }, { 160, 168, 180 }, { material = "Metal" })
	)
	table.insert(
		bleachers,
		block(
			"Seat",
			{ 0, i + 1 + 0.08, z + 0.05 },
			{ 14, 0.15, 1 },
			if i % 2 == 0 then { 74, 128, 214 } else { 250, 214, 90 },
			{ collide = false }
		)
	)
end
table.insert(bleachers, block("BackRail", { 0, 4.2, -1.6 }, { 14, 0.2, 0.2 }, STEEL, { material = "Metal" }))
for _, x in { -6.9, 0, 6.9 } do
	table.insert(
		bleachers,
		block("RailPost", { x, 3.6, -1.6 }, { 0.2, 1.2, 0.2 }, STEEL, { material = "Metal" })
	)
end
Kits.Bleachers = bleachers

-- A basketball court with lines (20 by 16, long side along X), plus a ball. Flat, so it's all walk-through.
local COURT = { 200, 110, 70 }
local court: { Piece } = {
	flat("Court", { 0, 0.05, 0 }, 20, 16, COURT),
	flat("Line", { 0, 0.1, -7.85 }, 20, 0.3, LINE),
	flat("Line", { 0, 0.1, 7.85 }, 20, 0.3, LINE),
	flat("Line", { -9.85, 0.1, 0 }, 0.3, 15.4, LINE),
	flat("Line", { 9.85, 0.1, 0 }, 0.3, 15.4, LINE),
	flat("Line", { 0, 0.1, 0 }, 0.3, 15.4, LINE),
	block(
		"Circle",
		{ 0, 0.18, 0 },
		{ 0.06, 4, 4 },
		LINE,
		{ collide = false, shape = "Cylinder", rot = { 0, 0, 90 } }
	),
	block(
		"Dot",
		{ 0, 0.19, 0 },
		{ 0.06, 3.4, 3.4 },
		COURT,
		{ collide = false, shape = "Cylinder", rot = { 0, 0, 90 } }
	),
	flat("Key", { 7.5, 0.1, 0 }, 4.4, 4, { 222, 86, 86 }),
	flat("Key", { -7.5, 0.1, 0 }, 4.4, 4, { 222, 86, 86 }),
	ball("Basketball", { -3, 0.85, 2 }, 1.2, { 240, 120, 50 }, DECO),
}
Kits.Court = court

-- A basketball hoop on a pole. The rim reaches toward +Z.
Kits.Hoop = {
	post("Pole", { 0, 4.5, 0 }, 9, 0.5, { 60, 74, 90 }, { material = "Metal" }),
	block("Arm", { 0, 8.4, 0.9 }, { 0.3, 0.3, 1.8 }, { 60, 74, 90 }, { collide = false, material = "Metal" }),
	block("Board", { 0, 8.6, 1.9 }, { 4, 2.8, 0.15 }, WHITE, { collide = false }),
	block(
		"Square",
		{ 0, 8.2, 1.99 },
		{ 1.4, 1, 0.04 },
		{ 222, 60, 60 },
		{ collide = false, transparency = 0 }
	),
	block("SquareIn", { 0, 8.3, 2.02 }, { 1.1, 0.8, 0.04 }, WHITE, DECO),
	block("RimBack", { 0, 7.5, 2.1 }, { 1.6, 0.1, 0.1 }, { 240, 110, 40 }, DECO),
	block("RimFront", { 0, 7.5, 3.6 }, { 1.6, 0.1, 0.1 }, { 240, 110, 40 }, DECO),
	block("RimL", { -0.75, 7.5, 2.85 }, { 0.1, 0.1, 1.6 }, { 240, 110, 40 }, DECO),
	block("RimR", { 0.75, 7.5, 2.85 }, { 0.1, 0.1, 1.6 }, { 240, 110, 40 }, DECO),
	block(
		"Net",
		{ 0, 6.9, 2.85 },
		{ 1.3, 1.1, 1.3 },
		WHITE,
		{ collide = false, transparency = 0.6, material = "Fabric" }
	),
}

-- The skate spot: a concrete pad, a kicker ramp, a ledge and a grind rail along +Z.
local KICK = 18
Kits.SkateSpot = {
	flat("Pad", { 0, 0.04, 0 }, 12, 7, { 214, 214, 220 }, { material = "Concrete" }),
	block(
		"Kicker",
		{ -3.5, 0.5 * 4 * math.sin(math.rad(KICK)) + 0.2, 0 },
		{ 4, 0.4, 3.5 },
		{ 160, 160, 170 },
		{
			material = "Concrete",
			rot = { 0, 0, KICK },
		}
	),
	block("KickerBase", { -1.95, 0.55, 0 }, { 0.5, 1.1, 3.5 }, { 140, 140, 150 }, { material = "Concrete" }),
	block("Ledge", { 2.5, 0.75, -0.5 }, { 4, 1.5, 2.4 }, { 180, 180, 188 }, { material = "Concrete" }),
	block(
		"Coping",
		{ 2.5, 1.53, -0.5 },
		{ 4.05, 0.08, 2.45 },
		STEEL,
		{ collide = false, material = "Metal" }
	),
	block("Rail", { 0, 1.2, 2.6 }, { 8, 0.2, 0.2 }, { 222, 86, 86 }, { material = "Metal" }),
	block("RailPost", { -3.5, 0.55, 2.6 }, { 0.2, 1.1, 0.2 }, STEEL, { material = "Metal" }),
	block("RailPost", { 3.5, 0.55, 2.6 }, { 0.2, 1.1, 0.2 }, STEEL, { material = "Metal" }),
	block(
		"Deck",
		{ 5.2, 0.35, 2 },
		{ 2.4, 0.1, 0.7 },
		{ 74, 128, 214 },
		{ collide = false, rot = { 0, 15, 0 } }
	),
	block(
		"Wheels",
		{ 5.2, 0.18, 2 },
		{ 1.8, 0.25, 0.75 },
		{ 250, 214, 90 },
		{ collide = false, rot = { 0, 15, 0 } }
	),
}

-- A grassy patch (the little park at the end of the street).
-- The ground around the school block (Isaac: no grass where people walk). Big, flat, never solid.
-- A stretch of town road, 30 wide: asphalt, curbs, and a dashed middle line. Runs along X.
local ROAD = { 92, 94, 102 }
Kits.TownRoad = (function(): { Piece }
	local pieces = {
		flat("Road", { 0, 0.01, 0 }, 520, 30, ROAD, { material = "Asphalt" }),
		flat("Curb", { 0, 0.03, -15.2 }, 520, 0.6, { 225, 222, 215 }, { material = "Concrete" }),
		flat("Curb", { 0, 0.03, 15.2 }, 520, 0.6, { 225, 222, 215 }, { material = "Concrete" }),
	}
	for x = -240, 240, 30 do
		table.insert(pieces, flat("Dash", { x, 0.04, 0 }, 9, 0.5, { 240, 206, 90 }))
	end
	return pieces
end)()
-- Zebra stripes across a town road (30 wide). Place at the crossing's middle, between two dashes.
local townZebra: { Piece } = {}
for i = 0, 9 do
	table.insert(townZebra, flat("Stripe", { 0, 0.05, -12.6 + i * 2.8 }, 8, 1.4, LINE))
end
Kits.TownCrosswalk = townZebra

-- A footpath from the street's south gate to the town road: a lighter strip with edges, 8 wide.
-- Place it at the path's middle; it runs 24 along Z.
Kits.GatePath = {
	flat("Path", { 0, 0, 0 }, 8, 24, { 214, 208, 198 }, { material = "Concrete" }),
	block("Edge", { -4.3, 0.15, 0 }, { 0.6, 0.3, 24 }, { 170, 160, 148 }, DECO),
	block("Edge", { 4.3, 0.15, 0 }, { 0.6, 0.3, 24 }, { 170, 160, 148 }, DECO),
}

-- Two brick posts with lamps that frame a gate in the street fence. Place at the gate's middle;
-- the opening is 8 wide along X.
Kits.GatePosts = {
	block("Post", { -4.6, 2.5, 0 }, { 1.2, 5, 1.2 }, { 196, 120, 96 }, { material = "Brick" }),
	block("Post", { 4.6, 2.5, 0 }, { 1.2, 5, 1.2 }, { 196, 120, 96 }, { material = "Brick" }),
	block("Cap", { -4.6, 5.1, 0 }, { 1.5, 0.3, 1.5 }, { 225, 222, 215 }, DECO),
	block("Cap", { 4.6, 5.1, 0 }, { 1.5, 0.3, 1.5 }, { 225, 222, 215 }, DECO),
	ball("Lamp", { -4.6, 5.7, 0 }, 0.9, { 255, 236, 190 }, {
		collide = false,
		material = "Neon",
		light = { range = 12, brightness = 0.6, color = { 255, 226, 180 } },
	}),
	ball("Lamp", { 4.6, 5.7, 0 }, 0.9, { 255, 236, 190 }, { collide = false, material = "Neon" }),
}

-- An invisible wall at the edge of the world so nobody walks (or jumps) off the baseplate.
-- 510 long along X for the north and south edges; TownEdgeSide fits between them (turn it 90).
Kits.TownEdge = {
	block("Edge", { 0, 15, 0 }, { 510, 30, 1 }, WHITE, { transparency = 1, material = "SmoothPlastic" }),
}
Kits.TownEdgeSide = {
	block("Edge", { 0, 15, 0 }, { 508, 30, 1 }, WHITE, { transparency = 1, material = "SmoothPlastic" }),
}

-- Stillwater's billboard (docs/STORY.md): the company moving into Kessler. Calm, pale, a little too
-- clean next to the rest of town. The logo is a flat ring, like a ripple that stopped. Faces +Z.
local CALM = { 222, 230, 236 }
local SLATE = { 70, 90, 110 }
Kits.StillwaterBillboard = {
	post("Leg", { -8, 11, 0 }, 22, 0.8, STEEL, { material = "Metal" }),
	post("Leg", { 8, 11, 0 }, 22, 0.8, STEEL, { material = "Metal" }),
	block("Catwalk", { 0, 21.8, 0.9 }, { 24, 0.2, 1.4 }, STEEL, { collide = false, material = "Metal" }),
	block("Board", { 0, 27, 0 }, { 26, 10, 0.6 }, CALM, {
		material = "SmoothPlastic",
		light = { kind = "Surface", face = "Back", range = 14, brightness = 0.5, color = { 220, 235, 255 } },
	}),
	block("Frame", { 0, 32.15, 0 }, { 26.4, 0.3, 0.8 }, SLATE, DECO),
	block("Frame", { 0, 21.85, 0 }, { 26.4, 0.3, 0.8 }, SLATE, DECO),
	block("Ring", { -8.5, 27, 0.32 }, { 0.1, 6.5, 6.5 }, { 120, 150, 175 }, {
		collide = false,
		shape = "Cylinder",
		rot = { 0, 90, 0 },
	}),
	block("RingHole", { -8.5, 27, 0.38 }, { 0.1, 4.5, 4.5 }, CALM, {
		collide = false,
		shape = "Cylinder",
		rot = { 0, 90, 0 },
	}),
	block("Name", { 3.5, 28.6, 0.33 }, { 15, 3.4, 0.05 }, CALM, {
		collide = false,
		transparency = 1,
		text = { text = "STILLWATER", font = "GothamBlack", color = SLATE },
	}),
	block("Slogan", { 3.5, 25.4, 0.33 }, { 15, 2, 0.05 }, CALM, {
		collide = false,
		transparency = 1,
		text = { text = "Feel less. Live more.", font = "Gotham", color = { 110, 130, 150 } },
	}),
}

-- Act 2 (Logic/Story "storyArcade"): Stillwater bought the arcade's block. A pale banner over the
-- arcade's window and a CLOSED card on its door. Same placement as ArcadeFront, a touch in front of it.
Kits.StillwaterSold = {
	block("Banner", { -3.5, 4.3, 0.22 }, { 6.8, 1.9, 0.12 }, CALM, {
		collide = false,
		rot = { 0, 0, -5 },
		text = { text = "SOLD", font = "GothamBlack", color = SLATE },
	}),
	block("Strip", { -3.5, 2.95, 0.22 }, { 6.8, 0.9, 0.12 }, SLATE, {
		collide = false,
		rot = { 0, 0, -5 },
		text = { text = "STILLWATER CALM CENTER. COMING SOON.", font = "Gotham", color = CALM },
	}),
	block("Closed", { 4, 4.8, 0.16 }, { 2.2, 1, 0.06 }, WHITE, {
		collide = false,
		text = { text = "CLOSED", font = "GothamBlack", color = { 120, 120, 130 } },
	}),
}

-- Act 2 (Logic/Story "storyLibrary"): Ms. Hale's Focus Plan closes the library early. A pale standing
-- sign by Ms. Okafor's book cart and two packing boxes. Faces +Z.
Kits.LibraryClosing = {
	block("Leg", { -1.2, 0.9, 0 }, { 0.15, 1.8, 0.15 }, SLATE, DECO),
	block("Leg", { 1.2, 0.9, 0 }, { 0.15, 1.8, 0.15 }, SLATE, DECO),
	block("Board", { 0, 2.7, 0 }, { 2.9, 1.8, 0.12 }, CALM, {
		collide = false,
		text = { text = "LIBRARY CLOSED FOR REVIEW", font = "GothamBlack", color = SLATE },
	}),
	block("Strip", { 0, 1.55, 0.02 }, { 2.9, 0.5, 0.1 }, SLATE, {
		collide = false,
		text = { text = "FOCUS PLAN. SPONSORED BY STILLWATER.", font = "Gotham", color = CALM },
	}),
	block("Box", { 2.6, 0.6, 0 }, { 1.5, 1.2, 1.2 }, { 196, 160, 110 }, { material = "Fabric" }),
	block("Box", { 2.6, 1.6, 0.05 }, { 1.2, 0.8, 1 }, { 206, 172, 122 }, {
		collide = false,
		material = "Fabric",
		rot = { 0, 12, 0 },
		text = { text = "ARCHIVE", font = "GothamBlack", color = { 90, 70, 50 } },
	}),
}

-- Act 2 (Logic/Story "storyLake"): Stillwater bought the pier and cancelled Lakeday, the summer fair.
-- A pale standing sign by Mrs. Lim's lunch counter, and her rolled-up LIM'S NOODLES banner. Faces +Z.
Kits.LakedayCancelled = {
	block("Leg", { -1.2, 0.9, 0 }, { 0.15, 1.8, 0.15 }, SLATE, DECO),
	block("Leg", { 1.2, 0.9, 0 }, { 0.15, 1.8, 0.15 }, SLATE, DECO),
	block("Board", { 0, 2.7, 0 }, { 2.9, 1.8, 0.12 }, CALM, {
		collide = false,
		text = { text = "LAKEDAY FAIR CANCELLED", font = "GothamBlack", color = SLATE },
	}),
	block("Strip", { 0, 1.55, 0.02 }, { 2.9, 0.5, 0.1 }, SLATE, {
		collide = false,
		text = { text = "THE PIER IS NOW STILLWATER CALM WATERS.", font = "Gotham", color = CALM },
	}),
	block("Banner", { -0.2, 0.25, 0.9 }, { 2.4, 0.5, 0.5 }, { 210, 60, 50 }, {
		collide = false,
		material = "Fabric",
		rot = { 0, 8, 0 },
		text = { text = "LIM'S NOODLES", font = "GothamBlack", color = { 255, 236, 200 } },
	}),
}

-- Act 3 (Logic/Story "storyPale"): Stillwater's One Quiet Night. A pale banner strapped between the
-- billboard's legs, under the catwalk. Same placement as StillwaterBillboard, a touch in front. Faces +Z.
Kits.OneQuietNight = {
	block("Banner", { 0, 18.6, 0.6 }, { 14.6, 3.4, 0.12 }, CALM, {
		collide = false,
		material = "Fabric",
		text = { text = "ONE QUIET NIGHT", font = "GothamBlack", color = SLATE },
	}),
	block("Strip", { 0, 16.2, 0.6 }, { 14.6, 1.4, 0.12 }, SLATE, {
		collide = false,
		material = "Fabric",
		text = { text = "SATURDAY BY THE LAKE. FREE CALM FOR EVERYONE.", font = "Gotham", color = CALM },
	}),
	block("Strap", { -7.6, 17.9, 0.5 }, { 0.6, 5, 0.1 }, SLATE, DECO),
	block("Strap", { 7.6, 17.9, 0.5 }, { 0.6, 5, 0.1 }, SLATE, DECO),
}

-- A bordered lawn. Placements pass w and d by picking the size kit (LawnS/M/L).
local function lawn(w: number, d: number): { Piece }
	local edge = { 170, 160, 148 }
	return {
		flat("Grass", { 0, 0.02, 0 }, w, d, { 112, 176, 96 }, { material = "Grass" }),
		block("Edge", { 0, 0.15, -d / 2 }, { w + 0.8, 0.3, 0.8 }, edge, { material = "Concrete" }),
		block("Edge", { 0, 0.15, d / 2 }, { w + 0.8, 0.3, 0.8 }, edge, { material = "Concrete" }),
		block("Edge", { -w / 2, 0.15, 0 }, { 0.8, 0.3, d }, edge, { material = "Concrete" }),
		block("Edge", { w / 2, 0.15, 0 }, { 0.8, 0.3, d }, edge, { material = "Concrete" }),
	}
end
Kits.LawnWide = lawn(84, 20)
Kits.LawnMid = lawn(60, 20)
Kits.LawnSquare = lawn(40, 30)
Kits.LawnStrip = lawn(40, 14)
-- A plain town building across the road, to frame the world. Accent = wall color.
Kits.TownBuilding = {
	block("Body", { 0, 14, 0 }, { 30, 28, 22 }, { 220, 200, 180 }, { material = "Concrete", accent = true }),
	block("Roof", { 0, 28.5, 0 }, { 31, 1, 23 }, { 120, 110, 110 }, { material = "Concrete" }),
	block("Awning", { 0, 9, -11.8 }, { 22, 0.6, 2.6 }, { 230, 90, 80 }, DECO),
	block(
		"Shopfront",
		{ 0, 4, -11.1 },
		{ 20, 7, 0.4 },
		{ 150, 190, 220 },
		{ material = "Glass", collide = false }
	),
	block(
		"Window",
		{ -8, 16, -11.1 },
		{ 6, 5, 0.4 },
		{ 150, 190, 220 },
		{ material = "Glass", collide = false }
	),
	block(
		"Window",
		{ 8, 16, -11.1 },
		{ 6, 5, 0.4 },
		{ 150, 190, 220 },
		{ material = "Glass", collide = false }
	),
	block(
		"Window",
		{ -8, 23, -11.1 },
		{ 6, 4, 0.4 },
		{ 150, 190, 220 },
		{ material = "Glass", collide = false }
	),
	block(
		"Window",
		{ 8, 23, -11.1 },
		{ 6, 4, 0.4 },
		{ 150, 190, 220 },
		{ material = "Glass", collide = false }
	),
}
Kits.Lawn = {
	flat("Grass", { 0, 0, 0 }, 23, 30, { 120, 186, 100 }, { material = "Grass" }),
}

-- Outside of the school ------------------------------------------------------------------------

-- A window seen from outside (no curtains): glass in a white frame with a sill. Faces +Z.
-- Place it on the outer wall facing with y = the sill height.
Kits.OuterWindow = {
	block("Frame", { 0, 2.4, 0.05 }, { 5, 4.8, 0.1 }, WHITE, { collide = false, material = "Wood" }),
	block("Glass", { 0, 2.4, 0.12 }, { 4.4, 4.2, 0.06 }, { 150, 190, 225 }, {
		collide = false,
		material = "Glass",
		reflectance = 0.2,
	}),
	block("Bar", { 0, 2.4, 0.17 }, { 4.4, 0.2, 0.06 }, WHITE, DECO),
	block(
		"Sill",
		{ 0, -0.1, 0.25 },
		{ 5.6, 0.25, 0.5 },
		{ 225, 222, 215 },
		{ collide = false, material = "Concrete" }
	),
}

-- The school's name on the roof edge, facing +Z. Place it on the roof with y = the roof's top.
Kits.SchoolSign = {
	block("Board", { 0, 1.9, 0.4 }, { 15, 2.6, 0.3 }, { 60, 74, 120 }, {
		collide = false,
		text = { text = "AFTERBELL SCHOOL", font = "FredokaOne", color = { 255, 236, 170 } },
	}),
	block("Leg", { -6, 0.4, 0.2 }, { 0.3, 0.8, 0.3 }, METAL, { collide = false, material = "Metal" }),
	block("Leg", { 6, 0.4, 0.2 }, { 0.3, 0.8, 0.3 }, METAL, { collide = false, material = "Metal" }),
}

-- A canopy over the front door, sticking out toward +Z, with two lamps under it.
Kits.Canopy = {
	block("Canopy", { 0, 9, 1.8 }, { 11, 0.4, 3.6 }, { 60, 74, 120 }, { collide = false }),
	block("Edge", { 0, 8.75, 3.55 }, { 11, 0.6, 0.12 }, { 255, 214, 120 }, DECO),
	ball("Lamp", { -3.5, 8.5, 2 }, 0.6, { 255, 236, 190 }, {
		collide = false,
		material = "Neon",
		light = { range = 12, brightness = 0.7, color = { 255, 226, 180 } },
	}),
	ball("Lamp", { 3.5, 8.5, 2 }, 0.6, { 255, 236, 190 }, { collide = false, material = "Neon" }),
}

-- Underside rooms (Logic/UndersideDecor puts these in each room's corners and on its walls) ------
-- Corner kits stand on the floor and fit in a 4 by 4 square; +Z faces the middle of the room.
-- Wall kits hang on a wall, +Z into the room. Accent colors come from Data/UndersideDecor.

-- World 1, the After-Party.
local balloons: { Piece } = {
	block("Weight", { 0, 0.3, 0 }, { 0.8, 0.6, 0.8 }, { 250, 214, 90 }, { material = "Metal" }),
}
for i, b in { { -0.9, 6.2, 0.2 }, { 0.8, 6.8, -0.3 }, { 0.1, 7.8, 0.6 }, { -0.4, 5.4, -0.8 } } do
	table.insert(
		balloons,
		block("String", { b[1] / 2, b[2] / 2, b[3] / 2 }, { 0.05, b[2] - 0.5, 0.05 }, WHITE, DECO)
	)
	table.insert(
		balloons,
		ball(
			"Balloon",
			b,
			1.6,
			BOOKS[i * 2 % #BOOKS + 1],
			{ collide = false, reflectance = 0.15, accent = i == 1 }
		)
	)
end
Kits.BalloonBunch = balloons

Kits.SpeakerStack = {
	block("Speaker", { 0, 1.5, 0 }, { 3, 3, 2.4 }, { 40, 36, 52 }),
	block("Speaker", { 0, 4.1, 0.1 }, { 2.4, 2.2, 2 }, { 40, 36, 52 }),
	block(
		"Cone",
		{ 0, 1.5, 1.21 },
		{ 0.1, 2, 2 },
		{ 90, 90, 100 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block(
		"Cone",
		{ 0, 4.1, 1.11 },
		{ 0.1, 1.4, 1.4 },
		{ 90, 90, 100 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block(
		"Glow",
		{ 0, 0.25, 1.22 },
		{ 2.6, 0.2, 0.06 },
		{ 255, 90, 200 },
		{ collide = false, material = "Neon", accent = true }
	),
	-- A tiny Stillwater ring on the top speaker (docs/STORY.md: the first hint who's behind this).
	block(
		"Logo",
		{ 0.75, 4.9, 1.12 },
		{ 0.05, 0.45, 0.45 },
		{ 200, 210, 220 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
	block(
		"LogoHole",
		{ 0.75, 4.9, 1.14 },
		{ 0.05, 0.28, 0.28 },
		{ 40, 36, 52 },
		{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
	),
}

-- Grey jars (docs/STORY.md): a crate of glass jars with grey fog swirling inside, each with a Stillwater
-- ring label. Someone has been bottling the feelings down here. Shows up in every world's corners.
local jars: { Piece } = {
	block("Crate", { 0, 0.6, 0 }, { 3.4, 1.2, 2.4 }, { 150, 150, 156 }, { material = "WoodPlanks" }),
}
for i, j in { { -0.9, 0.5, 1.7 }, { 0.9, 0.5, 1.5 }, { 0, -0.5, 2 }, { 1.4, 3.3, 0.9 } } do
	local x, z, h = j[1], j[2], j[3]
	local y = if i == 4 then 0 else 1.2
	if i == 4 then
		x, z = 2.5, 0.6 -- one jar on the floor beside the crate
	end
	table.insert(
		jars,
		post(
			"Jar",
			{ x, y + h / 2, z },
			h,
			1.1,
			{ 200, 215, 225 },
			{ material = "Glass", transparency = 0.5 }
		)
	)
	table.insert(jars, post("Lid", { x, y + h + 0.1, z }, 0.2, 1.15, { 110, 115, 125 }, DECO))
	table.insert(
		jars,
		ball("Fog", { x, y + h * 0.45, z }, 0.75, { 150, 150, 160 }, { collide = false, material = "Neon" })
	)
end
Kits.GreyJars = jars

Kits.PartyTable = {
	post("Top", { 0, 2.6, 0 }, 0.2, 3.4, WHITE, {}),
	post("Stem", { 0, 1.25, 0 }, 2.5, 0.4, STEEL, { material = "Metal" }),
	post("Cake", { 0, 3.1, 0 }, 0.8, 1.6, { 250, 214, 230 }, DECO),
	post("Icing", { 0, 3.55, 0 }, 0.1, 1.65, { 255, 120, 180 }, { collide = false, accent = true }),
	block("Candle", { 0, 3.9, 0 }, { 0.12, 0.6, 0.12 }, { 120, 200, 255 }, DECO),
	ball("Flame", { 0, 4.3, 0 }, 0.22, { 255, 200, 80 }, { collide = false, material = "Neon" }),
	post("Cup", { 1.1, 2.95, 0.6 }, 0.5, 0.4, { 255, 90, 120 }, DECO),
	post("Cup", { -1.1, 2.95, 0.5 }, 0.5, 0.4, { 90, 200, 255 }, DECO),
}

Kits.GiftPile = {
	block("Gift", { -0.6, 0.8, 0 }, { 1.8, 1.6, 1.8 }, { 255, 120, 180 }, { accent = true }),
	block("Ribbon", { -0.6, 0.8, 0 }, { 1.85, 1.65, 0.3 }, { 250, 220, 90 }, DECO),
	block("Gift", { 0.9, 0.6, 0.4 }, { 1.3, 1.2, 1.3 }, { 120, 200, 255 }),
	block("Ribbon", { 0.9, 0.6, 0.4 }, { 0.25, 1.25, 1.35 }, WHITE, DECO),
	block(
		"Gift",
		{ -0.4, 2.1, -0.1 },
		{ 1.1, 1, 1.1 },
		{ 190, 150, 250 },
		{ collide = false, rot = { 0, 20, 0 } }
	),
	ball("Bow", { -0.4, 2.75, -0.1 }, 0.5, { 250, 220, 90 }, DECO),
}

local bunting: { Piece } = {
	block("Cord", { 0, 0, 0.1 }, { 10, 0.08, 0.08 }, WHITE, DECO),
}
for i = 0, 8 do
	table.insert(
		bunting,
		block(
			"Flag",
			{ -4.4 + i * 1.1, -0.45, 0.12 },
			{ 0.6, 0.6, 0.05 },
			BOOKS[i % #BOOKS + 1],
			{ collide = false, rot = { 0, 0, 45 } }
		)
	)
end
Kits.Bunting = bunting

Kits.DiscoLight = {
	block("Bracket", { 0, 0, 0.3 }, { 0.3, 0.3, 0.6 }, METAL, { collide = false, material = "Metal" }),
	ball("Ball", { 0, -0.6, 0.7 }, 1.2, STEEL, {
		collide = false,
		material = "Metal",
		reflectance = 0.5,
		light = { range = 14, brightness = 1, color = { 255, 120, 220 } },
	}),
}

Kits.PartySign = {
	block("Sign", { 0, 0, 0.08 }, { 6, 1.6, 0.12 }, { 255, 90, 170 }, {
		collide = false,
		material = "Neon",
		accent = true,
		text = { text = "PARTY!", font = "FredokaOne", color = WHITE },
	}),
}

-- World 2, the Endless Exam.
Kits.DeskStack = {
	block("Desk", { 0, 1.4, 0 }, { 3.4, 0.25, 2.2 }, WOOD, { material = "Wood" }),
	block("Legs", { 0, 0.65, 0 }, { 3, 1.3, 1.8 }, METAL, { material = "Metal", transparency = 0.6 }),
	block(
		"Desk",
		{ 0.1, 2.75, 0.1 },
		{ 3.4, 0.25, 2.2 },
		WOOD,
		{ collide = false, material = "Wood", rot = { 0, 12, 0 } }
	),
	block(
		"Legs",
		{ 0.1, 2.05, 0.1 },
		{ 3, 1.15, 1.8 },
		METAL,
		{ collide = false, material = "Metal", transparency = 0.6, rot = { 0, 12, 0 } }
	),
	block("Paper", { -0.4, 2.92, 0.3 }, { 1, 0.06, 1.3 }, WHITE, { collide = false, rot = { 0, -10, 0 } }),
	block("Grade", { -0.4, 2.96, 0.3 }, { 0.6, 0.02, 0.6 }, WHITE, {
		collide = false,
		transparency = 1,
		text = { text = "A+", font = "PatrickHand", color = { 222, 60, 60 }, face = "Top" },
	}),
}

Kits.GiantPencil = {
	block("Body", { 0, 3.2, 0 }, { 5, 1, 1 }, { 246, 196, 72 }, { shape = "Cylinder", rot = { 0, 0, 90 } }),
	block(
		"Band",
		{ 0, 5.95, 0 },
		{ 0.5, 1.05, 1.05 },
		STEEL,
		{ collide = false, shape = "Cylinder", material = "Metal", rot = { 0, 0, 90 } }
	),
	block(
		"Eraser",
		{ 0, 6.6, 0 },
		{ 0.8, 1, 1 },
		{ 250, 160, 190 },
		{ collide = false, shape = "Cylinder", rot = { 0, 0, 90 } }
	),
	block("Wood", { 0, 0.5, 0 }, { 0.8, 0.8, 0.8 }, { 236, 200, 150 }, { shape = "Ball" }),
	block("Tip", { 0, 0.15, 0 }, { 0.35, 0.35, 0.35 }, { 50, 50, 60 }, { collide = false, shape = "Ball" }),
}

local papers: { Piece } = {}
for i = 0, 5 do
	table.insert(
		papers,
		block(
			"Sheets",
			{ (i % 2) * 0.2 - 0.1, 0.25 + i * 0.5, 0 },
			{ 2.2, 0.5, 1.6 },
			if i % 2 == 0 then WHITE else { 236, 236, 228 },
			{ collide = i < 3, rot = { 0, (i * 23) % 30 - 15, 0 } }
		)
	)
end
table.insert(papers, block("Sheets", { 1.6, 0.25, 0.6 }, { 2, 0.5, 1.5 }, WHITE, { rot = { 0, 30, 0 } }))
Kits.PaperPile = papers

local tower: { Piece } = {}
for i = 0, 7 do
	table.insert(
		tower,
		block(
			"Book",
			{ 0, 0.2 + i * 0.4, 0 },
			{ 2.2 - (i % 3) * 0.2, 0.4, 1.6 },
			BOOKS[i % #BOOKS + 1],
			{ collide = i < 4, rot = { 0, (i * 37) % 40 - 20, 0 } }
		)
	)
end
Kits.BookTower = tower

Kits.MiniBoard = {
	block("Board", { 0, 0, 0.08 }, { 6, 3, 0.15 }, { 40, 70, 55 }, {
		collide = false,
		text = { text = "2 + 2 = ?\nShow your work!", font = "PatrickHand", color = WHITE },
	}),
	block("Frame", { 0, -1.6, 0.2 }, { 6.3, 0.2, 0.4 }, WOOD_DARK, { collide = false, material = "Wood" }),
	block("Frame", { 0, 1.6, 0.14 }, { 6.3, 0.2, 0.25 }, WOOD_DARK, { collide = false, material = "Wood" }),
}

Kits.StarPoster = {
	block("Paper", { 0, 0, 0.06 }, { 3, 3.6, 0.1 }, { 250, 230, 140 }, {
		collide = false,
		accent = true,
		text = { text = "★\nTRY YOUR BEST", font = "FredokaOne", color = { 40, 70, 55 } },
	}),
}

Kits.QuietSign = {
	block("Sign", { 0, 0, 0.06 }, { 4.4, 1.4, 0.1 }, WHITE, {
		collide = false,
		text = { text = "QUIET PLEASE", font = "GothamBlack", color = { 40, 70, 55 } },
	}),
}

-- World 3, the Big Stage.
Kits.SpotlightStand = {
	block(
		"Leg",
		{ -0.6, 1.3, -0.4 },
		{ 0.15, 2.8, 0.15 },
		METAL,
		{ collide = false, material = "Metal", rot = { -10, 0, 15 } }
	),
	block(
		"Leg",
		{ 0.6, 1.3, -0.4 },
		{ 0.15, 2.8, 0.15 },
		METAL,
		{ collide = false, material = "Metal", rot = { -10, 0, -15 } }
	),
	block(
		"Leg",
		{ 0, 1.3, 0.6 },
		{ 0.15, 2.8, 0.15 },
		METAL,
		{ collide = false, material = "Metal", rot = { 15, 0, 0 } }
	),
	post("Pole", { 0, 2.6, 0 }, 1.6, 0.25, METAL, { material = "Metal" }),
	block(
		"Lamp",
		{ 0, 3.7, 0.3 },
		{ 1.3, 1.3, 1.8 },
		{ 40, 40, 48 },
		{ collide = false, material = "Metal", rot = { -20, 0, 0 } }
	),
	block("Lens", { 0, 3.4, 1.15 }, { 0.1, 1, 1 }, { 255, 245, 210 }, {
		collide = false,
		shape = "Cylinder",
		material = "Neon",
		rot = { 0, 90, -20 },
		light = { range = 16, brightness = 1.2, color = { 255, 240, 210 } },
	}),
}

local rack: { Piece } = {
	block("Bar", { 0, 5, 0 }, { 4, 0.2, 0.2 }, STEEL, { collide = false, material = "Metal" }),
	block("Side", { -1.9, 2.5, 0 }, { 0.2, 5, 0.2 }, STEEL, { material = "Metal" }),
	block("Side", { 1.9, 2.5, 0 }, { 0.2, 5, 0.2 }, STEEL, { material = "Metal" }),
	block("Foot", { -1.9, 0.1, 0 }, { 0.3, 0.2, 1.6 }, STEEL, { collide = false, material = "Metal" }),
	block("Foot", { 1.9, 0.1, 0 }, { 0.3, 0.2, 1.6 }, STEEL, { collide = false, material = "Metal" }),
}
for i, c in { { 200, 40, 60 }, { 250, 214, 90 }, { 90, 120, 220 }, { 120, 200, 140 }, { 240, 240, 245 } } do
	table.insert(
		rack,
		block(
			"Costume",
			{ -1.5 + (i - 1) * 0.75, 3.5, 0 },
			{ 0.5, 2.8, 1.3 },
			c,
			{ collide = false, material = "Fabric" }
		)
	)
end
Kits.CostumeRack = rack

Kits.PropTrunk = {
	block("Trunk", { 0, 0.9, 0 }, { 3, 1.8, 1.8 }, { 120, 60, 40 }, { material = "Wood" }),
	block("Band", { 0, 0.9, 0 }, { 3.05, 0.3, 1.85 }, GOLD, { collide = false, material = "Metal" }),
	block(
		"Lid",
		{ 0, 2.1, -0.5 },
		{ 3, 0.2, 1.8 },
		{ 120, 60, 40 },
		{ collide = false, material = "Wood", rot = { -60, 0, 0 } }
	),
	ball("Crown", { -0.6, 2, 0.1 }, 0.8, GOLD, { collide = false, material = "Metal" }),
	block(
		"Cane",
		{ 0.8, 2.3, 0 },
		{ 0.15, 1.6, 0.15 },
		{ 30, 30, 40 },
		{ collide = false, rot = { 0, 0, -25 } }
	),
	block(
		"Scarf",
		{ 0.2, 1.85, 0.85 },
		{ 1.4, 0.2, 0.3 },
		{ 200, 40, 60 },
		{ collide = false, material = "Fabric", accent = true }
	),
}

local seats: { Piece } = {}
for _, x in { -1, 1 } do
	table.insert(
		seats,
		block(
			"Seat",
			{ x, 1.2, 0.2 },
			{ 1.7, 0.4, 1.6 },
			{ 170, 30, 50 },
			{ material = "Fabric", accent = true }
		)
	)
	table.insert(
		seats,
		block(
			"Back",
			{ x, 2.3, -0.55 },
			{ 1.7, 2, 0.3 },
			{ 170, 30, 50 },
			{ material = "Fabric", accent = true }
		)
	)
	table.insert(seats, block("Base", { x, 0.5, 0 }, { 1.5, 1, 1.2 }, { 40, 30, 36 }, {}))
end
Kits.TheaterSeats = seats

Kits.WallCurtain = {
	block(
		"Drape",
		{ -1.6, 0, 0.3 },
		{ 2.6, 9, 0.5 },
		{ 170, 30, 50 },
		{ collide = false, material = "Fabric", accent = true }
	),
	block(
		"Drape",
		{ 1.6, 0, 0.3 },
		{ 2.6, 9, 0.5 },
		{ 170, 30, 50 },
		{ collide = false, material = "Fabric", accent = true }
	),
	block("Valance", { 0, 4.2, 0.55 }, { 7, 1, 0.4 }, GOLD, { collide = false, material = "Fabric" }),
	block("Tieback", { -1.6, -1, 0.6 }, { 2.7, 0.3, 0.2 }, GOLD, DECO),
	block("Tieback", { 1.6, -1, 0.6 }, { 2.7, 0.3, 0.2 }, GOLD, DECO),
}

Kits.DressingStar = {
	block("Door", { 0, 0, 0.06 }, { 2.6, 2.6, 0.1 }, WHITE, {
		collide = false,
		transparency = 1,
		text = { text = "★", font = "GothamBlack", color = GOLD },
	}),
}

Kits.ShowPoster = {
	block("Paper", { 0, 0, 0.06 }, { 3.2, 4.4, 0.1 }, { 245, 240, 230 }, {
		collide = false,
		text = { text = "TONIGHT!\nThe Big Show", font = "FredokaOne", color = { 170, 30, 50 } },
	}),
	block("Frame", { 0, 0, 0.03 }, { 3.6, 4.8, 0.06 }, GOLD, { collide = false, material = "Metal" }),
}

-- World 4, the Dark Arcade. Navy cabinets with the power cut, amber coin slots, a few blue screens.
local ARC_NAVY = { 30, 34, 70 }
local ARC_AMBER = { 255, 160, 50 }
local ARC_BLUE = { 90, 190, 255 }

-- A switched-off arcade cabinet. Its screen still glows a little blue.
local function cabinet(screen: { number }): { Piece }
	return {
		block("Cabinet", { 0, 2.8, -0.2 }, { 2.6, 5.6, 2 }, ARC_NAVY),
		block("Screen", { 0, 3.9, 0.82 }, { 2.1, 1.6, 0.06 }, screen, {
			collide = false,
			material = "Neon",
			transparency = 0.35,
			accent = true,
		}),
		block(
			"Deck",
			{ 0, 2.5, 1 },
			{ 2.6, 0.3, 0.9 },
			{ 50, 56, 96 },
			{ collide = false, rot = { 15, 0, 0 } }
		),
		block(
			"Marquee",
			{ 0, 5.4, 0.6 },
			{ 2.6, 0.6, 0.2 },
			ARC_AMBER,
			{ collide = false, material = "Neon" }
		),
		block(
			"Slot",
			{ 0, 1.2, 0.82 },
			{ 0.6, 0.2, 0.06 },
			ARC_AMBER,
			{ collide = false, material = "Neon" }
		),
	}
end
Kits.ArcadeCabinet = cabinet(ARC_BLUE)

-- A heap of prize tickets spilling off a spool.
local tickets: { Piece } = {
	post("Spool", { 0, 0.9, 0 }, 1.8, 1.6, ARC_AMBER, { material = "Fabric" }),
	post("SpoolCore", { 0, 1.85, 0 }, 0.1, 0.6, ARC_NAVY, DECO),
}
for i, t in { { 1.2, 0.3, 20 }, { -1.1, 0.5, -35 }, { 0.6, -1.2, 70 }, { -0.4, 1.3, 5 } } do
	local strip = block(
		"Ticket",
		{ t[1], 0.08 + i * 0.03, t[2] },
		{ 1.8, 0.06, 0.6 },
		ARC_AMBER,
		{ collide = false, material = "Fabric" }
	)
	strip.rot = { 0, t[3], 0 }
	table.insert(tickets, strip)
end
Kits.TicketPile = tickets

-- A pile of prize plushies nobody won.
local plush: { Piece } = {}
for i, b in
	{
		{ 0, 0.9, 0, 1.8, { 250, 170, 200 } },
		{ 1.2, 0.7, 0.6, 1.4, { 160, 230, 170 } },
		{ -1.1, 0.7, 0.5, 1.4, ARC_BLUE },
		{ 0.2, 2, 0.2, 1.2, { 255, 214, 120 } },
	}
do
	table.insert(
		plush,
		ball("Plush", { b[1], b[2], b[3] }, b[4], b[5], { material = "Fabric", accent = i == 1 })
	)
end
Kits.PlushPile = plush

-- Wall kits.
Kits.InsertCoin = {
	block("Sign", { 0, 0, 0.1 }, { 4.6, 1.2, 0.15 }, ARC_AMBER, {
		collide = false,
		material = "Neon",
		accent = true,
		text = { text = "INSERT COIN", font = "LuckiestGuy", color = ARC_NAVY },
	}),
}

Kits.HighScorePoster = {
	block("Paper", { 0, 0, 0.06 }, { 3.2, 4, 0.1 }, { 14, 18, 40 }, {
		collide = false,
		text = { text = "HI SCORE\nAAA 99999\n???\n???", font = "Code", color = { 160, 255, 120 } },
	}),
	block("Frame", { 0, 0, 0.03 }, { 3.6, 4.4, 0.06 }, ARC_BLUE, { collide = false, material = "Neon" }),
}

Kits.PixelArrow = {
	block("Stem", { -0.6, 0, 0.1 }, { 2.4, 0.6, 0.12 }, ARC_BLUE, { collide = false, material = "Neon" }),
	block("Head", { 0.9, 0.45, 0.1 }, { 0.6, 0.6, 0.12 }, ARC_BLUE, { collide = false, material = "Neon" }),
	block("Head", { 0.9, -0.45, 0.1 }, { 0.6, 0.6, 0.12 }, ARC_BLUE, { collide = false, material = "Neon" }),
	block("Tip", { 1.5, 0, 0.1 }, { 0.6, 0.6, 0.12 }, ARC_BLUE, { collide = false, material = "Neon" }),
}

-- World 5, the Library Archive. Oxblood shelves, brass lamps, archive boxes, dust like lavender snow.
local LIB_OX = { 96, 30, 44 }
local LIB_BRASS = { 240, 200, 120 }
local LIB_GREEN = { 70, 170, 110 }
local LIB_DUST = { 190, 170, 255 }
local LIB_BOX = { 196, 160, 110 }

-- A tall shelf, half emptied: a few books left on each row, the rest already boxed. Back to the wall (-Z).
local function archiveShelf(): { Piece }
	local out: { Piece } = {
		block("Case", { 0, 3.6, -0.4 }, { 3.4, 7.2, 1.6 }, LIB_OX, { material = "Wood" }),
		block("Back", { 0, 3.6, -1.15 }, { 3.4, 7.2, 0.1 }, { 60, 18, 28 }, DECO),
	}
	for row = 0, 3 do
		for b = 0, 3 do
			if (row + b) % 3 ~= 0 then
				table.insert(
					out,
					block(
						"Book",
						{ -1.2 + b * 0.8, 1 + row * 1.75, 0.45 },
						{ 0.55, 1.3, 0.1 },
						BOOKS[(row * 4 + b) % #BOOKS + 1],
						{ collide = false, accent = row == 1 and b == 1 }
					)
				)
			end
		end
	end
	return out
end
Kits.ArchiveShelf = archiveShelf()

-- Packing boxes marked ARCHIVE, one tipped open with books spilling out.
Kits.ArchiveBoxes = {
	block("Box", { -0.6, 0.8, -0.4 }, { 2.2, 1.6, 1.8 }, LIB_BOX, { material = "Fabric" }),
	block("Box", { -0.5, 2.25, -0.4 }, { 1.8, 1.3, 1.5 }, { 206, 172, 122 }, {
		collide = false,
		material = "Fabric",
		rot = { 0, 10, 0 },
		text = { text = "ARCHIVE", font = "GothamBlack", color = { 90, 70, 50 } },
	}),
	block(
		"Open",
		{ 1.3, 0.6, 0.6 },
		{ 1.6, 1.2, 1.4 },
		LIB_BOX,
		{ material = "Fabric", rot = { 0, -20, 0 } }
	),
	block("Book", { 1.4, 0.15, 1.8 }, { 1, 0.25, 1.3 }, BOOKS[1], { collide = false, rot = { 0, 30, 0 } }),
	block("Book", { 0.6, 0.15, 1.6 }, { 1, 0.25, 1.3 }, BOOKS[3], { collide = false, rot = { 0, -15, 0 } }),
}

-- A tall brass floor lamp with a green glass shade. It still glows.
Kits.ArchiveLamp = {
	post("Base", { 0, 0.15, 0 }, 0.3, 1.6, LIB_BRASS, { material = "Metal" }),
	post("Pole", { 0, 3, 0 }, 5.6, 0.25, LIB_BRASS, { material = "Metal" }),
	block("Shade", { 0, 5.9, 0.3 }, { 2, 0.8, 1.2 }, LIB_GREEN, {
		collide = false,
		material = "Glass",
		transparency = 0.2,
	}),
	block("Bulb", { 0, 5.4, 0.3 }, { 1.6, 0.25, 0.8 }, { 255, 236, 170 }, {
		collide = false,
		material = "Neon",
		accent = true,
		light = { range = 16, brightness = 0.8, color = { 255, 220, 160 } },
	}),
}

-- A wobbly tower of books nobody will read again, a little grey dust on top.
local bookPile: { Piece } = {}
for i = 0, 5 do
	table.insert(
		bookPile,
		block(
			"Book",
			{ (i % 2) * 0.2 - 0.1, 0.2 + i * 0.4, 0 },
			{ 2.2 - (i % 3) * 0.2, 0.4, 1.6 },
			BOOKS[(i + 2) % #BOOKS + 1],
			{ collide = i < 3, rot = { 0, (i * 23) % 40 - 20, 0 } }
		)
	)
end
table.insert(
	bookPile,
	ball("Dust", { 0, 2.7, 0 }, 0.6, LIB_DUST, { collide = false, material = "Neon", transparency = 0.5 })
)
Kits.BookPile = bookPile

-- Wall kits.
Kits.ShushSign = {
	block("Sign", { 0, 0, 0.1 }, { 4.6, 1.3, 0.15 }, LIB_BRASS, {
		collide = false,
		material = "Metal",
		accent = true,
		text = { text = "SHHH. QUIET, PLEASE.", font = "GothamBlack", color = LIB_OX },
	}),
}

Kits.ReadPoster = {
	block("Paper", { 0, 0, 0.06 }, { 3, 4, 0.1 }, { 245, 232, 204 }, {
		collide = false,
		accent = true,
		text = { text = "READ!\nevery book\nis a door", font = "FredokaOne", color = LIB_OX },
	}),
	block("Frame", { 0, 0, 0.03 }, { 3.4, 4.4, 0.06 }, LIB_BRASS, { collide = false, material = "Metal" }),
}

Kits.DueSlips = {
	block(
		"Board",
		{ 0, 0, 0.05 },
		{ 3.6, 2.8, 0.1 },
		{ 140, 96, 62 },
		{ collide = false, material = "Wood" }
	),
	block("Slip", { -0.9, 0.5, 0.12 }, { 1.2, 1.4, 0.04 }, WHITE, {
		collide = false,
		text = { text = "DUE\nNEVER", font = "Code", color = { 235, 80, 90 } },
	}),
	block("Slip", { 0.8, 0.3, 0.12 }, { 1.2, 1.4, 0.04 }, { 255, 240, 190 }, {
		collide = false,
		rot = { 0, 0, 8 },
		text = { text = "RETURN\nTO\nARCHIVE", font = "Code", color = LIB_OX },
	}),
	block("Slip", { 0, -0.8, 0.12 }, { 1.2, 0.9, 0.04 }, WHITE, {
		collide = false,
		rot = { 0, 0, -6 },
		text = { text = "OVERDUE", font = "Code", color = { 235, 80, 90 } },
	}),
}

-- World 6, the Still Lake. The Lakeday fair that never happened, frozen on water flat as glass.
local LAKE_WATER = { 60, 110, 124 }
local LAKE_DEEP = { 22, 40, 48 }
local LAKE_TEAL = { 120, 220, 230 }
local LAKE_ORANGE = { 255, 170, 80 }
local LAKE_RED = { 255, 110, 120 }
local LAKE_WOOD = { 120, 96, 80 }
local LAKE_PAPER = { 236, 226, 206 }

-- A fair stall that never opened: counter, shutter down, striped awning. Back to the wall (-Z).
local fairStall: { Piece } = {
	block("Counter", { 0, 1.2, -0.2 }, { 3.4, 2.4, 1.4 }, LAKE_WOOD, { material = "Wood" }),
	block("Shutter", { 0, 1.3, 0.53 }, { 3.1, 1.8, 0.06 }, { 200, 210, 214 }, {
		collide = false,
		material = "Metal",
		text = { text = "CLOSED", font = "GothamBlack", color = SLATE },
	}),
	block("Post", { -1.55, 2.8, -0.8 }, { 0.2, 5.6, 0.2 }, LAKE_WOOD, DECO),
	block("Post", { 1.55, 2.8, -0.8 }, { 0.2, 5.6, 0.2 }, LAKE_WOOD, DECO),
}
for i = 0, 3 do
	table.insert(
		fairStall,
		block(
			"Awning",
			{ -1.275 + i * 0.85, 5.5, -0.2 },
			{ 0.85, 0.2, 1.8 },
			if i % 2 == 0 then LAKE_RED else CREAM,
			{ collide = false, material = "Fabric", accent = i % 2 == 0, rot = { -12, 0, 0 } }
		)
	)
end
Kits.FairStall = fairStall

-- A lantern pole with paper lanterns that never got lit. The lowest one has started to glow again.
Kits.LanternPost = {
	post("Base", { 0, 0.15, 0 }, 0.3, 1.4, LAKE_DEEP, { material = "Metal" }),
	post("Pole", { 0, 3, 0 }, 6, 0.25, LAKE_WOOD, { material = "Wood" }),
	block("Arm", { 0.6, 5.8, 0 }, { 1.4, 0.15, 0.15 }, LAKE_WOOD, DECO),
	block("Arm", { -0.6, 4.6, 0 }, { 1.4, 0.15, 0.15 }, LAKE_WOOD, DECO),
	ball(
		"Lantern",
		{ 1.1, 5.1, 0 },
		1,
		LAKE_PAPER,
		{ collide = false, material = "Fabric", transparency = 0.1 }
	),
	ball("Lantern", { -1.1, 3.9, 0 }, 1, LAKE_ORANGE, {
		collide = false,
		material = "Neon",
		accent = true,
		transparency = 0.2,
		light = { range = 14, brightness = 0.7, color = LAKE_ORANGE },
	}),
}

-- A barnacled mooring post with a coil of rope that never tied anything.
Kits.MooringPost = {
	post("Post", { 0, 1.6, 0 }, 3.2, 1.1, LAKE_WOOD, { material = "Wood" }),
	post("Cap", { 0, 3.25, 0 }, 0.15, 1.2, LAKE_DEEP, DECO),
	post("Rope", { 0, 1.4, 0 }, 0.5, 1.4, { 210, 190, 150 }, { collide = false, material = "Fabric" }),
	ball("Barnacle", { 0.5, 0.5, 0.2 }, 0.35, { 200, 210, 214 }, DECO),
	ball("Barnacle", { -0.3, 0.8, 0.5 }, 0.3, { 200, 210, 214 }, DECO),
	ball("Barnacle", { 0.2, 2.3, 0.5 }, 0.25, LAKE_TEAL, { collide = false, accent = true }),
}

-- A heap of deflated duck floaties nobody blew up for the fair.
Kits.FloatiePile = {
	post("Ring", { -0.4, 0.15, -0.2 }, 0.3, 2.2, { 255, 214, 80 }, DECO),
	ball("Head", { -1.2, 0.4, 0.4 }, 0.7, { 255, 214, 80 }, DECO),
	block("Beak", { -1.4, 0.4, 0.8 }, { 0.3, 0.15, 0.3 }, LAKE_ORANGE, DECO),
	post("Ring", { 0.7, 0.42, 0.3 }, 0.25, 1.9, LAKE_RED, { collide = false, accent = true }),
	ball("Head", { 1.4, 0.7, 0.9 }, 0.6, LAKE_RED, { collide = false, accent = true }),
	post("Ring", { 0.2, 0.15, 1.2 }, 0.3, 1.4, LAKE_TEAL, DECO),
}

-- Wall kits.
Kits.NoSwimSign = {
	block("Sign", { 0, 0, 0.08 }, { 4, 2.2, 0.15 }, CALM, {
		collide = false,
		text = { text = "NO SWIMMING\nNO SPLASHING\nSTAY CALM", font = "GothamBlack", color = SLATE },
	}),
	block("Strip", { 0, -1.35, 0.08 }, { 4, 0.5, 0.15 }, SLATE, {
		collide = false,
		accent = true,
		text = { text = "STILLWATER CALM WATERS", font = "Gotham", color = CALM },
	}),
}

Kits.LakedayPoster = {
	block("Paper", { 0, 0, 0.06 }, { 3, 4, 0.1 }, LAKE_PAPER, {
		collide = false,
		accent = true,
		text = { text = "LAKEDAY!\nrides\nlanterns\nnoodles", font = "FredokaOne", color = { 40, 80, 96 } },
	}),
	block("Cancelled", { 0, 0.2, 0.13 }, { 3.6, 0.6, 0.04 }, SLATE, {
		collide = false,
		rot = { 0, 0, 18 },
		text = { text = "CANCELLED", font = "GothamBlack", color = CALM },
	}),
}

local lanternString: { Piece } = {
	block("Line", { 0, 0.3, 0.1 }, { 7, 0.06, 0.06 }, LAKE_DEEP, DECO),
}
for i = -3, 3 do
	local lit = i == 0
	table.insert(
		lanternString,
		ball(
			"Lantern",
			{ i * 1.05, -0.15 - (3 - math.abs(i)) * 0.08, 0.35 },
			0.6,
			if lit then LAKE_ORANGE else LAKE_PAPER,
			{ collide = false, material = if lit then "Neon" else "Fabric", accent = lit }
		)
	)
end
Kits.LanternString = lanternString

-- World 7, the Blank Canvas. Ms. Hale's old art room, turning into a tidy grey office.
local OFF_GREY = { 130, 134, 142 }
local OFF_DARK = { 70, 72, 80 }
local OFF_CANVAS = { 214, 214, 208 }
local OFF_TEAL = { 70, 220, 200 }
local OFF_GOLD = { 240, 200, 90 }
local OFF_RED = { 235, 80, 90 }
local OFF_WOOD = { 170, 110, 70 }

-- An easel with a canvas painted over in grey. A teal splash is coming back through. Back to the wall (-Z).
Kits.GreyEasel = {
	block("Leg", { -1, 2.6, 0 }, { 0.25, 5.2, 0.25 }, OFF_WOOD, { material = "Wood", rot = { 0, 0, -8 } }),
	block("Leg", { 1, 2.6, 0 }, { 0.25, 5.2, 0.25 }, OFF_WOOD, { material = "Wood", rot = { 0, 0, 8 } }),
	block("Leg", { 0, 2.6, -0.8 }, { 0.25, 5.2, 0.25 }, OFF_WOOD, { material = "Wood", rot = { 14, 0, 0 } }),
	block("Ledge", { 0, 2, 0.15 }, { 2.4, 0.2, 0.5 }, OFF_WOOD, DECO),
	block("Canvas", { 0, 3.6, 0.2 }, { 2.6, 3, 0.15 }, OFF_CANVAS, DECO),
	block("Splash", { 0.4, 3.3, 0.3 }, { 1.2, 0.9, 0.04 }, OFF_TEAL, {
		collide = false,
		material = "Neon",
		accent = true,
		rot = { 0, 0, 20 },
	}),
}

-- A grey filing cabinet. The top drawer is stuck open, stuffed with rolled-up paintings.
local filingCabinet: { Piece } = {
	block("Cabinet", { 0, 2.3, -0.2 }, { 2.2, 4.6, 2 }, OFF_GREY, { material = "Metal" }),
}
for i = 0, 2 do
	table.insert(
		filingCabinet,
		block("Drawer", { 0, 0.9 + i * 1.45, 0.82 }, { 1.9, 1.2, 0.06 }, { 150, 154, 162 }, DECO)
	)
	table.insert(
		filingCabinet,
		block("Handle", { 0, 1.2 + i * 1.45, 0.88 }, { 0.7, 0.12, 0.08 }, OFF_GOLD, DECO)
	)
end
for i, c in { { 255, 120, 90 }, OFF_TEAL, { 255, 210, 90 } } do
	table.insert(
		filingCabinet,
		post(
			"Rolled",
			{ -0.6 + (i - 1) * 0.6, 5.2, -0.2 },
			1.4,
			0.4,
			c,
			{ collide = false, material = "Fabric", accent = i == 2 }
		)
	)
end
Kits.FilingCabinet = filingCabinet

-- One of the identical desks: a paper stack, an APPROVED stamp and an empty chair pushed in.
Kits.OfficeDesk = {
	block("Top", { 0, 2.2, -0.4 }, { 3.4, 0.2, 1.8 }, { 110, 112, 122 }),
	block("Legs", { 0, 1.05, -0.4 }, { 3.2, 2.1, 1.6 }, OFF_DARK, { transparency = 0.2 }),
	block("Paper", { -0.8, 2.45, -0.4 }, { 0.9, 0.3, 1.2 }, OFF_CANVAS, DECO),
	block("Stamp", { 0.7, 2.6, -0.3 }, { 0.4, 0.6, 0.4 }, OFF_RED, { collide = false, accent = true }),
	block("Seat", { 0, 1.1, 1 }, { 1.4, 0.2, 1.2 }, OFF_GREY, DECO),
	block("SeatBack", { 0, 1.9, 1.55 }, { 1.4, 1.4, 0.15 }, OFF_GREY, DECO),
}

-- A stack of sensible grey paint cans, and one open can of teal nobody's allowed to use.
Kits.PaintCans = {
	post("Can", { -0.5, 0.6, -0.3 }, 1.2, 1.2, OFF_GREY, { material = "Metal" }),
	post("Can", { 0.8, 0.6, -0.5 }, 1.2, 1.2, OFF_GREY, { material = "Metal" }),
	post("Can", { 0.1, 1.8, -0.4 }, 1.2, 1.2, { 160, 164, 170 }, { collide = false, material = "Metal" }),
	post("Can", { -0.4, 0.5, 1.1 }, 1, 1.1, { 200, 204, 210 }, { material = "Metal" }),
	post(
		"Paint",
		{ -0.4, 1.02, 1.1 },
		0.06,
		0.95,
		OFF_TEAL,
		{ collide = false, material = "Neon", accent = true }
	),
	block("Drip", { 0.15, 0.55, 1.1 }, { 0.05, 0.9, 0.3 }, OFF_TEAL, { collide = false, material = "Neon" }),
}

-- Wall kits.
Kits.ApprovedNotice = {
	block("Sign", { 0, 0, 0.08 }, { 4, 2.4, 0.15 }, CALM, {
		collide = false,
		text = { text = "FOCUS PLAN\nNO CLUTTER\nNO DISTRACTIONS", font = "GothamBlack", color = SLATE },
	}),
	block("Stamp", { 0.8, -0.6, 0.18 }, { 2.2, 0.6, 0.04 }, OFF_RED, {
		collide = false,
		accent = true,
		rot = { 0, 0, -10 },
		text = { text = "APPROVED", font = "GothamBlack", color = CALM },
	}),
}

-- A painting in a gold frame, rolled over in grey. Bright colors still peek round the edges.
Kits.PaintedOverPainting = {
	block("Frame", { 0, 0, 0.06 }, { 3.8, 3, 0.12 }, OFF_GOLD, { collide = false, material = "Metal" }),
	block("Peek", { 0, 0, 0.13 }, { 3.2, 2.4, 0.03 }, { 255, 120, 90 }, { collide = false, accent = true }),
	block("Grey", { -0.1, 0.05, 0.16 }, { 2.9, 2.2, 0.03 }, OFF_CANVAS, DECO),
}

local noteWall: { Piece } = {}
for row = 0, 2 do
	for col = 0, 3 do
		local yellow = (row + col) % 3 ~= 0
		table.insert(
			noteWall,
			block(
				"Note",
				{ -1.35 + col * 0.9, 0.9 - row * 0.9, 0.05 },
				{ 0.75, 0.75, 0.04 },
				if yellow then { 255, 230, 110 } else { 255, 150, 190 },
				{ collide = false, accent = not yellow, rot = { 0, 0, ((row * 4 + col) * 13) % 16 - 8 } }
			)
		)
	end
end
table.insert(
	noteWall,
	block("Header", { 0, 1.75, 0.05 }, { 3.6, 0.5, 0.04 }, SLATE, {
		collide = false,
		text = { text = "TO DO", font = "GothamBlack", color = CALM },
	})
)
Kits.StickyNoteWall = noteWall

-- World 8, the Silent City. Augustin Pale's Hollow under the lake: the careful pencil cities he drew as a
-- kid. Flat grey roofs, streets with no doors, and (UndersideDecor.windows) a lit window per rallied friend.
local CITY_GREY = { 150, 156, 168 }
local CITY_DARK = { 84, 90, 104 }
local CITY_PAPER = { 228, 232, 236 }
local CITY_LINE = { 110, 116, 130 }
local CITY_WARM = { 255, 200, 90 }
local CITY_CALM = { 190, 210, 225 }

-- A narrow grey row house with a flat roof, pencil lines round its edges, dark windows, and no door.
local rowHouse: { Piece } = {
	block("House", { 0, 3.5, -0.4 }, { 3, 7, 2.6 }, CITY_GREY, { material = "SmoothPlastic" }),
	block("Roof", { 0, 7.1, -0.4 }, { 3.3, 0.2, 2.9 }, CITY_DARK),
	block("Line", { -1.52, 3.5, 0.92 }, { 0.06, 7, 0.06 }, CITY_LINE, DECO),
	block("Line", { 1.52, 3.5, 0.92 }, { 0.06, 7, 0.06 }, CITY_LINE, DECO),
	block("NoDoor", { 0, 1.2, 0.91 }, { 1, 2.2, 0.04 }, { 170, 176, 188 }, DECO),
}
for row = 0, 1 do
	for col = -1, 1, 2 do
		table.insert(
			rowHouse,
			block("Window", { col * 0.7, 3.8 + row * 1.8, 0.92 }, { 0.8, 1, 0.04 }, CITY_DARK, DECO)
		)
	end
end
table.insert(
	rowHouse,
	block("Blind", { 0.7, 5.6, 0.95 }, { 0.8, 0.3, 0.04 }, CITY_WARM, { collide = false, accent = true })
)
Kits.RowHouse = rowHouse

-- A Calm vending machine: grey cans behind glass, a FREE sticker, and nothing ever comes out.
Kits.CalmMachine = {
	block("Box", { 0, 2.8, -0.3 }, { 2.6, 5.6, 1.8 }, CITY_DARK, { material = "Metal" }),
	block(
		"Glass",
		{ -0.3, 3.4, 0.62 },
		{ 1.7, 3.6, 0.06 },
		CITY_CALM,
		{ collide = false, transparency = 0.4 }
	),
	block("Sign", { 0, 5.2, 0.62 }, { 2.3, 0.7, 0.06 }, CITY_PAPER, {
		collide = false,
		text = { text = "CALM", font = "GothamBlack", color = CITY_DARK },
	}),
	block("Free", { 0.85, 1.6, 0.64 }, { 0.8, 0.8, 0.04 }, CITY_WARM, {
		collide = false,
		accent = true,
		rot = { 0, 0, 12 },
		text = { text = "FREE", font = "GothamBlack", color = CITY_DARK },
	}),
	post("Can", { -0.7, 2.6, 0.3 }, 0.8, 0.5, CITY_GREY, { collide = false, material = "Metal" }),
	post("Can", { 0, 2.6, 0.3 }, 0.8, 0.5, CITY_GREY, { collide = false, material = "Metal" }),
	post("Can", { -0.35, 3.8, 0.3 }, 0.8, 0.5, CITY_GREY, { collide = false, material = "Metal" }),
}

-- A street lamp that's switched off, a little paper moth still waiting under it.
Kits.DarkLamp = {
	post("Base", { 0, 0.2, -0.4 }, 0.4, 1.4, CITY_DARK, { material = "Metal" }),
	post("Pole", { 0, 3.6, -0.4 }, 7, 0.4, CITY_DARK, { material = "Metal" }),
	block("Arm", { 0, 7, 0.2 }, { 0.3, 0.3, 1.4 }, CITY_DARK, { collide = false, material = "Metal" }),
	block("Shade", { 0, 6.8, 0.8 }, { 1.2, 0.4, 1.2 }, CITY_GREY, { collide = false, material = "Metal" }),
	block("Moth", { 0.2, 5.6, 0.9 }, { 0.5, 0.3, 0.05 }, CITY_PAPER, { collide = false, accent = true }),
}

-- A drafting table with a half drawn street on it, a ruler and a pencil.
Kits.DraftingTable = {
	block("Legs", { 0, 1.5, -0.3 }, { 2.6, 3, 1.6 }, CITY_DARK, { transparency = 0.2 }),
	block("Top", { 0, 3.3, -0.2 }, { 3.2, 0.2, 2.2 }, CITY_PAPER, { rot = { 20, 0, 0 } }),
	block(
		"Street",
		{ 0, 3.45, -0.15 },
		{ 2.4, 0.04, 0.5 },
		CITY_LINE,
		{ collide = false, rot = { 20, 0, 0 } }
	),
	block(
		"Ruler",
		{ 0.2, 3.5, 0.5 },
		{ 2.6, 0.06, 0.3 },
		{ 220, 200, 150 },
		{ collide = false, rot = { 20, 0, 0 } }
	),
	block("Pencil", { -0.9, 3.55, -0.6 }, { 1.2, 0.15, 0.15 }, CITY_WARM, { collide = false, accent = true }),
}

-- Wall kits.
Kits.BlueprintSheet = {
	block("Sheet", { 0, 0, 0.06 }, { 4.2, 3, 0.1 }, { 70, 110, 170 }, { collide = false }),
}
for i = 0, 3 do
	table.insert(
		Kits.BlueprintSheet,
		block("Roof", { -1.4 + i * 0.95, -0.5 + (i % 2) * 0.3, 0.12 }, { 0.8, 1.4, 0.03 }, CITY_PAPER, DECO)
	)
end
table.insert(
	Kits.BlueprintSheet,
	block("Title", { 0, 1.15, 0.12 }, { 3, 0.45, 0.03 }, { 70, 110, 170 }, {
		collide = false,
		text = { text = "THE QUIET PLAN", font = "GothamBlack", color = CITY_PAPER },
	})
)

Kits.QuietSign = {
	block("Sign", { 0, 0, 0.08 }, { 3.6, 1.8, 0.15 }, CITY_PAPER, {
		collide = false,
		text = { text = "QUIET ZONE\nNO FEELINGS\nPAST THIS POINT", font = "GothamBlack", color = CITY_DARK },
	}),
	block("Stripe", { 0, -1.05, 0.1 }, { 3.6, 0.3, 0.12 }, CITY_WARM, { collide = false, accent = true }),
}

Kits.CityPoster = {
	block("Poster", { 0, 0, 0.06 }, { 2.6, 3.6, 0.1 }, CALM, {
		collide = false,
		text = { text = "STILLWATER\nONE QUIET\nCITY", font = "GothamBlack", color = SLATE },
	}),
	block("Tear", { 0.9, -1.4, 0.12 }, { 0.9, 0.8, 0.03 }, CITY_WARM, {
		collide = false,
		accent = true,
		rot = { 0, 0, 20 },
	}),
}

-- A lit window for one rallied friend (UndersideDecor.windows puts one per friend in the start room):
-- a little grey house, its window glowing in that friend's color (the placement's accent). Faces +Z.
Kits.LitWindow = {
	block("House", { 0, 3, 0 }, { 2.4, 6, 2.4 }, CITY_GREY, { material = "SmoothPlastic" }),
	block("Roof", { 0, 6.1, 0 }, { 2.7, 0.2, 2.7 }, CITY_DARK, DECO),
	block("Frame", { 0, 4, 1.21 }, { 1.4, 1.6, 0.04 }, CITY_DARK, DECO),
	block("Window", { 0, 4, 1.24 }, { 1.1, 1.3, 0.04 }, CITY_WARM, {
		collide = false,
		material = "Neon",
		accent = true,
		light = { range = 10, brightness = 0.8, color = CITY_WARM },
	}),
}

-- Underside centerpieces: one per room kind in the middle of each room (Data/UndersideDecor `centers`).
-- The middle stays walkable: anything solid and taller than a step stands in the diagonal corners of the
-- middle, out of the straight lanes between the doors, and everything stays within 13.5 studs of the middle.

-- A ring of thin flat segments lying on the floor (or floating at height y), radius r.
local function ring(
	name: string,
	r: number,
	n: number,
	y: number,
	size: { number },
	color: { number },
	extra: any?
): { Piece }
	local out: { Piece } = {}
	for i = 0, n - 1 do
		local a = 2 * math.pi * i / n
		local piece = block(
			name,
			{ r * math.cos(a), y, r * math.sin(a) },
			{ 2 * r * math.sin(math.pi / n) + 0.05, size[1], size[2] },
			color,
			extra
		)
		piece.rot = { 0, 90 - math.deg(a), 0 }
		table.insert(out, piece)
	end
	return out
end

-- A flat round disc on the floor (a cylinder on its end).
local function disc(
	name: string,
	y: number,
	thick: number,
	width: number,
	color: { number },
	extra: any?
): Piece
	return post(name, { 0, y, 0 }, thick, width, color, extra)
end

-- A glowing lamp post at (x, z): a pole with a neon ball on top.
local function lampPost(x: number, z: number, height: number, color: { number }, light: boolean?): { Piece }
	local top: any = { collide = false, material = "Neon", accent = true }
	if light then
		top.light = { range = 18, brightness = 1, color = color }
	end
	return {
		post("Base", { x, 0.2, z }, 0.4, 1.6, METAL, { material = "Metal" }),
		post("Pole", { x, height / 2, z }, height, 0.5, METAL, { material = "Metal" }),
		ball("Glow", { x, height + 0.6, z }, 1.4, color, top),
	}
end

local function join(...: { Piece }): { Piece }
	local out: { Piece } = {}
	for _, list in { ... } do
		for _, piece in list do
			table.insert(out, piece)
		end
	end
	return out
end

local function diagonals(d: number, make: (x: number, z: number, i: number) -> { Piece }): { Piece }
	local out: { Piece } = {}
	for i, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		for _, piece in make(c[1] * d, c[2] * d, i) do
			table.insert(out, piece)
		end
	end
	return out
end

local NIGHT_INK = { 30, 24, 44 }

-- Start: a glowing landing circle where you arrive.
Kits.ArrivalCircle = join(
	ring(
		"Ring",
		6,
		16,
		0.08,
		{ 0.08, 0.5 },
		{ 255, 80, 200 },
		{ collide = false, material = "Neon", accent = true }
	),
	ring("Ring", 4, 12, 0.08, { 0.08, 0.25 }, WHITE, { collide = false, material = "Neon" }),
	{ disc("Glow", 0.05, 0.06, 11, { 255, 80, 200 }, { collide = false, accent = true, transparency = 0.6 }) }
)

-- Treasure: a round pedestal for the gift (its top is 1.2 up: `lift` in Data/UndersideDecor),
-- with a glowing lamp on each diagonal.
Kits.Pedestal = join(
	{
		disc("Pedestal", 0.6, 1.2, 6, { 60, 56, 80 }, { material = "Slate" }),
		disc("Rim", 1.22, 0.06, 6.2, { 255, 210, 80 }, { collide = false, material = "Neon", accent = true }),
		disc(
			"Glow",
			0.05,
			0.06,
			12,
			{ 255, 210, 80 },
			{ collide = false, accent = true, transparency = 0.65 }
		),
	},
	ring(
		"Ring",
		6,
		16,
		0.09,
		{ 0.08, 0.4 },
		{ 255, 210, 80 },
		{ collide = false, material = "Neon", accent = true }
	),
	diagonals(7, function(x, z, i)
		return lampPost(x, z, 3, { 255, 210, 80 }, i == 1)
	end)
)

-- Safe: a lit lounge around the bench. A round rug, two beanbags and two floor lamps.
Kits.Lounge = join({
	disc("Rug", 0.05, 0.08, 16, { 90, 200, 170 }, { collide = false, material = "Fabric", accent = true }),
	disc("RugEdge", 0.04, 0.06, 17, NIGHT_INK, { collide = false, material = "Fabric" }),
	block(
		"Beanbag",
		{ -7.5, 1.2, 7 },
		{ 3.4, 2.4, 3.4 },
		{ 255, 140, 90 },
		{ shape = "Ball", material = "Fabric" }
	),
	block(
		"Beanbag",
		{ 7.5, 1.2, 7 },
		{ 3.4, 2.4, 3.4 },
		{ 150, 120, 240 },
		{ shape = "Ball", material = "Fabric" }
	),
	block("SideTable", { 7.5, 0.9, -7.5 }, { 2.2, 1.8, 2.2 }, WOOD_DARK, { material = "Wood" }),
	post("Mug", { 7.3, 2.1, -7.4 }, 0.6, 0.5, WHITE, DECO),
}, lampPost(-7.5, -7.5, 5, { 255, 220, 160 }, true), lampPost(7.5, 7.5 + 3.5, 4, { 255, 220, 160 }, false))

-- Stairs: a column of light going up, with glowing steps spiraling around it into the dark.
local stairway: { Piece } = {
	post("Beam", { 0, 6.5, 0 }, 11, 4, { 120, 190, 255 }, {
		collide = false,
		material = "Neon",
		accent = true,
		transparency = 0.75,
		light = { range = 20, brightness = 1.2, color = { 120, 190, 255 } },
	}),
	disc("Glow", 0.05, 0.06, 13, { 120, 190, 255 }, { collide = false, accent = true, transparency = 0.6 }),
}
for i = 0, 7 do
	local a = math.rad(45 + i * 50)
	local r = 6.5
	local step = block(
		"Step",
		{ r * math.cos(a), 2.2 + i * 1.2, r * math.sin(a) },
		{ 3, 0.4, 2 },
		{ 70, 80, 120 },
		{ collide = false }
	)
	step.rot = { 0, 90 - math.deg(a), 0 }
	local edge = block(
		"StepGlow",
		{ r * math.cos(a), 2.2 + i * 1.2 + 0.22, r * math.sin(a) },
		{ 3, 0.06, 2 },
		{ 120, 190, 255 },
		{ collide = false, material = "Neon", accent = true }
	)
	edge.rot = step.rot
	table.insert(stairway, step)
	table.insert(stairway, edge)
end
Kits.Stairway = join(
	stairway,
	ring(
		"Ring",
		6.5,
		16,
		0.08,
		{ 0.08, 0.4 },
		{ 120, 190, 255 },
		{ collide = false, material = "Neon", accent = true }
	),
	diagonals(9.5, function(x, z)
		return lampPost(x, z, 4, { 120, 190, 255 }, false)
	end)
)

-- World 1 battle: a light-up dance floor, 5 by 5 squares, a disco ball over it and four light posts.
local danceFloor: { Piece } = {}
for i = -2, 2 do
	for j = -2, 2 do
		local lit = (i + j) % 2 == 0
		table.insert(
			danceFloor,
			block(
				"DanceTile",
				{ i * 4, 0.1, j * 4 },
				{ 3.8, 0.08, 3.8 },
				if lit then { 255, 80, 200 } else { 60, 40, 110 },
				{ collide = false, material = if lit then "Neon" else "SmoothPlastic", accent = lit }
			)
		)
	end
end
Kits.DanceFloor = join(
	danceFloor,
	{
		block("DanceEdge", { 0, 0.07, 0 }, { 21, 0.06, 21 }, NIGHT_INK, DECO),
		block("Chain", { 0, 10.5, 0 }, { 0.15, 3, 0.15 }, STEEL, { collide = false, material = "Metal" }),
		ball("DiscoBall", { 0, 8.4, 0 }, 2.4, STEEL, {
			collide = false,
			material = "Metal",
			reflectance = 0.6,
			light = { range = 22, brightness = 1.3, color = { 255, 120, 220 } },
		}),
	},
	diagonals(12, function(x, z, i)
		return lampPost(x, z, 3.5, if i % 2 == 0 then { 120, 200, 255 } else { 255, 80, 200 }, false)
	end)
)

-- World 2 battle: a giant answer bubble on the floor, giant pencils standing guard, a hanging lamp.
local function pencilAt(x: number, z: number): { Piece }
	local out: { Piece } = {}
	for _, piece in Kits.GiantPencil do
		local copy = table.clone(piece)
		copy.pos = { piece.pos[1] + x, piece.pos[2], piece.pos[3] + z }
		table.insert(out, copy)
	end
	return out
end
Kits.ExamBubble = join(
	ring("Bubble", 10, 24, 0.08, { 0.08, 0.9 }, { 50, 50, 60 }, DECO),
	ring(
		"Bubble",
		4,
		12,
		0.08,
		{ 0.08, 0.6 },
		{ 255, 220, 90 },
		{ collide = false, material = "Neon", accent = true }
	),
	{
		disc(
			"Fill",
			0.06,
			0.06,
			7.4,
			{ 255, 220, 90 },
			{ collide = false, accent = true, transparency = 0.5 }
		),
		block("Cord", { 0, 11, 0 }, { 0.15, 2, 0.15 }, METAL, { collide = false, material = "Metal" }),
		block(
			"Shade",
			{ 0, 9.6, 0 },
			{ 1, 3, 3 },
			{ 35, 75, 55 },
			{ collide = false, shape = "Cylinder", rot = { 0, 0, 90 } }
		),
		ball("Bulb", { 0, 9, 0 }, 1.2, { 255, 240, 200 }, {
			collide = false,
			material = "Neon",
			light = { range = 22, brightness = 1.2, color = { 255, 236, 190 } },
		}),
	},
	pencilAt(-9, -9),
	pencilAt(9, -9),
	pencilAt(-9, 9),
	pencilAt(9, 9)
)

-- World 3 battle: a round stage, a ring of footlights and four spotlight posts.
Kits.RoundStage = join(
	{
		disc("Stage", 0.2, 0.4, 20, { 120, 70, 50 }, { collide = false, material = "WoodPlanks" }),
		disc(
			"Spot",
			0.42,
			0.04,
			8,
			{ 255, 245, 210 },
			{ collide = false, material = "Neon", transparency = 0.5 }
		),
	},
	ring("Edge", 10, 24, 0.2, { 0.42, 0.4 }, { 70, 30, 30 }, { collide = false, material = "Wood" }),
	(function(): { Piece }
		local out: { Piece } = {}
		for i = 0, 11 do
			local a = 2 * math.pi * (i + 0.5) / 12
			table.insert(
				out,
				ball("Footlight", { 9.3 * math.cos(a), 0.6, 9.3 * math.sin(a) }, 0.5, { 255, 196, 120 }, {
					collide = false,
					material = "Neon",
					accent = true,
				})
			)
		end
		return out
	end)(),
	diagonals(12, function(x, z, i)
		return lampPost(x, z, 6, { 255, 245, 210 }, i == 1 or i == 4)
	end)
)

-- World 4 battle: a pixel carpet with a little ghost drawn in lit squares, and four cabinets on the
-- diagonals, back to back with the dark.
local pixelCarpet: { Piece } = {}
local PIXELS = { -- a 5 by 5 picture, 1 = lit
	"01110",
	"11111",
	"10101",
	"11111",
	"10101",
}
for row, line in PIXELS do
	for col = 1, 5 do
		local lit = string.sub(line, col, col) == "1"
		table.insert(
			pixelCarpet,
			block(
				"PixelTile",
				{ (col - 3) * 4, 0.1, (row - 3) * 4 },
				{ 3.8, 0.08, 3.8 },
				if lit then ARC_AMBER else { 34, 46, 96 },
				{ collide = false, material = if lit then "Neon" else "Fabric", accent = lit }
			)
		)
	end
end
local function cabinetAt(x: number, z: number, turn: number, screen: { number }): { Piece }
	local out: { Piece } = {}
	local c, sn = math.cos(math.rad(turn)), math.sin(math.rad(turn))
	for _, piece in cabinet(screen) do
		local copy = table.clone(piece)
		local px, pz = piece.pos[1], piece.pos[3]
		copy.pos = { x + px * c + pz * sn, piece.pos[2], z - px * sn + pz * c }
		local r = piece.rot or { 0, 0, 0 }
		copy.rot = { r[1], r[2] + turn, r[3] }
		table.insert(out, copy)
	end
	return out
end
Kits.PixelCarpet = join(
	pixelCarpet,
	{ block("CarpetEdge", { 0, 0.07, 0 }, { 21, 0.06, 21 }, NIGHT_INK, DECO) },
	diagonals(11, function(x, z, i)
		-- Each cabinet faces the middle of the room.
		local turn = math.deg(math.atan2(-x, -z))
		return cabinetAt(x, z, turn, if i % 2 == 0 then ARC_BLUE else { 160, 255, 120 })
	end)
)

-- World 5 battle: a round story rug with an open book stitched on it, and a short bookshelf on each
-- diagonal, turned to face the middle, like a reading circle nobody comes to anymore.
local function shelfAt(x: number, z: number, turn: number): { Piece }
	local parts: { Piece } = {
		block("LowShelf", { 0, 1.6, 0 }, { 3.6, 3.2, 1.4 }, LIB_OX, { material = "Wood" }),
		block(
			"ShelfTop",
			{ 0, 3.3, 0 },
			{ 3.8, 0.2, 1.6 },
			LIB_BRASS,
			{ collide = false, material = "Metal" }
		),
	}
	for b = 0, 3 do
		table.insert(
			parts,
			block(
				"Book",
				{ -1.2 + b * 0.8, 2.25, 0.65 },
				{ 0.55, 1.2, 0.1 },
				BOOKS[b + 1],
				{ collide = false, accent = b == 1 }
			)
		)
	end
	local out: { Piece } = {}
	local c, sn = math.cos(math.rad(turn)), math.sin(math.rad(turn))
	for _, piece in parts do
		local copy = table.clone(piece)
		local px, pz = piece.pos[1], piece.pos[3]
		copy.pos = { x + px * c + pz * sn, piece.pos[2], z - px * sn + pz * c }
		local r = piece.rot or { 0, 0, 0 }
		copy.rot = { r[1], r[2] + turn, r[3] }
		table.insert(out, copy)
	end
	return out
end
Kits.StoryRug = join(
	{
		disc("Rug", 0.06, 0.08, 22, { 120, 40, 56 }, { collide = false, material = "Fabric" }),
		disc("RugInner", 0.1, 0.04, 16, { 80, 26, 40 }, { collide = false, material = "Fabric" }),
		-- An open book drawn in lit thread, pages and spine.
		block(
			"Page",
			{ -2.2, 0.14, 0 },
			{ 4, 0.04, 5.6 },
			LIB_BRASS,
			{ collide = false, material = "Neon", accent = true, rot = { 0, 6, 0 }, transparency = 0.2 }
		),
		block(
			"Page",
			{ 2.2, 0.14, 0 },
			{ 4, 0.04, 5.6 },
			LIB_BRASS,
			{ collide = false, material = "Neon", accent = true, rot = { 0, -6, 0 }, transparency = 0.2 }
		),
		block("Spine", { 0, 0.16, 0 }, { 0.3, 0.04, 5.8 }, LIB_OX, DECO),
	},
	ring(
		"RugEdge",
		11,
		24,
		0.12,
		{ 0.06, 0.5 },
		LIB_BRASS,
		{ collide = false, material = "Neon", accent = true }
	),
	diagonals(11, function(x, z)
		return shelfAt(x, z, math.deg(math.atan2(-x, -z)))
	end)
)

-- World 6 battle: a round patch of lake gone flat as glass, a frozen ripple, little paper lanterns
-- floating on it, and a lantern post on each diagonal.
local pondLanterns: { Piece } = {}
for i = 0, 5 do
	local a = i * math.pi / 3 + 0.4
	local r = if i % 2 == 0 then 4 else 7.5
	table.insert(
		pondLanterns,
		ball(
			"FloatLantern",
			{ r * math.cos(a), 0.45, r * math.sin(a) },
			0.8,
			if i == 0 then LAKE_ORANGE else LAKE_PAPER,
			{ collide = false, material = if i == 0 then "Neon" else "Fabric", accent = i == 0 }
		)
	)
end
Kits.GlassPond = join(
	{
		disc("Water", 0.06, 0.08, 22, LAKE_WATER, {
			collide = false,
			material = "Glass",
			transparency = 0.25,
		}),
		disc("Deep", 0.1, 0.04, 10, LAKE_DEEP, { collide = false, material = "Glass", transparency = 0.2 }),
	},
	ring("Ripple", 6, 18, 0.14, { 0.04, 0.25 }, LAKE_TEAL, {
		collide = false,
		material = "Neon",
		transparency = 0.45,
	}),
	ring(
		"PondEdge",
		11,
		24,
		0.12,
		{ 0.06, 0.5 },
		LAKE_ORANGE,
		{ collide = false, material = "Neon", accent = true }
	),
	pondLanterns,
	diagonals(11, function(x, z)
		return lampPost(x, z, 4.5, LAKE_ORANGE, false)
	end)
)

-- World 7 battle: a big grey drop cloth on the floor with teal paint splashing back across it, a few
-- paint cans on it, and an easel on each diagonal.
local clothSplash: { Piece } = {}
for i = 0, 5 do
	local a = i * math.pi / 3 + 0.5
	local r = if i % 2 == 0 then 3.5 else 7
	local piece = block(
		"Splash",
		{ r * math.cos(a), 0.14, r * math.sin(a) },
		{ 2.2 + (i % 3) * 0.6, 0.04, 1.4 + (i % 2) * 0.6 },
		OFF_TEAL,
		{ collide = false, material = "Neon", accent = i % 2 == 0, transparency = 0.2 }
	)
	piece.rot = { 0, i * 37, 0 }
	table.insert(clothSplash, piece)
end
Kits.DropCloth = join(
	{
		block(
			"Cloth",
			{ 0, 0.06, 0 },
			{ 20, 0.08, 20 },
			OFF_CANVAS,
			{ collide = false, material = "Fabric" }
		),
		block(
			"Fold",
			{ 0, 0.11, 9.6 },
			{ 20, 0.04, 0.8 },
			{ 190, 190, 184 },
			{ collide = false, material = "Fabric" }
		),
	},
	clothSplash,
	diagonals(11, function(x, z)
		return {
			block("EaselLeg", { x - 0.8, 2.6, z }, { 0.25, 5.2, 0.25 }, OFF_WOOD, { material = "Wood" }),
			block("EaselLeg", { x + 0.8, 2.6, z }, { 0.25, 5.2, 0.25 }, OFF_WOOD, { material = "Wood" }),
			block("Canvas", { x, 3.7, z }, { 2.4, 2.8, 0.15 }, OFF_CANVAS, { collide = false }),
			ball("Lamp", { x, 5.6, z }, 0.9, OFF_TEAL, {
				collide = false,
				material = "Neon",
				accent = true,
				light = { range = 16, brightness = 0.8, color = OFF_TEAL },
			}),
		}
	end)
)

-- World 8 battle: an empty crossing with zebra stripes and a painted stop line, and a switched-off street
-- lamp on each diagonal.
local crossing: { Piece } = {
	block("Road", { 0, 0.06, 0 }, { 20, 0.08, 20 }, { 70, 74, 84 }, { collide = false }),
}
for i = -3, 3 do
	table.insert(
		crossing,
		block(
			"Stripe",
			{ i * 2.4, 0.12, 0 },
			{ 1.2, 0.04, 8 },
			CITY_PAPER,
			{ collide = false, accent = i == 0 }
		)
	)
end
table.insert(crossing, block("StopLine", { 0, 0.12, 6.5 }, { 18, 0.04, 0.5 }, CITY_WARM, { collide = false }))
table.insert(
	crossing,
	block("StopLine", { 0, 0.12, -6.5 }, { 18, 0.04, 0.5 }, CITY_WARM, { collide = false })
)
Kits.EmptyCrossing = join(
	crossing,
	diagonals(10.5, function(x, z)
		return {
			post("LampPole", { x, 3.2, z }, 6.4, 0.45, CITY_DARK, { material = "Metal" }),
			ball(
				"LampBulb",
				{ x, 6.8, z },
				1,
				CITY_GREY,
				{ collide = false, material = "Glass", accent = true }
			),
		}
	end)
)

-- Boss set pieces: a big disc for the boss to stand on and a backdrop on the north side (-Z) with a sign.
-- The backdrop's towers stand beside the north lane; the arch over it is high enough to walk under.
local function backdrop(
	towerColor: { number },
	towerMaterial: string,
	sign: string,
	glow: { number }
): { Piece }
	return {
		block(
			"Tower",
			{ -10, 4.5, -11.5 },
			{ 3, 9, 3 },
			towerColor,
			{ material = towerMaterial, accent = true }
		),
		block(
			"Tower",
			{ 10, 4.5, -11.5 },
			{ 3, 9, 3 },
			towerColor,
			{ material = towerMaterial, accent = true }
		),
		block(
			"TowerCap",
			{ -10, 9.15, -11.5 },
			{ 3.4, 0.3, 3.4 },
			glow,
			{ collide = false, material = "Neon" }
		),
		block(
			"TowerCap",
			{ 10, 9.15, -11.5 },
			{ 3.4, 0.3, 3.4 },
			glow,
			{ collide = false, material = "Neon" }
		),
		block("Arch", { 0, 9.9, -11.5 }, { 23, 1.2, 1.6 }, NIGHT_INK, { collide = false }),
		block("Sign", { 0, 9.9, -10.65 }, { 15, 1, 0.1 }, glow, {
			collide = false,
			material = "Neon",
			text = { text = sign, font = "FredokaOne", color = NIGHT_INK },
		}),
	}
end

-- World 1 boss, the Lonely Jukebox: speaker towers, a giant record over the arch, a glowing dance disc.
Kits.JukeboxStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, { 60, 40, 110 }, DECO),
		disc(
			"DiscGlow",
			0.17,
			0.04,
			14,
			{ 255, 80, 200 },
			{ collide = false, material = "Neon", accent = true, transparency = 0.4 }
		),
		block(
			"Record",
			{ 0, 9.9, -12.6 },
			{ 0.2, 6, 6 },
			{ 20, 20, 26 },
			{ collide = false, shape = "Cylinder", rot = { 0, 90, 0 } }
		),
		block(
			"Label",
			{ 0, 9.9, -12.45 },
			{ 0.12, 2, 2 },
			{ 255, 80, 200 },
			{ collide = false, shape = "Cylinder", material = "Neon", rot = { 0, 90, 0 } }
		),
	},
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		{ 255, 80, 200 },
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop({ 50, 36, 70 }, "SmoothPlastic", "LAST SONG", { 255, 80, 200 })
)

-- World 2 boss, The Final Exam: book-stack towers, a giant answer sheet with a gold star.
Kits.FinalExamStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, { 35, 75, 55 }, DECO),
		disc(
			"Star",
			0.17,
			0.04,
			10,
			{ 255, 220, 90 },
			{ collide = false, material = "Neon", accent = true, transparency = 0.35 }
		),
		block("Sheet", { 0, 10.2, -12.6 }, { 12, 5, 0.2 }, PAPER, DECO),
		block("Line", { 0, 11.4, -12.45 }, { 10, 0.25, 0.06 }, { 60, 60, 80 }, DECO),
		block("Line", { 0, 10.4, -12.45 }, { 10, 0.25, 0.06 }, { 60, 60, 80 }, DECO),
		ball("GoldStar", { 4.6, 11.9, -12.3 }, 1.4, { 255, 220, 90 }, { collide = false, material = "Neon" }),
	},
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		{ 255, 220, 90 },
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop({ 170, 110, 220 }, "SmoothPlastic", "PENCILS UP", { 255, 220, 90 })
)

-- World 3 boss, The Critic: curtain towers, a gold frame over the arch, footlights round a big stage.
Kits.CriticStage = join(
	{
		disc("Stage", 0.25, 0.5, 22, { 120, 70, 50 }, { collide = false, material = "WoodPlanks" }),
		disc(
			"Spot",
			0.52,
			0.04,
			9,
			{ 255, 245, 210 },
			{ collide = false, material = "Neon", transparency = 0.45 }
		),
		block("Frame", { 0, 11, -12.6 }, { 9, 3.6, 0.3 }, GOLD, { collide = false, material = "Metal" }),
		block("FrameInside", { 0, 11, -12.4 }, { 7.6, 2.4, 0.1 }, { 245, 240, 230 }, DECO),
	},
	ring("Edge", 11, 24, 0.25, { 0.52, 0.4 }, { 70, 30, 30 }, { collide = false, material = "Wood" }),
	backdrop({ 170, 30, 50 }, "Fabric", "ONE NIGHT ONLY", { 255, 196, 120 })
)

-- World 4 boss, Closing Time: cabinet towers, a giant pulled plug over the arch, a coin-amber disc.
Kits.ClosingStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, ARC_NAVY, DECO),
		disc(
			"DiscGlow",
			0.17,
			0.04,
			12,
			ARC_AMBER,
			{ collide = false, material = "Neon", accent = true, transparency = 0.4 }
		),
		block("Plug", { 0, 11.3, -12.6 }, { 3, 1.6, 1 }, { 230, 232, 240 }, DECO),
		block(
			"Prong",
			{ -0.7, 12.4, -12.6 },
			{ 0.3, 0.6, 0.5 },
			STEEL,
			{ collide = false, material = "Metal" }
		),
		block(
			"Prong",
			{ 0.7, 12.4, -12.6 },
			{ 0.3, 0.6, 0.5 },
			STEEL,
			{ collide = false, material = "Metal" }
		),
	},
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		ARC_AMBER,
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop(ARC_NAVY, "SmoothPlastic", "LAST CREDIT", ARC_AMBER)
)

-- World 5 boss, The Big Hush: a giant closed book over the arch, oxblood shelf towers, a brass disc.
Kits.HushStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, LIB_OX, DECO),
		disc(
			"DiscGlow",
			0.17,
			0.04,
			12,
			LIB_BRASS,
			{ collide = false, material = "Neon", accent = true, transparency = 0.4 }
		),
		block("BigBook", { 0, 11, -12.6 }, { 5, 3, 1 }, LIB_OX, DECO),
		block("BookPages", { 0, 11, -12.6 }, { 4.6, 2.6, 1.1 }, { 245, 232, 204 }, DECO),
		block(
			"BookClasp",
			{ 2.3, 12.2, -12 },
			{ 0.8, 0.8, 0.2 },
			LIB_BRASS,
			{ collide = false, material = "Metal" }
		),
	},
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		LIB_BRASS,
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop(LIB_OX, "Wood", "THE END", LIB_BRASS)
)

-- World 6 boss, Last Lakeday: a dark little Ferris wheel over the arch, CLOSED FOR CALM on its stage.
local function ferrisWheel(): { Piece }
	local out: { Piece } = {}
	local cy, cz, r = 11.2, -12.6, 1.6
	for i = 0, 11 do
		local a = 2 * math.pi * i / 12
		table.insert(
			out,
			block("WheelRim", { r * math.cos(a), cy + r * math.sin(a), cz }, { 0.9, 0.18, 0.18 }, LAKE_TEAL, {
				collide = false,
				material = "Neon",
				accent = true,
				rot = { 0, 0, math.deg(a) + 90 },
			})
		)
	end
	for i = 0, 3 do
		table.insert(
			out,
			block("Spoke", { 0, cy, cz }, { 2 * r, 0.1, 0.1 }, { 70, 90, 100 }, {
				collide = false,
				material = "Metal",
				rot = { 0, 0, i * 45 },
			})
		)
	end
	for i = 0, 5 do
		local a = 2 * math.pi * i / 6
		local lit = i == 0
		table.insert(
			out,
			block(
				"Car",
				{ r * math.cos(a), cy + r * math.sin(a) - 0.35, cz + 0.3 },
				{ 0.55, 0.45, 0.4 },
				if lit then LAKE_ORANGE else { 70, 90, 100 },
				{ collide = false, material = if lit then "Neon" else "Metal", accent = lit }
			)
		)
	end
	table.insert(
		out,
		ball("Hub", { 0, cy, cz + 0.1 }, 0.5, LAKE_ORANGE, { collide = false, material = "Neon" })
	)
	return out
end
Kits.WheelStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, LAKE_WATER, { collide = false, material = "Glass", transparency = 0.15 }),
		disc(
			"DiscGlow",
			0.17,
			0.04,
			12,
			LAKE_ORANGE,
			{ collide = false, material = "Neon", accent = true, transparency = 0.4 }
		),
	},
	ferrisWheel(),
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		LAKE_TEAL,
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop(LAKE_DEEP, "Wood", "CLOSED FOR CALM", LAKE_ORANGE)
)
-- World 7 boss, Office Hours: a grey office floor, a giant desk lamp leaning over the arch, OFFICE HOURS
-- on its stage, and teal paint already splashing up the towers.
Kits.DeskStage = join(
	{
		disc("Disc", 0.1, 0.12, 22, { 110, 112, 122 }, { collide = false, material = "SmoothPlastic" }),
		disc(
			"DiscGlow",
			0.17,
			0.04,
			12,
			OFF_TEAL,
			{ collide = false, material = "Neon", accent = true, transparency = 0.4 }
		),
		block("LampArm", { 0, 11.2, -12.1 }, { 0.4, 1.6, 0.4 }, OFF_DARK, {
			collide = false,
			material = "Metal",
			rot = { 25, 0, 0 },
		}),
		block("LampShade", { 0, 11.8, -11.4 }, { 3, 1.2, 2 }, { 70, 140, 120 }, {
			collide = false,
			material = "Metal",
			rot = { 25, 0, 0 },
		}),
		ball("LampBulb", { 0, 11.3, -10.8 }, 0.8, { 255, 244, 200 }, {
			collide = false,
			material = "Neon",
			light = { range = 22, brightness = 1, color = { 255, 244, 200 } },
		}),
		block(
			"TowerSplash",
			{ -9.2, 3, -10 },
			{ 1.2, 2.4, 0.05 },
			OFF_TEAL,
			{ collide = false, material = "Neon" }
		),
		block(
			"TowerSplash",
			{ 10.6, 5.5, -10 },
			{ 1, 1.8, 0.05 },
			OFF_TEAL,
			{ collide = false, material = "Neon" }
		),
	},
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		OFF_TEAL,
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop({ 96, 98, 106 }, "Metal", "OFFICE HOURS", OFF_TEAL)
)

-- World 8 boss, The Quiet Architect: a drafting-paper disc with grid lines, a giant pencil leaning on the
-- arch, grey rooftops for towers, and THE QUIET PLAN on the sign.
local plan: { Piece } = {
	disc("Disc", 0.1, 0.12, 22, CITY_PAPER, { collide = false, material = "SmoothPlastic" }),
	disc(
		"DiscGlow",
		0.17,
		0.04,
		12,
		CITY_WARM,
		{ collide = false, material = "Neon", accent = true, transparency = 0.5 }
	),
	block("Pencil", { 0, 11.6, -12.2 }, { 14, 0.9, 0.9 }, CITY_WARM, {
		collide = false,
		material = "Wood",
		rot = { 0, 0, 6 },
	}),
	block("PencilTip", { 7.4, 12.4, -12.2 }, { 1, 0.8, 0.8 }, { 230, 200, 160 }, { collide = false }),
}
for i = -2, 2 do
	table.insert(plan, block("Grid", { i * 3, 0.2, 0 }, { 0.08, 0.04, 18 }, CITY_CALM, { collide = false }))
	table.insert(plan, block("Grid", { 0, 0.2, i * 3 }, { 18, 0.04, 0.08 }, CITY_CALM, { collide = false }))
end
for _, x in { -10, 10 } do
	table.insert(
		plan,
		block("RoofTop", { x - 0.9, 9.9, -11.5 }, { 2.4, 0.3, 3.2 }, CITY_DARK, {
			collide = false,
			rot = { 0, 0, 35 },
		})
	)
	table.insert(
		plan,
		block("RoofTop", { x + 0.9, 9.9, -11.5 }, { 2.4, 0.3, 3.2 }, CITY_DARK, {
			collide = false,
			rot = { 0, 0, -35 },
		})
	)
end
Kits.PlanStage = join(
	plan,
	ring(
		"DiscEdge",
		11,
		24,
		0.12,
		{ 0.14, 0.5 },
		CITY_LINE,
		{ collide = false, material = "Neon", accent = true }
	),
	backdrop(CITY_GREY, "SmoothPlastic", "THE QUIET PLAN", CITY_WARM)
)

return Kits
