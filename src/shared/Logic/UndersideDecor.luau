--!strict
-- Furniture and details for Underside rooms. Pure logic: turns a floor (from FloorGen) into decor part
-- specs, using the world's dressing (Data/UndersideDecor) and kits (Data/Kits). UndersideService builds them.
--
-- Each room gets a kit in each corner (facing the middle) and one wall kit per wall, beside the door gap.
-- The middle of the room stays clear of these for the stairs, the bench, the gift, the start spot and the enemies.
-- The middle gets a centerpiece instead (`centers`): flat or low in the lanes between the doors, solid bits
-- only in the diagonals.
-- Same floor in, same decor out.
-- Shaped rooms (Logic/RoomShapes) drop any kit that would poke into their filler or past a cut corner, and a
-- double room has no wall kits on the side that's open.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Decor) else require("./Decor")
-- selene: allow(incorrect_standard_library_use)
local UndersideBuilder = if script
	then require(script.Parent.UndersideBuilder)
	else require("./UndersideBuilder")
-- selene: allow(incorrect_standard_library_use)
local RoomShapes = if script then require(script.Parent.RoomShapes) else require("./RoomShapes")

local UndersideDecor = {}

UndersideDecor.CORNER = 18 -- corner kits stand this far from the room's middle on both axes
UndersideDecor.WALL_SLOT = 13 -- wall kits sit this far along the wall from its middle (doors are at the middle)

export type Dressing = {
	corners: { string },
	walls: { { kit: string, y: number } },
	accents: { { number } },
	centers: { [string]: { kit: string, lift: number?, accent: { number }? } }?,
}

UndersideDecor.CENTER_REACH = 13.5 -- centerpieces stay this close to the room's middle on both axes
UndersideDecor.LANE = 5 -- solid centerpiece parts keep this far from the lines between the doors

