--!strict
-- The stage each Underside world fights on (Data/Worlds ids). Pieces like Data/Kits, around the stage's
-- center with the floor top at y = 0. The crew stands at +Z looking toward -Z, enemies at -Z facing them
-- (Logic/BattleStage). A dark box all around hides the sky. Change freely.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Parent.Logic.Decor) else require("../Logic/Decor")

type Piece = Decor.Piece

local function block(name: string, pos: { number }, size: { number }, color: { number }, extra: any?): Piece
	local piece: any = { name = name, pos = pos, size = size, color = color }
	for k, v in extra or {} do
		piece[k] = v
	end
	return piece :: Piece
end

-- A flat round floor (a short cylinder stood on its end).
local function round(
	name: string,
	y: number,
	width: number,
	thick: number,
	color: { number },
	extra: any?
): Piece
	local piece = block(name, { 0, y - thick / 2, 0 }, { thick, width, width }, color, extra)
	piece.shape = "Cylinder"
	piece.rot = { 0, 0, 90 }
	return piece
end

-- The dark box around every stage, and a glowing rim round the floor in the world's main color.
local function shell(list: { Piece }, dark: { number }, rim: { number }, floor: { number })
	table.insert(list, block("Ground", { 0, -1.5, 0 }, { 140, 1, 140 }, dark))
	table.insert(list, block("BackWall", { 0, 22, -30 }, { 140, 50, 2 }, dark))
	table.insert(list, block("SideWall", { -40, 22, 0 }, { 2, 50, 140 }, dark))
	table.insert(list, block("SideWall", { 40, 22, 0 }, { 2, 50, 140 }, dark))
	table.insert(list, block("FrontWall", { 0, 22, 45 }, { 140, 50, 2 }, dark))
	table.insert(list, block("Ceiling", { 0, 46, 0 }, { 140, 2, 140 }, dark))
	table.insert(list, round("Rim", 0, 47, 1.2, rim, { material = "Neon" }))
	table.insert(list, round("Floor", 0.05, 46, 1.2, floor))
end

local Stages: { [number]: { Piece } } = {}

do -- The After-Party: a light-up dance floor, speaker stacks, a disco ball.
	local DARK, PINK, CYAN, LIME = { 16, 10, 30 }, { 255, 95, 210 }, { 79, 240, 255 }, { 200, 255, 77 }
	local l: { Piece } = {}
	shell(l, DARK, PINK, { 34, 22, 56 })
	local glow = { PINK, CYAN, LIME }
	for gx = -3, 3 do
		for gz = -2, 1 do
			if (gx + gz) % 2 == 0 then
				local c = glow[(gx + gz + 10) % 3 + 1]
				table.insert(
					l,
					block("Tile", { gx * 4, 0.08, -6 + gz * 4 }, { 3.8, 0.1, 3.8 }, c, {
						material = "Neon",
						transparency = 0.3,
					})
				)
			end
		end
	end
	for _, side in { -1, 1 } do
		local x = side * 17
		table.insert(l, block("Speaker", { x, 3, -14 }, { 6, 6, 4 }, { 30, 22, 44 }))
		table.insert(l, block("Speaker", { x, 8.5, -14 }, { 5, 5, 4 }, { 30, 22, 44 }))
		table.insert(
			l,
			block("Cone", { x, 3, -11.9 }, { 3.6, 3.6, 0.2 }, PINK, { material = "Neon", transparency = 0.2 })
		)
		table.insert(
			l,
			block("Cone", { x, 8.5, -11.9 }, { 3, 3, 0.2 }, CYAN, { material = "Neon", transparency = 0.2 })
		)
	end
	table.insert(l, block("Chain", { 0, 20, -6 }, { 0.2, 8, 0.2 }, { 120, 120, 130 }))
	table.insert(
		l,
		block("DiscoBall", { 0, 15, -6 }, { 3, 3, 3 }, { 230, 230, 245 }, {
			shape = "Ball",
			material = "Foil",
			reflectance = 0.6,
			light = { kind = "Point", range = 30, brightness = 2, color = PINK },
		})
	)
	for i = -4, 4 do
		table.insert(
			l,
			block("Stripe", { i * 8, 14, -28.8 }, { 0.6, 28, 0.2 }, if i % 2 == 0 then PINK else CYAN, {
				material = "Neon",
				transparency = 0.4,
				rot = { 0, 0, 20 },
			})
		)
	end
	Stages[1] = l
