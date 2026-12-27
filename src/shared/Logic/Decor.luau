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
	showAfter: string?, -- a Story beat id: only there for players once it has happened (Story.hubLook)
	darkAfter: string?, -- a Story beat id: lights off for players once it has happened
	lightWorld: number?, -- a world id: once its boss is beaten, showAfter and darkAfter are undone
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
	showAfter: string?,
	darkAfter: string?,
	lightWorld: number?,
}

Decor.SHAPES = { Block = true, Cylinder = true, Ball = true, Wedge = true }
Decor.OUTSIDE = "Outside" -- placements outside every zone, on the ground (trees, outer windows)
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
	local zone = HubBuilder.findZone(layout, p.zone)
	return Decor.place(kits, p, if zone then Decor.floorTop(zone, p.x, p.z) else 0)
end

-- Every part for one placement on a floor whose top is at `floorY` (for floors outside the hub layout).
function Decor.place(kits: { [string]: { Piece } }, p: Placement, floorY: number): { Spec }
	local kit = kits[p.kit]
	assert(kit, "Unknown kit " .. tostring(p.kit))
	local baseY = floorY + (p.y or 0)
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
			showAfter = p.showAfter,
			darkAfter = p.darkAfter,
			lightWorld = p.lightWorld,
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

export type Roof = {
	over: string, -- the zone it covers
	color: { number },
	rim: { number }, -- the low edge around the outside
}

Decor.ROOF_THICKNESS = 0.8
Decor.RIM = 0.6 -- width and height of the rim

