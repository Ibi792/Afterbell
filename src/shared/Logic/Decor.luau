--!strict
-- Decor: furniture and details built from small recipes ("kits" in Data/Kits) and placed by Data/Decor.
-- Pure logic, no Roblox APIs. Turns placements into part specs that WorldBuilder makes into real Parts.
--
-- A kit is a list of pieces in its own little space: origin on the floor (or on the wall, for wall kits),
-- +Y up. Wall kits face +Z, so +Z points into the room. A placement turns the kit by `yaw` degrees around Y
-- (same as Roblox's CFrame.Angles(0, yaw, 0)) and moves it to x, z, `y` studs above the zone's floor.

-- selene: allow(incorrect_standard_library_use)
local HubBuilder = if script then require(script.Parent.HubBuilder) else require("./HubBuilder")

local Decor = {}

export type TextSpec = {
	text: string,
	font: string?, -- an Enum.Font name, falls back to a bold font
	color: { number }?,
	face: string?, -- an Enum.NormalId name, default "Back" (+Z, into the room)
}

export type LightSpec = {
	kind: string?, -- "Point" (default) or "Surface"
	range: number,
	brightness: number,
	color: { number },
	face: string?, -- Surface lights: which face shines
}

export type Piece = {
	name: string,
	pos: { number }, -- center, in the kit's space
	size: { number },
	color: { number },
	material: string?,
	shape: string?, -- "Block" (default), "Cylinder" (along its X), "Ball", "Wedge"
	rot: { number }?, -- degrees, applied Y then X then Z (CFrame.fromEulerAnglesYXZ)
	collide: boolean?, -- default true
	transparency: number?,
	reflectance: number?,
	accent: boolean?, -- takes the placement's accent color, if it has one
	light: LightSpec?,
	text: TextSpec?,
}

export type Placement = {
	kit: string,
	zone: string,
	x: number,
	z: number,
	y: number?, -- studs above the zone's floor
	yaw: number?,
	accent: { number }?,
	text: string?, -- replaces the text of every piece with text (posters)
}

export type Spec = {
	name: string,
	kind: "decor",
	zone: string,
	pos: { number },
	size: { number },
	color: { number },
	material: string,
	shape: string?,
	rot: { number }?,
	collide: boolean,
	transparency: number?,
	reflectance: number?,
	light: LightSpec?,
	text: TextSpec?,
}

Decor.SHAPES = { Block = true, Cylinder = true, Ball = true, Wedge = true }
Decor.WALL_PAD = 1.5 -- wall kits may stick this far past their zone's edge (door frames)

-- Turns a kit-space offset by `yaw` degrees, the way CFrame.Angles(0, yaw, 0) does.
function Decor.turn(x: number, z: number, yaw: number): (number, number)
	local r = math.rad(yaw)
	local c, s = math.cos(r), math.sin(r)
	return x * c + z * s, -x * s + z * c
end

-- The top of a zone's floor at a point: ground floors poke FLOOR_LIP above the baseplate.
function Decor.floorTop(zone: HubBuilder.Zone, x: number, z: number): number
	local lip = if zone.floorY == 0 and zone.stairs == nil then HubBuilder.FLOOR_LIP else 0
	return HubBuilder.heightAt(zone, x, z) + lip
end

-- Every part for one placement.
function Decor.expand(layout: HubBuilder.Layout, kits: { [string]: { Piece } }, p: Placement): { Spec }
	local kit = kits[p.kit]
	assert(kit, "Unknown kit " .. tostring(p.kit))
	local zone = HubBuilder.findZone(layout, p.zone)
	local baseY = (if zone then Decor.floorTop(zone, p.x, p.z) else 0) + (p.y or 0)
	local yaw = p.yaw or 0
	local out: { Spec } = {}
	for _, piece in kit do
		local dx, dz = Decor.turn(piece.pos[1], piece.pos[3], yaw)
		local rot = piece.rot or { 0, 0, 0 }
		local text = piece.text
		if text and p.text then
			text = table.clone(text)
			text.text = p.text
		end
		table.insert(out, {
			name = piece.name,
			kind = "decor",
			zone = p.zone,
			pos = { p.x + dx, baseY + piece.pos[2], p.z + dz },
			size = table.clone(piece.size),
			color = if piece.accent and p.accent then p.accent else piece.color,
			material = piece.material or "SmoothPlastic",
			shape = piece.shape,
			rot = if yaw ~= 0 or piece.rot then { rot[1], rot[2] + yaw, rot[3] } else nil,
			collide = piece.collide ~= false,
			transparency = piece.transparency,
			reflectance = piece.reflectance,
			light = piece.light,
			text = text,
		})
	end
	return out
end

-- Every decor part for a list of placements, in order.
function Decor.build(
	layout: HubBuilder.Layout,
	kits: { [string]: { Piece } },
	placements: { Placement }
): { Spec }
	local out: { Spec } = {}
	for _, p in placements do
		for _, spec in Decor.expand(layout, kits, p) do
			table.insert(out, spec)
		end
	end
	return out
end

-- Wainscoting: a lower wall panel and a thin rail along the inside of a zone's walls, with gaps for doors.
function Decor.wainscot(
	layout: HubBuilder.Layout,
	zoneId: string,
	height: number,
	panel: { number },
	rail: { number }
): { Spec }
	local zone = assert(HubBuilder.findZone(layout, zoneId), "Unknown zone " .. zoneId)
	local a = zone.area
	local t = HubBuilder.WALL_THICKNESS
	local depth = 0.15
	local openings: { [string]: { { number } } } = { north = {}, south = {}, west = {}, east = {} }
	for _, door in layout.doors do
		local side = HubBuilder.doorSide(zone, door)
		if side and (door.between[1] == zoneId or door.between[2] == zoneId) then
			local center = if side == "north" or side == "south" then door.x else door.z
			table.insert(openings[side], { center - door.width / 2, center + door.width / 2 })
		end
	end
	local out: { Spec } = {}
	local function strip(
		name: string,
		x0: number,
		x1: number,
		z0: number,
		z1: number,
		y0: number,
		y1: number,
		c
	)
		table.insert(out, {
			name = name,
			kind = "decor",
			zone = zoneId,
			pos = { (x0 + x1) / 2, zone.floorY + (y0 + y1) / 2, (z0 + z1) / 2 },
			size = { x1 - x0, y1 - y0, z1 - z0 },
			color = c,
			material = "Wood",
			collide = false,
		})
	end
	local inN, inS, inW, inE = a.minZ + t, a.maxZ - t, a.minX + t, a.maxX - t
	for _, part in
		{ { "Panel", 0, height, depth, panel }, { "Rail", height, height + 0.35, depth + 0.1, rail } }
	do
		local name, y0, y1, d, c = part[1], part[2], part[3], part[4], part[5]
		for _, s in HubBuilder.cutSegment(inW, inE, openings.north) do
			strip(name, s[1], s[2], inN, inN + d, y0, y1, c)
		end
		for _, s in HubBuilder.cutSegment(inW, inE, openings.south) do
			strip(name, s[1], s[2], inS - d, inS, y0, y1, c)
		end
		for _, s in HubBuilder.cutSegment(inN + d, inS - d, openings.west) do
			strip(name, inW, inW + d, s[1], s[2], y0, y1, c)
		end
		for _, s in HubBuilder.cutSegment(inN + d, inS - d, openings.east) do
			strip(name, inE - d, inE, s[1], s[2], y0, y1, c)
		end
	end
	return out
end

-- Checkered floor tiles inside a zone's walls: every other tile in `color` (the floor shows between them),
-- with an optional border strip of `border` color along the walls. Tiles are flat and not solid.
-- The tile size is stretched a little so a whole number of tiles fits each way.
function Decor.tiles(
	layout: HubBuilder.Layout,
	zoneId: string,
	size: number,
	color: { number },
	border: { number }?
): { Spec }
	local zone = assert(HubBuilder.findZone(layout, zoneId), "Unknown zone " .. zoneId)
	assert(zone.stairs == nil, "Tiles only go on flat floors")
	assert(size > 0, "Tile size must be above 0")
	local a = zone.area
	local t = HubBuilder.WALL_THICKNESS
	local top = Decor.floorTop(zone, a.minX, a.minZ)
	local thick = 0.04
	local y = top + thick / 2
	local out: { Spec } = {}
	local function flat(name: string, x0: number, x1: number, z0: number, z1: number, c: { number })
		table.insert(out, {
			name = name,
			kind = "decor",
			zone = zoneId,
			pos = { (x0 + x1) / 2, y, (z0 + z1) / 2 },
			size = { x1 - x0, thick, z1 - z0 },
			color = c,
			material = "SmoothPlastic",
			collide = false,
		})
	end
	local x0, x1, z0, z1 = a.minX + t, a.maxX - t, a.minZ + t, a.maxZ - t
	if border then
		local b = math.min(0.6, size / 4)
		flat("TileBorder", x0, x1, z0, z0 + b, border)
		flat("TileBorder", x0, x1, z1 - b, z1, border)
		flat("TileBorder", x0, x0 + b, z0 + b, z1 - b, border)
		flat("TileBorder", x1 - b, x1, z0 + b, z1 - b, border)
		x0, x1, z0, z1 = x0 + b, x1 - b, z0 + b, z1 - b
	end
	local cols = math.max(1, math.round((x1 - x0) / size))
	local rows = math.max(1, math.round((z1 - z0) / size))
	local w, d = (x1 - x0) / cols, (z1 - z0) / rows
	for i = 0, cols - 1 do
		for j = 0, rows - 1 do
			if (i + j) % 2 == 0 then
				flat("Tile", x0 + i * w, x0 + (i + 1) * w, z0 + j * d, z0 + (j + 1) * d, color)
			end
		end
	end
	return out
end

-- The axis-aligned box around a (maybe turned) spec, as a spec HubBuilder.overlaps understands.
function Decor.bounds(spec: Spec): HubBuilder.PartSpec
	local hx, hy, hz = spec.size[1] / 2, spec.size[2] / 2, spec.size[3] / 2
	local ex, ey, ez = hx, hy, hz
	local rot = spec.rot
	if rot then
		-- Rotation matrix for Y * X * Z (fromEulerAnglesYXZ). Extent = sum of |row| * half sizes.
		local x, y, z = math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3])
		local cx, sx, cy, sy, cz, sz =
			math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
		local m = {
			{ cy * cz + sy * sx * sz, -cy * sz + sy * sx * cz, sy * cx },
			{ cx * sz, cx * cz, -sx },
			{ -sy * cz + cy * sx * sz, sy * sz + cy * sx * cz, cy * cx },
		}
		local function extent(row: { number }): number
			return math.abs(row[1]) * hx + math.abs(row[2]) * hy + math.abs(row[3]) * hz
		end
		ex, ey, ez = extent(m[1]), extent(m[2]), extent(m[3])
	end
	return {
		name = spec.name,
		kind = "prop",
		zone = spec.zone,
		pos = table.clone(spec.pos),
		size = { ex * 2, ey * 2, ez * 2 },
		color = spec.color,
		material = spec.material,
	}
