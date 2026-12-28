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

return Stages