end

do -- The Endless Exam: a giant chalkboard, rows of empty desks, a clock that never moves.
	local DARK, MINT, GOLD = { 8, 20, 15 }, { 107, 227, 160 }, { 255, 211, 77 }
	local l: { Piece } = {}
	shell(l, DARK, MINT, { 20, 40, 30 })
	table.insert(
		l,
		block("BoardFrame", { 0, 12, -27.5 }, { 46, 18, 1 }, { 140, 100, 60 }, { material = "Wood" })
	)
	table.insert(
		l,
		block("Board", { 0, 12, -26.9 }, { 44, 16, 0.4 }, { 30, 70, 50 }, {
			text = { text = "SHOW YOUR WORK", color = { 242, 245, 232 }, font = "PermanentMarker" },
		})
	)
	table.insert(
		l,
		block("ClockFace", { 15, 24, -27.2 }, { 0.3, 6, 6 }, { 255, 255, 250 }, {
			shape = "Cylinder",
			rot = { 0, 90, 0 },
		})
	)
	table.insert(
		l,
		block("ClockRim", { 15, 24, -27.4 }, { 0.3, 6.6, 6.6 }, GOLD, {
			shape = "Cylinder",
			material = "Neon",
			rot = { 0, 90, 0 },
		})
	)
	for _, side in { -1, 1 } do
		for row = 0, 2 do
			local x, z = side * (20 + row * 5), -14 + row * 8
			table.insert(
				l,
				block("Desk", { x, 2.4, z }, { 4, 0.4, 3 }, { 200, 160, 110 }, { material = "Wood" })
			)
			table.insert(
				l,
				block("DeskLeg", { x, 1.1, z }, { 0.4, 2.2, 0.4 }, { 90, 90, 100 }, { material = "Metal" })
			)
			table.insert(
				l,
				block("Paper", { x, 2.65, z }, { 1.6, 0.05, 2 }, { 255, 246, 168 }, {
					material = "Neon",
					transparency = 0.2,
					rot = { 0, side * 15, 0 },
				})
			)
		end
	end
	for i = 0, 5 do
		table.insert(
			l,
			block("Line", { 0, 0.08, -18 + i * 6 }, { 44, 0.1, 0.25 }, MINT, {
				material = "Neon",
				transparency = 0.5,
			})
		)
	end
	Stages[2] = l
end

do -- The Big Stage: wooden boards, red curtains, footlights, and spotlights from above.
	local DARK, RED, GOLD, CREAM = { 20, 6, 10 }, { 150, 18, 40 }, { 255, 194, 77 }, { 255, 243, 214 }
	local l: { Piece } = {}
	shell(l, DARK, { 255, 77, 94 }, { 120, 70, 45 })
	for i = -5, 5 do
		table.insert(l, block("Board", { i * 4, 0.07, 0 }, { 0.15, 0.1, 44 }, { 80, 45, 30 }))
	end
	for i = -9, 9 do
		local deep = if i % 2 == 0 then 0.8 else 0
		table.insert(
			l,
			block("Curtain", { i * 3, 18, -25 + deep }, { 3.2, 38, 1.2 }, RED, { material = "Fabric" })
		)
	end
	table.insert(l, block("Valance", { 0, 34, -23.5 }, { 60, 5, 2 }, GOLD, { material = "Fabric" }))
	for i = -6, 6 do
		table.insert(
			l,
			block("Footlight", { i * 3.2, 0.5, 18 }, { 1.2, 0.8, 0.8 }, CREAM, { material = "Neon" })
		)
	end
	for _, x in { -12, 0, 12 } do
		table.insert(
			l,
			block("Spot", { x, 13, -6 }, { 6, 26, 6 }, CREAM, {
				material = "Neon",
				transparency = 0.85,
				rot = { 0, 0, x * 1.2 },
			})
		)
	end
	Stages[3] = l
end