-- Flat roofs on top of zones' walls, so the school looks like a building from outside. Each roof gets a
-- rim along its outer edges, but not where it meets another roof. Roofs aren't solid (the camera looks
-- through them) and the client hides them while you're inside (Decor.roofHidden).
function Decor.roofs(layout: HubBuilder.Layout, roofs: { Roof }): { Spec }
	local out: { Spec } = {}
	local function box(
		r: Roof,
		name: string,
		x0: number,
		x1: number,
		y0: number,
		y1: number,
		z0: number,
		z1: number,
		c
	)
		table.insert(out, {
			name = name,
			kind = "decor",
			zone = r.over,
			pos = { (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2 },
			size = { x1 - x0, y1 - y0, z1 - z0 },
			color = c,
			material = "Concrete",
			collide = false,
		})
	end
	local areas = {}
	for _, r in roofs do
		local zone = assert(HubBuilder.findZone(layout, r.over), "Unknown zone " .. r.over)
		areas[r.over] = zone.area
	end
	for _, r in roofs do
		local zone = assert(HubBuilder.findZone(layout, r.over))
		local a = zone.area
		local top = zone.floorY + (if zone.stairs then zone.stairs.rise else 0) + zone.wallHeight
		local t, w = Decor.ROOF_THICKNESS, Decor.RIM
		box(r, "Roof", a.minX, a.maxX, top, top + t, a.minZ, a.maxZ, r.color)
		-- Where another roof shares an edge, leave the rim open along the shared part.
		local shared: { [string]: { { number } } } = { north = {}, south = {}, west = {}, east = {} }
		for id, b in areas do
			if id ~= r.over then
				if math.abs(b.maxZ - a.minZ) < 1e-6 then
					table.insert(shared.north, { b.minX, b.maxX })
				elseif math.abs(b.minZ - a.maxZ) < 1e-6 then
					table.insert(shared.south, { b.minX, b.maxX })
				end
				if math.abs(b.maxX - a.minX) < 1e-6 then
					table.insert(shared.west, { b.minZ, b.maxZ })
				elseif math.abs(b.minX - a.maxX) < 1e-6 then
					table.insert(shared.east, { b.minZ, b.maxZ })
				end
			end
		end
		local y0, y1 = top + t, top + t + w
		for _, s in HubBuilder.cutSegment(a.minX, a.maxX, shared.north) do
			box(r, "Rim", s[1], s[2], y0, y1, a.minZ, a.minZ + w, r.rim)
		end
		for _, s in HubBuilder.cutSegment(a.minX, a.maxX, shared.south) do
			box(r, "Rim", s[1], s[2], y0, y1, a.maxZ - w, a.maxZ, r.rim)
		end
		for _, s in HubBuilder.cutSegment(a.minZ + w, a.maxZ - w, shared.west) do
			box(r, "Rim", a.minX, a.minX + w, y0, y1, s[1], s[2], r.rim)
		end
		for _, s in HubBuilder.cutSegment(a.minZ + w, a.maxZ - w, shared.east) do
			box(r, "Rim", a.maxX - w, a.maxX, y0, y1, s[1], s[2], r.rim)
		end
	end
	return out
end

Decor.CLAD = 0.15 -- how thick the outer wall facing is
Decor.DOOR_HEAD = 8.5 -- doorways stay open this high above their floor

-- The outside face of a building: a thin facing (brick, say) on every outer side of these zones' walls,
-- from the ground to the top of the wall. Where a zone meets a lower zone (the hallway above the street's
-- fence), only the part above the lower one is faced, and doorways stay open up to DOOR_HEAD.
function Decor.cladding(
	layout: HubBuilder.Layout,
	zoneIds: { string },
	color: { number },
	material: string
): { Spec }
	local out: { Spec } = {}
	local th = Decor.CLAD
	local function topOf(zone: HubBuilder.Zone): number
		return zone.floorY + (if zone.stairs then zone.stairs.rise else 0) + zone.wallHeight
	end
	for _, id in zoneIds do
		local zone = assert(HubBuilder.findZone(layout, id), "Unknown zone " .. id)
		local a = zone.area
		local top = topOf(zone)
		for _, side in { "north", "south", "west", "east" } do
			local alongX = side == "north" or side == "south"
			local line = if side == "north"
				then a.minZ
				elseif side == "south" then a.maxZ
				elseif side == "west" then a.minX
				else a.maxX
			local outward = if side == "north" or side == "west" then -1 else 1
			local s0, s1 = if alongX then a.minX else a.minZ, if alongX then a.maxX else a.maxZ
			local function face(r0: number, r1: number, y0: number, y1: number)
				if r1 - r0 < 1e-6 or y1 - y0 < 1e-6 then
					return
				end
				local f0, f1 = line, line + outward * th
				local lo, hi = math.min(f0, f1), math.max(f0, f1)
				table.insert(out, {
					name = "Facing",
					kind = "decor",
					zone = id,
					pos = if alongX
						then { (r0 + r1) / 2, (y0 + y1) / 2, (lo + hi) / 2 }
						else { (lo + hi) / 2, (y0 + y1) / 2, (r0 + r1) / 2 },
					size = if alongX then { r1 - r0, y1 - y0, th } else { th, y1 - y0, r1 - r0 },
					color = color,
					material = material,
					collide = false,
				})
			end
			local touching: { { number } } = {}
			for _, other in layout.zones do
				local b = other.area
				if other.id ~= id then
					local meets = if side == "north"
						then math.abs(b.maxZ - line) < 1e-6
						elseif side == "south" then math.abs(b.minZ - line) < 1e-6
						elseif side == "west" then math.abs(b.maxX - line) < 1e-6
						else math.abs(b.minX - line) < 1e-6
					local o0 = math.max(s0, if alongX then b.minX else b.minZ)
					local o1 = math.min(s1, if alongX then b.maxX else b.maxZ)
					if meets and o1 > o0 then
						table.insert(touching, { o0, o1 })
						local otherTop = topOf(other)
						if otherTop < top then
							-- Faced above the lower neighbor, and above its doorways' heads.
							local doors: { { number } } = {}
							for _, door in layout.doors do
								local pair = door.between
								if
									(pair[1] == id and pair[2] == other.id)
									or (pair[2] == id and pair[1] == other.id)
								then
									local c = if alongX then door.x else door.z
									local d0, d1 =
										math.max(o0, c - door.width / 2), math.min(o1, c + door.width / 2)
									table.insert(doors, { d0, d1 })
									local head = HubBuilder.heightAt(zone, door.x, door.z) + Decor.DOOR_HEAD
									face(d0, d1, math.max(otherTop, head), top)
								end
							end
							for _, seg in HubBuilder.cutSegment(o0, o1, doors) do
								face(seg[1], seg[2], otherTop, top)
							end
						end
					end
				end
			end
			for _, seg in HubBuilder.cutSegment(s0, s1, touching) do
				face(seg[1], seg[2], 0, top)
			end
		end
	end
	return out
end

-- Should the roofs be hidden for someone standing in this zone? Yes inside any roofed zone.
function Decor.roofHidden(roofs: { Roof }, zoneId: string?): boolean
	for _, r in roofs do
		if r.over == zoneId then
			return true
		end
	end
	return false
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
		elseif p.zone == Decor.OUTSIDE then
			local inside = HubBuilder.zoneAt(layout, p.x, p.z)
			if inside then
				bad(what, "is outside but sits in " .. inside.id)
			end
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
