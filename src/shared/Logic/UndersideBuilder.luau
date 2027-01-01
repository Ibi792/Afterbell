--!strict
-- Turns an Underside floor (from FloorGen) into greybox part specs: a square floor tile per room and
-- walls with door gaps where rooms link up. Pure logic; UndersideService turns specs into Parts.
-- Placeholder look, Isaac's Studio rooms replace this later. Colors are one place to restyle.
--
-- Rooms sit on a grid ROOM studs apart. Room (x, y) on the grid is centered at
-- origin + ((x - 1) * ROOM, 0, (y - 1) * ROOM). Each room builds its north and west walls; east and
-- south walls only on the outside edge, so a wall shared by two rooms is built once.
-- Room shapes (Logic/RoomShapes) add filler blocks and diagonal corner walls inside a room's square, and
-- a double room has no wall at all between its two halves.

-- selene: allow(incorrect_standard_library_use)
local RoomShapes = if script then require(script.Parent.RoomShapes) else require("./RoomShapes")

local UndersideBuilder = {}

UndersideBuilder.ROOM = 44 -- studs across a room
UndersideBuilder.WALL_HEIGHT = 12
UndersideBuilder.WALL_THICKNESS = 1
UndersideBuilder.FLOOR_THICKNESS = 1
UndersideBuilder.DOOR = 12 -- door gap width
UndersideBuilder.TILE = 11 -- floor checker tile size (4 x 4 per room)
UndersideBuilder.TILE_SHADE = 0.72 -- the second checker color is the room's color times this
UndersideBuilder.PILLAR = 3 -- corner pillar width

export type RGB = { number }
export type PartSpec = {
	name: string,
	kind: "floor" | "wall" | "detail", -- detail: tiles, trim and pillars (never in the floor/wall checks)
	room: number,
	pos: { number }, -- center { x, y, z }
	size: { number },
	color: RGB,
	material: string,
	collide: boolean?,
	rot: { number }?, -- degrees (x, y, z); only the diagonal corner walls use it
}

-- trim: the glowing strip color along the walls and on top of pillars.
export type Palette = { wall: RGB, floor: { [string]: RGB }, trim: RGB }

-- One signature look per world (night side: saturated and a little surreal). Isaac owns the final look.
UndersideBuilder.Palettes = {
	-- World 1, the After-Party: purple and hot pink.
	[1] = {
		wall = { 70, 40, 110 },
		floor = {
			start = { 60, 60, 90 },
			battle = { 120, 60, 160 },
			treasure = { 200, 160, 60 },
			safe = { 60, 150, 120 },
			stairs = { 70, 120, 200 },
			boss = { 190, 60, 120 },
		},
		trim = { 255, 80, 200 },
	},
	-- World 2, the Endless Exam: chalkboard green and gold-star yellow.
	[2] = {
		wall = { 35, 75, 55 },
		floor = {
			start = { 55, 70, 60 },
			battle = { 45, 110, 75 },
			treasure = { 235, 195, 50 },
			safe = { 120, 170, 200 },
			stairs = { 200, 170, 70 },
			boss = { 240, 200, 40 },
		},
		trim = { 255, 220, 90 },
	},
	-- World 3, the Big Stage: velvet curtain red and spotlight white.
	[3] = {
		wall = { 110, 20, 35 },
		floor = {
			start = { 70, 30, 40 },
			battle = { 150, 30, 50 },
			treasure = { 240, 200, 90 },
			safe = { 90, 110, 160 },
			stairs = { 200, 190, 180 },
			boss = { 245, 240, 230 },
		},
		trim = { 255, 196, 120 },
	},
	-- World 4, the Dark Arcade: power-cut navy, coin-slot amber, a few screens still glowing blue.
	[4] = {
		wall = { 24, 28, 58 },
		floor = {
			start = { 40, 44, 70 },
			battle = { 34, 46, 96 },
			treasure = { 245, 170, 50 },
			safe = { 70, 150, 170 },
			stairs = { 90, 170, 255 },
			boss = { 255, 140, 40 },
		},
		trim = { 255, 160, 50 },
	},
	-- World 5, the Library Archive: oxblood shelves, brass lamp light, dust like lavender snow.
	[5] = {
		wall = { 52, 22, 30 },
		floor = {
			start = { 70, 44, 50 },
			battle = { 84, 36, 46 },
			treasure = { 240, 200, 120 },
			safe = { 110, 150, 120 },
			stairs = { 190, 170, 255 },
			boss = { 235, 80, 90 },
		},
		trim = { 240, 200, 120 },
	},
	-- World 6, the Still Lake: glassy teal-grey water, unlit lanterns, warm orange coming back.
	[6] = {
		wall = { 26, 44, 52 },
		floor = {
			start = { 52, 76, 84 },
			battle = { 40, 66, 76 },
			treasure = { 255, 170, 80 },
			safe = { 120, 170, 150 },
			stairs = { 150, 210, 230 },
			boss = { 255, 130, 60 },
		},
		trim = { 255, 170, 80 },
	},
	-- World 7, the Blank Canvas: office grey walls and floors, teal paint splashing back.
	[7] = {
		wall = { 58, 60, 68 },
		floor = {
			start = { 92, 94, 102 },
			battle = { 74, 76, 84 },
			treasure = { 70, 220, 200 },
			safe = { 150, 170, 160 },
			stairs = { 190, 196, 206 },
			boss = { 70, 220, 200 },
		},
		trim = { 70, 220, 200 },
	},
	-- World 8, the Silent City: pencil-grey streets and walls, warm window light in the safe spots.
	[8] = {
		wall = { 72, 78, 92 },
		floor = {
			start = { 100, 106, 118 },
			battle = { 84, 90, 102 },
			treasure = { 255, 200, 90 },
			safe = { 240, 190, 120 },
			stairs = { 190, 210, 225 },
			boss = { 120, 128, 146 },
		},
		trim = { 255, 200, 90 },
	},
} :: { [number]: Palette }
UndersideBuilder.Colors = UndersideBuilder.Palettes[1] -- the default (world 1)