do -- The Dark Arcade: pixel carpet, rows of dead cabinets along the back, a few screens still glowing.
	local DARK, NAVY, AMBER, BLUE = { 8, 10, 24 }, { 30, 34, 70 }, { 255, 160, 50 }, { 90, 190, 255 }
	local l: { Piece } = {}
	shell(l, DARK, AMBER, { 26, 34, 72 })
	-- Arcade carpet: a scatter of little neon shapes on the floor.
	for gx = -5, 5 do
		for gz = -4, 4 do
			if (gx * 3 + gz * 5) % 7 == 0 then
				local c = if (gx + gz) % 2 == 0 then AMBER else BLUE
				table.insert(
					l,
					block("Speck", { gx * 4, 0.07, gz * 4 }, { 0.8, 0.06, 0.8 }, c, {
						material = "Neon",
						transparency = 0.4,
						rot = { 0, 45, 0 },
					})
				)
			end
		end
	end
	-- Two rows of cabinets along the back wall. Most screens are off; every fourth one still glows.
	for i = -8, 8 do
		local x = i * 4
		table.insert(l, block("Cabinet", { x, 4, -24 }, { 3.4, 8, 3 }, NAVY))
		local on = i % 4 == 0
		table.insert(
			l,
			block("Screen", { x, 5.2, -22.45 }, { 2.8, 2.2, 0.1 }, if on then BLUE else { 14, 18, 40 }, {
				material = if on then "Neon" else "SmoothPlastic",
			})
		)
		table.insert(
			l,
			block("Marquee", { x, 7.6, -22.6 }, { 3.4, 0.7, 0.3 }, AMBER, {
				material = "Neon",
				transparency = if on then 0 else 0.6,
			})
		)
	end
	-- A big dark sign high over the cabinets, one letter still flickering.
	table.insert(
		l,
		block("Sign", { 0, 20, -27 }, { 30, 5, 1 }, { 20, 22, 44 }, {
			text = { text = "ARCADE", color = { 70, 60, 50 }, font = "LuckiestGuy" },
		})
	)
	table.insert(
		l,
		block(
			"Flicker",
			{ -11, 20, -26.4 },
			{ 3.6, 4, 0.2 },
			AMBER,
			{ material = "Neon", transparency = 0.3 }
		)
	)
	-- Ticket strips hanging from the ceiling like streamers, and coin-amber footlights.
	for _, x in { -18, -10, 10, 18 } do
		table.insert(
			l,
			block(
				"Tickets",
				{ x, 36, -14 },
				{ 1, 20, 0.1 },
				AMBER,
				{ material = "Fabric", transparency = 0.2 }
			)
		)
	end
	for i = -6, 6 do
		table.insert(
			l,
			block("Footlight", { i * 3.2, 0.5, 18 }, { 1.2, 0.8, 0.8 }, AMBER, { material = "Neon" })
		)
	end
	Stages[4] = l
end