end

-- Checks kits and placements. Returns a list of problems (empty = fine).
function Decor.validate(
	layout: HubBuilder.Layout,
	kits: { [string]: { Piece } },
	placements: { Placement }
): { string }
	local problems = {}
	local function bad(what: string, why: string)
		table.insert(problems, what .. ": " .. why)
	end
	for name, kit in kits do
		if #kit == 0 then
			bad(name, "kit has no pieces")
		end
		for _, piece in kit do
			local where = name .. "." .. piece.name
			if not HubBuilder.Materials[piece.material or "SmoothPlastic"] then
				bad(where, "unknown material " .. tostring(piece.material))
			end
			if piece.shape and not Decor.SHAPES[piece.shape] then
				bad(where, "unknown shape " .. piece.shape)
			end
			for i = 1, 3 do
				if not (piece.size[i] > 0) then
					bad(where, "needs a size above 0")
				end
			end
		end
	end
	for i, p in placements do
		local what = string.format("placement %d (%s)", i, tostring(p.kit))
		local zone = HubBuilder.findZone(layout, p.zone)
		if kits[p.kit] == nil then
			bad(what, "unknown kit")
		elseif zone == nil then
			bad(what, "unknown zone " .. tostring(p.zone))
		else
			local a = zone.area
			local pad = Decor.WALL_PAD
			if p.x < a.minX - pad or p.x > a.maxX + pad or p.z < a.minZ - pad or p.z > a.maxZ + pad then
				bad(what, "isn't in " .. p.zone)
			end
		end
	end
	return problems
end

return Decor