local function paletteFor(world: number?): Palette
	return UndersideBuilder.Palettes[world or 1] or UndersideBuilder.Colors
end

type Vec = { number }

-- Center of a room's floor top.
function UndersideBuilder.roomCenter(room: { x: number, y: number }, origin: Vec): Vec
	return {
		origin[1] + (room.x - 1) * UndersideBuilder.ROOM,
		origin[2],
		origin[3] + (room.y - 1) * UndersideBuilder.ROOM,
	}
end

local function find(floor: any, x: number, y: number): any
	for _, room in floor.rooms do
		if room.x == x and room.y == y then
			return room
		end
	end
	return nil
end

-- One wall edge. alongX: the wall runs along X (north/south edge), else along Z (west/east edge).
-- `fixed` is the edge's Z (alongX) or X (not alongX); `mid` its center on the other axis.
local function edge(
	out: { PartSpec },
	roomId: number,
	name: string,
	alongX: boolean,
	fixed: number,
	mid: number,
	y: number,
	door: boolean,
	palette: Palette
)
	local half = UndersideBuilder.ROOM / 2
	local segments = {}
	if door then
		local gap = UndersideBuilder.DOOR / 2
		table.insert(segments, { mid - half, mid - gap })
		table.insert(segments, { mid + gap, mid + half })
	else
		table.insert(segments, { mid - half, mid + half })
	end
	local h = UndersideBuilder.WALL_HEIGHT
	local t = UndersideBuilder.WALL_THICKNESS
	for i, seg in segments do
		local len = seg[2] - seg[1]
		local c = (seg[1] + seg[2]) / 2
		table.insert(out, {
			name = string.format("%s%d", name, i),
			kind = "wall",
			room = roomId,
			pos = if alongX then { c, y + h / 2, fixed } else { fixed, y + h / 2, c },
			size = if alongX then { len, h, t } else { t, h, len },
			color = palette.wall,
			material = "SmoothPlastic",
		})
		-- Glowing strips along the bottom and top of the wall, on both faces.
		for _, ty in { 0.5, h - 0.3 } do
			table.insert(out, {
				name = "Trim",
				kind = "detail",
				room = roomId,
				pos = if alongX then { c, y + ty, fixed } else { fixed, y + ty, c },
				size = if alongX then { len, 0.35, t + 0.3 } else { t + 0.3, 0.35, len },
				color = palette.trim,
				material = "Neon",
				collide = false,
			})
		end
	end
end

local function shade(c: RGB, f: number): RGB
	return { math.floor(c[1] * f), math.floor(c[2] * f), math.floor(c[3] * f) }
end

-- A checker of darker tiles on a room's floor (non-solid, just above it).
local function tiles(out: { PartSpec }, roomId: number, c: Vec, color: RGB)
	local n = math.floor(UndersideBuilder.ROOM / UndersideBuilder.TILE)
	local size = UndersideBuilder.ROOM / n
	local dark = shade(color, UndersideBuilder.TILE_SHADE)
	for i = 0, n - 1 do
		for j = 0, n - 1 do
			if (i + j) % 2 == 1 then
				table.insert(out, {
					name = "Tile",
					kind = "detail",
					room = roomId,
					pos = {
						c[1] - UndersideBuilder.ROOM / 2 + (i + 0.5) * size,
						c[2] + 0.03,
						c[3] - UndersideBuilder.ROOM / 2 + (j + 0.5) * size,
					},
					size = { size, 0.06, size },
					color = dark,
					material = "SmoothPlastic",
					collide = false,
				})
			end
		end
	end
end

-- Glowing strips along the bottom and top of a solid box (filler blocks and corner walls).
local function trimFor(
	out: { PartSpec },
	roomId: number,
	pos: Vec,
	size: Vec,
	rot: { number }?,
	palette: Palette
)
	local h = UndersideBuilder.WALL_HEIGHT
	for _, ty in { 0.5, h - 0.3 } do
		table.insert(out, {
			name = "Trim",
			kind = "detail",
			room = roomId,
			pos = { pos[1], pos[2] - h / 2 + ty, pos[3] },
			size = { size[1] + 0.3, 0.35, size[3] + 0.3 },
			color = palette.trim,
			material = "Neon",
			collide = false,
			rot = rot,
		})
	end