do -- The Library Archive: tall shelves along the back, half of them already empty, brass lamps, falling dust.
	local DARK, OX, BRASS, DUST = { 20, 10, 16 }, { 86, 30, 44 }, { 240, 200, 120 }, { 190, 170, 255 }
	local BOOKS = { { 235, 80, 90 }, { 70, 170, 110 }, { 90, 130, 200 }, { 240, 200, 120 }, DUST }
	local l: { Piece } = {}
	shell(l, DARK, BRASS, { 70, 34, 44 })
	-- A long rug down the middle, like a reading room aisle.
	table.insert(l, block("Rug", { 0, 0.08, -2 }, { 16, 0.06, 34 }, { 120, 40, 56 }, { material = "Fabric" }))
	table.insert(l, block("RugEdge", { 0, 0.07, -2 }, { 17, 0.05, 35 }, BRASS, { material = "Fabric" }))
	-- Shelves along the back wall. The middle ones are full; the outer ones are already boxed up.
	for i = -5, 5 do
		local x = i * 6
		table.insert(l, block("Shelf", { x, 9, -25 }, { 5.6, 18, 2.4 }, OX, { material = "Wood" }))
		local full = math.abs(i) <= 2
		for row = 0, 4 do
			if full or (row + i) % 3 == 0 then
				for b = 0, 3 do
					table.insert(
						l,
						block(
							"Book",
							{ x - 1.8 + b * 1.2, 2.6 + row * 3.4, -23.7 },
							{ 0.9, 2.4, 0.2 },
							BOOKS[(b + row + i + 20) % #BOOKS + 1]
						)
					)
				end
			end
		end
	end
	-- Archive boxes stacked in front of the outer shelves.
	for _, x in { -26, -21, 21, 26 } do
		table.insert(
			l,
			block("Box", { x, 1.2, -19 }, { 3.4, 2.4, 3 }, { 196, 160, 110 }, { material = "Fabric" })
		)
		table.insert(
			l,
			block("Box", { x + 0.3, 3.4, -19 }, { 3, 2, 2.6 }, { 206, 172, 122 }, { material = "Fabric" })
		)
	end
	-- A big sign over the shelves, half the letters gone quiet.
	table.insert(
		l,
		block("Sign", { 0, 23, -27 }, { 30, 4, 1 }, { 40, 18, 26 }, {
			text = { text = "QUIET PLEASE", color = { 110, 90, 80 }, font = "LuckiestGuy" },
		})
	)
	-- Brass reading lamps along the front, and dust drifting down like snow.
	for i = -6, 6 do
		table.insert(l, block("Lamp", { i * 3.2, 0.5, 18 }, { 1.2, 0.8, 0.8 }, BRASS, { material = "Neon" }))
	end
	for i = 1, 18 do
		local x, y, z = (i * 7) % 50 - 25, 8 + (i * 5) % 26, (i * 11) % 30 - 18
		table.insert(
			l,
			block("Dust", { x, y, z }, { 0.4, 0.4, 0.4 }, DUST, { material = "Neon", transparency = 0.4 })
		)
	end
	Stages[5] = l
end

do -- The Still Lake: a floor of glassy water, a pier running off behind the enemies, lanterns nobody lit, and
	-- the dark Ferris wheel of the fair that never happened standing out on the water.
	local DARK, WATER, TEAL, ORANGE = { 10, 22, 28 }, { 50, 96, 110 }, { 120, 220, 230 }, { 255, 170, 80 }
	local WOOD, PAPER, STEEL = { 120, 96, 80 }, { 236, 226, 206 }, { 60, 76, 86 }
	local l: { Piece } = {}
	shell(l, DARK, ORANGE, WATER)
	-- Still water all around the floor, glassy, with a frozen ripple ring.
	table.insert(
		l,
		block("Lake", { 0, -0.9, 0 }, { 130, 0.2, 130 }, WATER, { material = "Glass", transparency = 0.1 })
	)
	for i = 0, 23 do
		local a = 2 * math.pi * i / 24
		local piece = block(
			"Ripple",
			{ 30 * math.cos(a), -0.7, 30 * math.sin(a) },
			{ 8, 0.06, 0.3 },
			TEAL,
			{ material = "Neon", transparency = 0.5 }
		)
		piece.rot = { 0, 90 - math.deg(a), 0 }
		table.insert(l, piece)
	end
	-- The pier, running back into the dark behind the enemies.
	table.insert(l, block("Pier", { 0, 0.1, -26 }, { 8, 0.4, 14 }, WOOD, { material = "Wood" }))
	for _, x in { -3.6, 3.6 } do
		for _, z in { -20, -24, -28 } do
			table.insert(
				l,
				block("Piling", { x, 0.6, z }, { 0.8, 2.4, 0.8 }, { 90, 70, 60 }, { material = "Wood" })
			)
		end
	end
	-- Lantern strings across the back, every lantern pale except one.
	for row = 0, 1 do
		local y, z = 22 + row * 4, -25 + row * 2
		table.insert(l, block("String", { 0, y + 0.6, z }, { 56, 0.1, 0.1 }, { 40, 50, 56 }))
		for i = -12, 12 do
			local lit = (i + row * 5) % 9 == 0
			table.insert(
				l,
				block(
					"Lantern",
					{ i * 2.2, y, z },
					{ 1, 1.1, 1 },
					if lit then ORANGE else PAPER,
					{ material = if lit then "Neon" else "Fabric" }
				)
			)
		end
	end
	-- The dark Ferris wheel out on the water, back left, and closed fair stalls back right.
	local cx, cy, cz, r = -20, 14, -26, 10
	for i = 0, 19 do
		local a = 2 * math.pi * i / 20
		local piece = block(
			"Wheel",
			{ cx + r * math.cos(a), cy + r * math.sin(a), cz },
			{ 3.2, 0.5, 0.5 },
			STEEL,
			{ material = "Metal" }
		)
		piece.rot = { 0, 0, math.deg(a) + 90 }
		table.insert(l, piece)
	end
	for i = 0, 3 do
		local piece = block("Spoke", { cx, cy, cz }, { 2 * r, 0.3, 0.3 }, STEEL, { material = "Metal" })
		piece.rot = { 0, 0, i * 45 }
		table.insert(l, piece)
	end
	for _, x in { 16, 23 } do
		table.insert(l, block("Stall", { x, 2, -22 }, { 5.6, 4, 3 }, WOOD, { material = "Wood" }))
		table.insert(
			l,
			block("Awning", { x, 5.2, -21 }, { 6, 0.4, 3.6 }, { 255, 110, 120 }, { material = "Fabric" })
		)
		table.insert(
			l,
			block("Shutter", { x, 2, -20.45 }, { 5, 3, 0.1 }, { 200, 210, 214 }, {
				text = { text = "CLOSED", color = { 70, 90, 110 }, font = "LuckiestGuy" },
			})
		)
	end
	-- A few lanterns floating on the floor's edge.
	for i = 0, 7 do
		local a = 2 * math.pi * i / 8 + 0.3
		table.insert(
			l,
			block(
				"FloatLantern",
				{ 21 * math.cos(a), 0.6, 21 * math.sin(a) },
				{ 0.9, 0.9, 0.9 },
				if i == 2 then ORANGE else PAPER,
				{ material = if i == 2 then "Neon" else "Fabric" }
			)
		)
	end
	Stages[6] = l
end
do -- The Blank Canvas: Ms. Hale's old art room going grey. Rows of tidy desks behind the enemies, easels with
	-- painted-over canvases, filing cabinets, a big mural on the back wall mostly rolled over in grey, and
	-- teal paint splashing back across the floor.
	local DARK, FLOOR, TEAL = { 24, 26, 32 }, { 96, 98, 106 }, { 70, 220, 200 }
	local DESK, CAB, CANVAS = { 110, 112, 122 }, { 130, 134, 142 }, { 200, 200, 196 }
	local WOOD, GOLD, RED = { 170, 110, 70 }, { 240, 200, 90 }, { 235, 80, 90 }
	local l: { Piece } = {}
	shell(l, DARK, TEAL, FLOOR)
	-- The mural on the back wall: bright stripes of an old painting, most of it rolled over in grey.
	local mural = { { 255, 120, 90 }, { 255, 210, 90 }, TEAL, { 140, 120, 255 }, { 120, 220, 120 } }
	for i, c in mural do
		table.insert(
			l,
			block("Mural", { -30 + i * 6, 14, -28.9 }, { 6, 16, 0.2 }, c, { material = "SmoothPlastic" })
		)
	end
	table.insert(l, block("PaintedOver", { -4, 14, -28.7 }, { 30, 16.4, 0.2 }, CANVAS))
	table.insert(
		l,
		block("Stamp", { 4, 19, -28.5 }, { 12, 2.4, 0.2 }, RED, {
			rot = { 0, 0, 8 },
			text = { text = "APPROVED", color = CANVAS, font = "LuckiestGuy" },
		})
	)
	-- Rows of identical desks, back right.
	for row = 0, 1 do
		for col = 0, 2 do
			local x, z = 12 + col * 7, -18 - row * 6
			table.insert(l, block("Desk", { x, 1.4, z }, { 4.6, 0.3, 2.6 }, DESK))
			table.insert(l, block("DeskLeg", { x, 0.6, z }, { 4.2, 1.2, 2.2 }, { 80, 82, 90 }))
			table.insert(l, block("Paper", { x, 1.6, z }, { 1.2, 0.05, 1.5 }, CANVAS))
		end
	end
	-- Easels with grey canvases, back left; the front one has a fresh teal splash.
	for i, x in { -26, -19, -12 } do
		local z = -20 + (i % 2) * 2
		table.insert(l, block("Easel", { x, 3.5, z - 0.6 }, { 0.3, 7, 0.3 }, WOOD, { material = "Wood" }))
		table.insert(l, block("Easel", { x - 1.4, 3, z }, { 0.3, 6.4, 0.3 }, WOOD, { material = "Wood" }))
		table.insert(l, block("Easel", { x + 1.4, 3, z }, { 0.3, 6.4, 0.3 }, WOOD, { material = "Wood" }))
		table.insert(l, block("Canvas", { x, 4.6, z + 0.2 }, { 3.6, 4.4, 0.2 }, CANVAS))
		if i == 3 then
			table.insert(
				l,
				block("Splash", { x + 0.4, 4.2, z + 0.35 }, { 1.8, 1.4, 0.05 }, TEAL, { material = "Neon" })
			)
		end
	end
	-- Filing cabinets along the side walls.
	for _, x in { -36, 36 } do
		for _, z in { -14, -6 } do
			table.insert(l, block("Cabinet", { x, 3, z }, { 3, 6, 4 }, CAB, { material = "Metal" }))
			table.insert(
				l,
				block("Handle", { x - (x / math.abs(x)) * 1.55, 4.4, z }, { 0.1, 0.3, 1.2 }, GOLD)
			)
		end
	end
	-- Teal splashes coming back on the floor, round the edge.
	for i = 0, 6 do
		local a = 2 * math.pi * i / 7 + 0.2
		local piece = block(
			"FloorSplash",
			{ 20 * math.cos(a), 0.1, 20 * math.sin(a) },
			{ 2.4 + (i % 3), 0.05, 1.4 + (i % 2) },
			TEAL,
			{ material = "Neon", transparency = 0.3 }
		)
		piece.rot = { 0, i * 40, 0 }
		table.insert(l, piece)
	end
	Stages[7] = l
end

do -- The Silent City: a grey street at night under the lake. Flat-roofed row houses with no doors behind the
	-- enemies, a dark street lamp on each side, pencil grid lines on the road, and a few warm lit windows.
	local DARK, FLOOR, WARM = { 22, 26, 36 }, { 84, 90, 102 }, { 255, 200, 90 }
	local HOUSE, ROOF, LINE = { 150, 156, 168 }, { 84, 90, 104 }, { 190, 210, 225 }
	local l: { Piece } = {}
	shell(l, DARK, WARM, FLOOR)
	-- Row houses along the back, all different heights, no doors.
	for i = 0, 6 do
		local x = -27 + i * 9
		local h = 10 + (i * 7) % 5 * 1.6
		table.insert(l, block("House", { x, h / 2, -24 }, { 8, h, 6 }, HOUSE))
		table.insert(l, block("Roof", { x, h + 0.2, -24 }, { 8.6, 0.4, 6.6 }, ROOF))
		for row = 0, 1 do
			for col = -1, 1, 2 do
				local lit = (i + row + col) % 4 == 0
				table.insert(
					l,
					block(
						if lit then "LitWindow" else "Window",
						{ x + col * 2, h - 3 - row * 3.2, -20.95 },
						{ 1.8, 2, 0.1 },
						if lit then WARM else ROOF,
						if lit then { material = "Neon" } else nil
					)
				)
			end
		end
	end
	-- Dark street lamps on either side.
	for _, x in { -30, 30 } do
		table.insert(l, block("LampPole", { x, 5, -10 }, { 0.6, 10, 0.6 }, ROOF, { material = "Metal" }))
		table.insert(l, block("LampHead", { x, 10.2, -10 }, { 1.8, 0.6, 1.8 }, HOUSE, { material = "Metal" }))
	end
	-- Pencil grid lines across the road.
	for i = -4, 4 do
		table.insert(
			l,
			block(
				"Grid",
				{ i * 7, 0.08, 0 },
				{ 0.12, 0.04, 40 },
				LINE,
				{ material = "Neon", transparency = 0.6 }
			)
		)
	end
	Stages[8] = l
end

return Stages
