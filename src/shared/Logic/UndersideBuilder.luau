--!strict
-- Turns an Underside floor (from FloorGen) into greybox part specs: a square floor tile per room and
-- walls with door gaps where rooms link up. Pure logic; UndersideService turns specs into Parts.
-- Placeholder look, Isaac's Studio rooms replace this later. Colors are one place to restyle.
--
-- Rooms sit on a grid ROOM studs apart. Room (x, y) on the grid is centered at
-- origin + ((x - 1) * ROOM, 0, (y - 1) * ROOM). Each room builds its north and west walls; east and
-- south walls only on the outside edge, so a wall shared by two rooms is built once.

local UndersideBuilder = {}

UndersideBuilder.ROOM = 44 -- studs across a room
UndersideBuilder.WALL_HEIGHT = 12
UndersideBuilder.WALL_THICKNESS = 1
UndersideBuilder.FLOOR_THICKNESS = 1
UndersideBuilder.DOOR = 12 -- door gap width

export type RGB = { number }
export type PartSpec = {
	name: string,
	kind: "floor" | "wall",
	room: number,
	pos: { number }, -- center { x, y, z }
	size: { number },
	color: RGB,
	material: string,
}

export type Palette = { wall: RGB, floor: { [string]: RGB } }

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
	end
end

-- `world` picks the colors (UndersideBuilder.Palettes); world 1 if missing.
function UndersideBuilder.build(floor: any, origin: Vec, world: number?): { PartSpec }
	local palette = paletteFor(world)
	local out: { PartSpec } = {}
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
		local function linked(other: any): boolean
			return other ~= nil and table.find(room.doors, other.id) ~= nil
		end
		local north = find(floor, room.x, room.y - 1)
		local west = find(floor, room.x - 1, room.y)
		edge(out, room.id, "WallN", true, c[3] - half, c[1], c[2], linked(north), palette)
		edge(out, room.id, "WallW", false, c[1] - half, c[3], c[2], linked(west), palette)
		if find(floor, room.x, room.y + 1) == nil then
			edge(out, room.id, "WallS", true, c[3] + half, c[1], c[2], false, palette)
		end
		if find(floor, room.x + 1, room.y) == nil then
			edge(out, room.id, "WallE", false, c[1] + half, c[3], c[2], false, palette)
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