end

-- A room's shape: filler blocks and diagonal corner walls, in the wall color.
local function shapeParts(out: { PartSpec }, floor: any, room: any, c: Vec, palette: Palette)
	local half = UndersideBuilder.ROOM / 2
	local h = UndersideBuilder.WALL_HEIGHT
	local layout = RoomShapes.layout(floor, room, half)
	for i, b in layout.blocks do
		local pos = { c[1] + (b.x0 + b.x1) / 2, c[2] + h / 2, c[3] + (b.z0 + b.z1) / 2 }
		local size = { b.x1 - b.x0, h, b.z1 - b.z0 }
		table.insert(out, {
			name = "Filler" .. i,
			kind = "wall",
			room = room.id,
			pos = pos,
			size = size,
			color = palette.wall,
			material = "SmoothPlastic",
		})
		trimFor(out, room.id, pos, size, nil, palette)
	end
	for i, cut in layout.cuts do
		-- A wall slab across the corner, from `len` along one wall to `len` along the other.
		local mid = half - cut.len / 2
		local pos = { c[1] + cut.sx * mid, c[2] + h / 2, c[3] + cut.sz * mid }
		local size =
			{ cut.len * math.sqrt(2) + UndersideBuilder.WALL_THICKNESS, h, UndersideBuilder.WALL_THICKNESS }
		local rot = { 0, math.deg(math.atan2(cut.sz, cut.sx)), 0 }
		table.insert(out, {
			name = "Corner" .. i,
			kind = "wall",
			room = room.id,
			pos = pos,
			size = size,
			color = palette.wall,
			material = "SmoothPlastic",
			rot = rot,
		})
		trimFor(out, room.id, pos, size, rot, palette)
	end
end

-- `world` picks the colors (UndersideBuilder.Palettes); world 1 if missing.
function UndersideBuilder.build(floor: any, origin: Vec, world: number?): { PartSpec }
	local palette = paletteFor(world)
	local out: { PartSpec } = {}
	local pillars: { [string]: boolean } = {}
	local half = UndersideBuilder.ROOM / 2
	for _, room in floor.rooms do
		local c = UndersideBuilder.roomCenter(room, origin)
		local ft = UndersideBuilder.FLOOR_THICKNESS
		table.insert(out, {
			name = "Floor",
			kind = "floor",
			room = room.id,
			pos = { c[1], c[2] - ft / 2, c[3] },
			size = { UndersideBuilder.ROOM, ft, UndersideBuilder.ROOM },
			color = palette.floor[room.kind] or palette.floor.battle,
			material = "SmoothPlastic",
		})
		tiles(out, room.id, c, palette.floor[room.kind] or palette.floor.battle)
		local function linked(other: any): boolean
			return other ~= nil and table.find(room.doors, other.id) ~= nil
		end
		local function opened(other: any): boolean
			return other ~= nil and room.open ~= nil and table.find(room.open, other.id) ~= nil
		end
		local north = find(floor, room.x, room.y - 1)
		local west = find(floor, room.x - 1, room.y)
		if not opened(north) then
			edge(out, room.id, "WallN", true, c[3] - half, c[1], c[2], linked(north), palette)
		end
		if not opened(west) then
			edge(out, room.id, "WallW", false, c[1] - half, c[3], c[2], linked(west), palette)
		end
		shapeParts(out, floor, room, c, palette)
		if find(floor, room.x, room.y + 1) == nil then
			edge(out, room.id, "WallS", true, c[3] + half, c[1], c[2], false, palette)
		end
		if find(floor, room.x + 1, room.y) == nil then
			edge(out, room.id, "WallE", false, c[1] + half, c[3], c[2], false, palette)
		end
		-- Pillars on the room's corners (shared corners get one), with a glowing cap.
		for _, corner in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
			local px, pz = c[1] + corner[1] * half, c[3] + corner[2] * half
			local key = string.format("%d,%d", math.floor(px + 0.5), math.floor(pz + 0.5))
			if not pillars[key] then
				pillars[key] = true
				local p = UndersideBuilder.PILLAR
				local h = UndersideBuilder.WALL_HEIGHT + 1.5
				table.insert(out, {
					name = "Pillar",
					kind = "detail",
					room = room.id,
					pos = { px, c[2] + h / 2, pz },
					size = { p, h, p },
					color = shade(palette.wall, 0.7),
					material = "SmoothPlastic",
				})
				table.insert(out, {
					name = "PillarCap",
					kind = "detail",
					room = room.id,
					pos = { px, c[2] + h + 0.25, pz },
					size = { p + 0.4, 0.5, p + 0.4 },
					color = palette.trim,
					material = "Neon",
					collide = false,
				})
			end
		end
	end
	return out
end

-- Is a point inside a part spec's box? (For tests and placement checks.)
function UndersideBuilder.contains(spec: PartSpec, p: Vec): boolean
	for axis = 1, 3 do
		if math.abs(p[axis] - spec.pos[axis]) > spec.size[axis] / 2 + 1e-6 then
			return false
		end
	end
	return true
end

return UndersideBuilder
