--!strict
-- Room shapes for Underside floors. Pure logic: no Roblox APIs.
--
-- FloorGen still lays rooms on a square grid, and every room still owns a full square cell with doors in the
-- middle of its walls. A shape only adds solid filler inside the cell, so the grid, the doors and the
-- reachability checks don't change:
--   square: as before.
--   cut:    the four corners are cut off by diagonal walls.
--   hall:   a narrow hall running north-south (turn 0) or west-east (turn 1), with short stubs out to any
--           side doors.
--   notch:  one corner is filled in, so the room reads as an L (turn = which corner: 0 NE, 1 SE, 2 SW, 3 NW).
--   double: not a shape of its own. Two linked battle rooms have no wall between them (`open`), so they
--           make one big room.
--
-- Rules every shape keeps (tested): the middle OPEN x OPEN box stays clear (centerpieces, the bench, the
-- gift, the stairs and the enemies live there), and a door-wide lane from every door to the middle stays clear.
--
-- Local coordinates: x runs east, z runs south (north is -z, same as the grid's y), (0, 0) is the room's middle.

local RoomShapes = {}

export type Shape = "square" | "cut" | "hall" | "notch"

RoomShapes.OPEN = 14 -- the middle box (half size) that every shape leaves clear
RoomShapes.LANE = 6 -- half a door gap: filler stays this far off the lines through the doors
RoomShapes.CUT = 10 -- how far along each wall a cut corner reaches
RoomShapes.DOUBLE_CHANCE = 60 -- percent chance a floor gets one double room
-- How often each shape comes up for rooms that can have one (start and boss rooms stay square).
RoomShapes.WEIGHTS = {
	{ shape = "square", weight = 2 },
	{ shape = "cut", weight = 2 },
	{ shape = "hall", weight = 2 },
	{ shape = "notch", weight = 2 },
} :: { { shape: Shape, weight: number } }

export type Side = "N" | "E" | "S" | "W"
export type Box = { x0: number, x1: number, z0: number, z1: number }
export type Cut = { sx: number, sz: number, len: number } -- corner (sx, sz) is cut `len` studs along each wall
export type Layout = {
	shape: Shape,
	blocks: { Box }, -- solid filler, full wall height
	cuts: { Cut },
	open: { [Side]: boolean }, -- sides with no wall at all (double rooms)
	doors: { [Side]: boolean }, -- sides with a door or an open wall
}

local SIDES: { { side: Side, dx: number, dy: number } } = {
	{ side = "N", dx = 0, dy = -1 },
	{ side = "E", dx = 1, dy = 0 },
	{ side = "S", dx = 0, dy = 1 },
	{ side = "W", dx = -1, dy = 0 },
}
RoomShapes.SIDES = SIDES

-- Which side of `room` the room `other` is on, or nil if they don't touch.
function RoomShapes.sideOf(room: any, other: any): Side?
	for _, s in SIDES do
		if other.x == room.x + s.dx and other.y == room.y + s.dy then
			return s.side
		end
	end
	return nil
end

local function sidesOf(floor: any, room: any, ids: { number }?): { [Side]: boolean }
	local out: { [Side]: boolean } = {}
	for _, id in ids or {} do
		local other = floor.rooms[id]
		local side = other and RoomShapes.sideOf(room, other)
		if side then
			out[side] = true
		end
	end
	return out
end

-- Mirror a box from the north-east quadrant into the corner (sx, sz).
local function mirror(b: Box, sx: number, sz: number): Box
	local xa, xb = b.x0 * sx, b.x1 * sx
	local za, zb = b.z0 * sz, b.z1 * sz
	return { x0 = math.min(xa, xb), x1 = math.max(xa, xb), z0 = math.min(za, zb), z1 = math.max(za, zb) }
end

local CORNERS = { { 1, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 } } -- NE, SE, SW, NW (turn 0 to 3)

-- The filler for one room. `half` is half the room's width (UndersideBuilder.ROOM / 2).
function RoomShapes.layout(floor: any, room: any, half: number): Layout
	local shape: Shape = room.shape or "square"
	local open = sidesOf(floor, room, room.open)
	local doors = sidesOf(floor, room, room.doors)
	local out: Layout = { shape = shape, blocks = {}, cuts = {}, open = open, doors = doors }
	local o, l = RoomShapes.OPEN, RoomShapes.LANE
	if shape == "cut" then
		for _, c in CORNERS do
			table.insert(out.cuts, { sx = c[1], sz = c[2], len = RoomShapes.CUT })
		end
	elseif shape == "hall" then
		-- Filler along both long sides, split around a side door so a stub reaches it.
		local northSouth = (room.turn or 0) % 2 == 0
		for _, sign in { 1, -1 } do
			local side: Side = if northSouth
				then (if sign == 1 then "E" else "W")
				else (if sign == 1 then "S" else "N")
			local spans = if doors[side] then { { -half, -l }, { l, half } } else { { -half, half } }
			for _, span in spans do
				local a, b = math.min(sign * o, sign * half), math.max(sign * o, sign * half)
				if northSouth then
					table.insert(out.blocks, { x0 = a, x1 = b, z0 = span[1], z1 = span[2] })
				else
					table.insert(out.blocks, { x0 = span[1], x1 = span[2], z0 = a, z1 = b })
				end
			end
		end
	elseif shape == "notch" then
		-- The corner quadrant past the door lanes, minus the middle box: an L with a step on the inside.
		local c = CORNERS[(room.turn or 0) % 4 + 1]
		table.insert(out.blocks, mirror({ x0 = o, x1 = half, z0 = -half, z1 = -l }, c[1], -c[2]))
		table.insert(out.blocks, mirror({ x0 = l, x1 = o, z0 = -half, z1 = -o }, c[1], -c[2]))
	end
	return out
end

-- Is a point (local x, z) somewhere you can stand?
function RoomShapes.isOpen(layout: Layout, x: number, z: number, half: number): boolean
	if math.abs(x) > half or math.abs(z) > half then
		return false
	end
	for _, b in layout.blocks do
		if x > b.x0 and x < b.x1 and z > b.z0 and z < b.z1 then
			return false
		end
	end
	for _, c in layout.cuts do
		if (half - c.sx * x) + (half - c.sz * z) < c.len then
			return false
		end
	end
	return true
end

-- Does a box (local, x0..x1 by z0..z1) stay clear of all filler? Touching is fine.
function RoomShapes.boxClear(layout: Layout, box: Box, half: number): boolean
	local eps = 1e-6
	for _, b in layout.blocks do
		if box.x0 < b.x1 - eps and box.x1 > b.x0 + eps and box.z0 < b.z1 - eps and box.z1 > b.z0 + eps then
			return false
		end
	end
	for _, c in layout.cuts do
		-- The corner of the box nearest the cut corner is the one that could cross the diagonal.
		local x = if c.sx > 0 then box.x1 else box.x0
		local z = if c.sz > 0 then box.z1 else box.z0
		if (half - c.sx * x) + (half - c.sz * z) < c.len - eps then
			return false
		end
	end
	return true
end

-- How far from the middle enemies may wander in this room (both axes).
function RoomShapes.roam(room: any, default: number): number
	if (room.shape or "square") == "square" then
		return default
	end
	return math.min(default, RoomShapes.OPEN - 2)
end

local function weighted(rng: (number, number) -> number): Shape
	local total = 0
	for _, w in RoomShapes.WEIGHTS do
		total += w.weight
	end
	local roll = rng(1, total)
	for _, w in RoomShapes.WEIGHTS do
		roll -= w.weight
		if roll <= 0 then
			return w.shape
		end
	end
	return "square"
end

-- Gives every room a shape (and maybe one double room). Same floor and rng in, same shapes out.
function RoomShapes.assign(floor: any, rng: (number, number) -> number)
	-- Double room first: a linked pair of battle rooms, lower id first so it's stable.
	local candidates = {}
	for _, room in floor.rooms do
		room.shape = "square"
		room.turn = 0
		room.open = {}
	end
	for _, room in floor.rooms do
		if room.kind == "battle" then
			for _, id in room.doors do
				local other = floor.rooms[id]
				if id > room.id and other.kind == "battle" then
					table.insert(candidates, { room, other })
				end
			end
		end
	end
	local doubled: { [number]: boolean } = {}
	if #candidates > 0 and rng(1, 100) <= RoomShapes.DOUBLE_CHANCE then
		local pair = candidates[rng(1, #candidates)]
		table.insert(pair[1].open, pair[2].id)
		table.insert(pair[2].open, pair[1].id)
		doubled[pair[1].id] = true
		doubled[pair[2].id] = true
	end
	for _, room in floor.rooms do
		if room.kind == "start" or room.kind == "boss" or doubled[room.id] then
			continue
		end
		local shape = weighted(rng)
		room.shape = shape
		if shape == "hall" then
			-- Run the hall the way most doors go; a tie is a coin flip.
			local d = sidesOf(floor, room, room.doors)
			local ns = (if d.N then 1 else 0) + (if d.S then 1 else 0)
			local we = (if d.E then 1 else 0) + (if d.W then 1 else 0)
			room.turn = if ns > we then 0 elseif we > ns then 1 else rng(0, 1)
		elseif shape == "notch" then
			room.turn = rng(0, 3)
		end
	end
end

return RoomShapes