-- Where a room's kits go: a list of Decor placements around the room's middle (x, z).
function UndersideDecor.placements(
	room: { id: number },
	cx: number,
	cz: number,
	dressing: Dressing,
	open: { [string]: boolean }? -- sides with no wall (a double room): no wall kit there
): { Decor.Placement }
	local out: { Decor.Placement } = {}
	local c = UndersideDecor.CORNER
	local inner = UndersideBuilder.ROOM / 2 - UndersideBuilder.WALL_THICKNESS / 2
	local n = room.id
	local function accent(i: number): { number }
		return dressing.accents[(n + i) % #dressing.accents + 1]
	end
	-- Corners, turned so +Z points at the middle of the room.
	for i, corner in { { -1, -1, 45 }, { 1, -1, -45 }, { -1, 1, 135 }, { 1, 1, -135 } } do
		table.insert(out, {
			kit = dressing.corners[(n + i) % #dressing.corners + 1],
			zone = "Underside",
			x = cx + corner[1] * c,
			z = cz + corner[2] * c,
			yaw = corner[3],
			accent = accent(i),
		})
	end
	-- Walls: north (yaw 0), east (-90), south (180), west (90). Alternate sides of the door per room.
	local side = if n % 2 == 0 then 1 else -1
	local s = UndersideDecor.WALL_SLOT
	for i, wall in
		{
			{ side * s, -inner, 0, "N" },
			{ inner, side * s, -90, "E" },
			{ -side * s, inner, 180, "S" },
			{ -inner, -side * s, 90, "W" },
		}
	do
		if open and open[wall[4]] then
			continue
		end
		local w = dressing.walls[(n + i) % #dressing.walls + 1]
		table.insert(out, {
			kit = w.kit,
			zone = "Underside",
			x = cx + wall[1],
			z = cz + wall[2],
			y = w.y,
			yaw = wall[3],
			accent = accent(i + 4),
		})
	end
	return out
end

-- How high the room's own prop (the gift) sits, so it rests on top of the centerpiece.
function UndersideDecor.lift(dressing: Dressing, kind: string): number
	local center = dressing.centers and dressing.centers[kind]
	return if center and center.lift then center.lift else 0
end

-- The centerpiece placement for a room, or nil if its kind has none.
function UndersideDecor.centerPlacement(
	room: { id: number, kind: string },
	cx: number,
	cz: number,
	dressing: Dressing
): Decor.Placement?
	local center = dressing.centers and dressing.centers[room.kind]
	if not center then
		return nil
	end
	return { kit = center.kit, zone = "Underside", x = cx, z = cz, accent = center.accent }
end

-- Every centerpiece part for a floor (the middle of each room). Same floor in, same parts out.
function UndersideDecor.centers(
	floor: any,
	origin: { number },
	dressing: Dressing,
	kits: { [string]: { Decor.Piece } }
): { Decor.Spec }
	local out: { Decor.Spec } = {}
	for _, room in floor.rooms do
		local c = UndersideBuilder.roomCenter(room, origin)
		local p = UndersideDecor.centerPlacement(room, c[1], c[3], dressing)
		if p then
			for _, spec in Decor.place(kits, p, c[2]) do
				table.insert(out, spec)
			end
		end
	end
	return out
end

-- Every decor part for a floor. `origin` is the same as UndersideBuilder.build's.
function UndersideDecor.build(
	floor: any,
	origin: { number },
	dressing: Dressing,
	kits: { [string]: { Decor.Piece } }
): { Decor.Spec }
	local out: { Decor.Spec } = {}
	for _, room in floor.rooms do
		local c = UndersideBuilder.roomCenter(room, origin)
		local half = UndersideBuilder.ROOM / 2
		local layout = RoomShapes.layout(floor, room, half)
		for _, p in UndersideDecor.placements(room, c[1], c[3], dressing, layout.open) do
			local specs = Decor.place(kits, p, c[2])
			-- A kit stays whole or goes: none of its parts may reach into the room's filler.
			local fits = true
			for _, spec in specs do
				local b = Decor.bounds(spec)
				local box = {
					x0 = b.pos[1] - b.size[1] / 2 - c[1],
					x1 = b.pos[1] + b.size[1] / 2 - c[1],
					z0 = b.pos[3] - b.size[3] / 2 - c[3],
					z1 = b.pos[3] + b.size[3] / 2 - c[3],
				}
				if not RoomShapes.boxClear(layout, box, half) then
					fits = false
					break
				end
			end
			if fits then
				for _, spec in specs do
					table.insert(out, spec)
				end
			end
		end
	end
	return out
end

-- The Silent City's lit windows (Data/Worlds `windows`): one little house per rallied friend, in the start
-- room of every floor, its window glowing in that friend's color. `colors` is one color per friend, in
-- order; past WINDOW_SLOTS the rest share nothing (there are only 8 side Bond friends). Each house stands
-- in a diagonal of the middle, out of the lanes between the doors, facing the middle.
UndersideDecor.WINDOW_SLOTS = 8
local WINDOW_SPOTS = {
	{ -7, -11.5, 0 },
	{ 7, 11.5, 180 },
	{ 11.5, -7, -90 },
	{ -11.5, 7, 90 },
	{ -11.5, -7, 90 },
	{ 11.5, 7, -90 },
	{ 7, -11.5, 0 },
	{ -7, 11.5, 180 },
}

function UndersideDecor.windows(
	floor: any,
	origin: { number },
	colors: { { number } },
	kits: { [string]: { Decor.Piece } }
): { Decor.Spec }
	local out: { Decor.Spec } = {}
	local start = nil
	for _, room in floor.rooms do
		if room.id == floor.start then
			start = room
		end
	end
	if start == nil then
		return out
	end
	local c = UndersideBuilder.roomCenter(start, origin)
	for i, color in colors do
		local spot = WINDOW_SPOTS[i]
		if spot == nil then
			break
		end
		local p: Decor.Placement = {
			kit = "LitWindow",
			zone = "Underside",
			x = c[1] + spot[1],
			z = c[3] + spot[2],
			yaw = spot[3],
			accent = color,
		}
		for _, spec in Decor.place(kits, p, c[2]) do
			table.insert(out, spec)
		end
	end
	return out
end

return UndersideDecor
