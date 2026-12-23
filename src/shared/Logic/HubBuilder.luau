--!strict
-- Turns the hub layout (Data/HubLayout) into a flat list of part specs: floors, walls with door gaps,
-- stairs, and props. Also answers "which zone is this spot in?" and "how do zones connect?".
-- Pure logic, no Roblox APIs. The server's WorldBuilder turns the specs into real Parts.

local HubBuilder = {}

export type RGB = { number } -- { r, g, b } in 0 to 255

-- Rectangle on the ground (X and Z), in studs.
export type Area = { minX: number, minZ: number, maxX: number, maxZ: number }

export type Stairs = {
	rise: number, -- how many studs the stairs climb, 1 stud per step
	upToward: "+x" | "-x" | "+z" | "-z", -- which way is up
}

export type Zone = {
	id: string,
	label: string,
	area: Area,
	floorY: number, -- height of the walkable floor (stairs: height of the low end)
	wallHeight: number,
	floorColor: RGB,
	wallColor: RGB,
	floorMaterial: string,
	connector: boolean?, -- true for in-between bits like stairs (no big sign)
	stairs: Stairs?,
}

-- A gap in the walls between two zones. Sits on the edge both zones share.
export type Door = { between: { string }, x: number, z: number, width: number }

HubBuilder.OUTSIDE = "Outside" -- the open town around the zones (not a zone)

-- A box sitting on a zone's floor (desks, shops, benches). x/z is the center.
export type Prop = {
	name: string,
	zone: string,
	x: number,
	z: number,
	w: number, -- size along X
	d: number, -- size along Z
	h: number,
	lift: number?, -- gap under it (chalkboards on a wall)
	color: RGB,
	material: string?,
	label: string?,
}

-- Named point inside a zone. Hangout spots and similar markers.
export type Spot = { id: string, label: string, zone: string, x: number, z: number }

export type Layout = {
	zones: { Zone },
	doors: { Door },
	-- Gaps in one zone's wall that lead out to the town: between = { zoneId, "Outside" }.
	exits: { Door }?,
	props: { Prop },
	spots: { Spot },
	spawnZone: string,
}

export type PartSpec = {
	name: string,
	kind: "floor" | "wall" | "step" | "prop",
	zone: string,
	pos: { number }, -- center { x, y, z }
	size: { number }, -- { x, y, z }
	color: RGB,
	material: string,
}

HubBuilder.WALL_THICKNESS = 1
HubBuilder.FLOOR_LIP = 0.1 -- ground floors poke this far above the baseplate so they show
HubBuilder.EPS = 0.01

-- Materials the builder may use. WorldBuilder maps these straight to Enum.Material.
HubBuilder.Materials = {
	SmoothPlastic = true,
	Plastic = true,
	Concrete = true,
	WoodPlanks = true,
	Wood = true,
	Brick = true,
	Slate = true,
	Asphalt = true,
	Metal = true,
	Fabric = true,
	Grass = true,
	Glass = true,
	Neon = true,
}

local function near(a: number, b: number): boolean
	return math.abs(a - b) < HubBuilder.EPS
end

function HubBuilder.findZone(layout: Layout, id: string): Zone?
	for _, zone in layout.zones do
		if zone.id == id then
			return zone
		end
	end
	return nil
end

-- Which zone contains this ground point? Edges count. Zones never overlap, so the first hit wins.
function HubBuilder.zoneAt(layout: Layout, x: number, z: number): Zone?
	for _, zone in layout.zones do
		local a = zone.area
		if x >= a.minX and x <= a.maxX and z >= a.minZ and z <= a.maxZ then
			return zone
		end
	end
	return nil
end

-- Which side of the zone a door sits on, or nil if it isn't on this zone's edge.
function HubBuilder.doorSide(zone: Zone, door: Door): ("north" | "south" | "west" | "east")?
	local a = zone.area
	local half = door.width / 2
	local alongX = door.x - half >= a.minX - HubBuilder.EPS and door.x + half <= a.maxX + HubBuilder.EPS
	local alongZ = door.z - half >= a.minZ - HubBuilder.EPS and door.z + half <= a.maxZ + HubBuilder.EPS
	if near(door.z, a.minZ) and alongX then
		return "north"
	elseif near(door.z, a.maxZ) and alongX then
		return "south"
	elseif near(door.x, a.minX) and alongZ then
		return "west"
	elseif near(door.x, a.maxX) and alongZ then
		return "east"
	end
	return nil
end

-- Floor height of a zone at a ground point. Stairs slope from floorY up to floorY + rise.
function HubBuilder.heightAt(zone: Zone, x: number, z: number): number
	local stairs = zone.stairs
	if stairs == nil then
		return zone.floorY
	end
	local a = zone.area
	local t: number
	if stairs.upToward == "+x" then
		t = (x - a.minX) / (a.maxX - a.minX)
	elseif stairs.upToward == "-x" then
		t = (a.maxX - x) / (a.maxX - a.minX)
	elseif stairs.upToward == "+z" then
		t = (z - a.minZ) / (a.maxZ - a.minZ)
	else
		t = (a.maxZ - z) / (a.maxZ - a.minZ)
	end
	return zone.floorY + math.clamp(t, 0, 1) * stairs.rise
end

-- Zone id -> list of zone ids you can walk to through a door.
function HubBuilder.links(layout: Layout): { [string]: { string } }
	local links: { [string]: { string } } = {}
	for _, zone in layout.zones do
		links[zone.id] = {}
	end
	for _, door in layout.doors do
		local a, b = door.between[1], door.between[2]
		if links[a] and links[b] then
			table.insert(links[a], b)
			table.insert(links[b], a)
		end
	end
	return links
end

-- Every zone id reachable from a starting zone by walking through doors.
function HubBuilder.reachable(layout: Layout, from: string): { [string]: boolean }
	local links = HubBuilder.links(layout)
	local seen: { [string]: boolean } = { [from] = true }
	local queue = { from }
	while #queue > 0 do
		local id = table.remove(queue, 1) :: string
		for _, other in links[id] or {} do
			if not seen[other] then
				seen[other] = true
				table.insert(queue, other)
			end
		end
	end
	return seen
end

-- Splits [s0, s1] into the pieces left after cutting out each opening.
function HubBuilder.cutSegment(s0: number, s1: number, openings: { { number } }): { { number } }
	table.sort(openings, function(p, q)
		return p[1] < q[1]
	end)
	local pieces = {}
	local cursor = s0
	for _, o in openings do
		local o0, o1 = math.max(o[1], s0), math.min(o[2], s1)
		if o0 > cursor + HubBuilder.EPS then
			table.insert(pieces, { cursor, o0 })
		end
		cursor = math.max(cursor, o1)
	end
	if s1 > cursor + HubBuilder.EPS then
		table.insert(pieces, { cursor, s1 })
	end
	return pieces
end

local function box(
	name: string,
	kind: "floor" | "wall" | "step" | "prop",
	zone: string,
	minX: number,
	minY: number,
	minZ: number,
	maxX: number,
	maxY: number,
	maxZ: number,
	color: RGB,
	material: string
): PartSpec
	return {
		name = name,
		kind = kind,
		zone = zone,
		pos = { (minX + maxX) / 2, (minY + maxY) / 2, (minZ + maxZ) / 2 },
		size = { maxX - minX, maxY - minY, maxZ - minZ },
		color = color,
		material = material,
	}
end

local function buildFloor(zone: Zone, out: { PartSpec })
	local a = zone.area
	local stairs = zone.stairs
	if stairs then
		-- One step per stud of rise. Each step is a solid block from the ground up.
		local steps = math.max(1, math.floor(stairs.rise))
		local alongX = stairs.upToward == "+x" or stairs.upToward == "-x"
		local length = if alongX then a.maxX - a.minX else a.maxZ - a.minZ
		local run = length / steps
		for i = 1, steps do
			local top = zone.floorY + i * (stairs.rise / steps)
			local s0, s1
			if stairs.upToward == "+x" or stairs.upToward == "+z" then
				s0 = (if alongX then a.minX else a.minZ) + (i - 1) * run
			else
				s0 = (if alongX then a.maxX else a.maxZ) - i * run
			end
			s1 = s0 + run
			local spec = if alongX
				then box(
					"Step" .. i,
					"step",
					zone.id,
					s0,
					0,
					a.minZ,
					s1,
					top,
					a.maxZ,
					zone.floorColor,
					zone.floorMaterial
				)
				else box(
					"Step" .. i,
					"step",
					zone.id,
					a.minX,
					0,
					s0,
					a.maxX,
					top,
					s1,
					zone.floorColor,
					zone.floorMaterial
				)
			table.insert(out, spec)
		end
		return
	end
	local top = zone.floorY + (if zone.floorY == 0 then HubBuilder.FLOOR_LIP else 0)
	local bottom = if zone.floorY == 0 then -1 else 0
	table.insert(
		out,
		box(
			"Floor",
			"floor",
			zone.id,
			a.minX,
			bottom,
			a.minZ,
			a.maxX,
			top,
			a.maxZ,
			zone.floorColor,
			zone.floorMaterial
		)
	)
end

local function buildWalls(layout: Layout, zone: Zone, out: { PartSpec })
	if zone.wallHeight <= 0 then
		return
	end
	local a = zone.area
	local t = HubBuilder.WALL_THICKNESS
	local bottom = zone.floorY
	local top = zone.floorY + (if zone.stairs then zone.stairs.rise else 0) + zone.wallHeight

	local openings: { [string]: { { number } } } = { north = {}, south = {}, west = {}, east = {} }
	local gaps = table.clone(layout.doors)
	for _, exit in layout.exits or {} do
		table.insert(gaps, exit)
	end
	for _, door in gaps do
		if door.between[1] == zone.id or door.between[2] == zone.id then
			local side = HubBuilder.doorSide(zone, door)
			if side then
				local center = if side == "north" or side == "south" then door.x else door.z
				table.insert(openings[side], { center - door.width / 2, center + door.width / 2 })
			end
		end
	end

	-- North and south walls run the full width. West and east fit between them.
	for _, piece in HubBuilder.cutSegment(a.minX, a.maxX, openings.north) do
		table.insert(
			out,
			box(
				"WallN",
				"wall",
				zone.id,
				piece[1],
				bottom,
				a.minZ,
				piece[2],
				top,
				a.minZ + t,
				zone.wallColor,
				"Concrete"
			)
		)
	end
	for _, piece in HubBuilder.cutSegment(a.minX, a.maxX, openings.south) do
		table.insert(
			out,
			box(
				"WallS",
				"wall",
				zone.id,
				piece[1],
				bottom,
				a.maxZ - t,
				piece[2],
				top,
				a.maxZ,
				zone.wallColor,
				"Concrete"
			)
		)
	end
	for _, piece in HubBuilder.cutSegment(a.minZ + t, a.maxZ - t, openings.west) do
		table.insert(
			out,
			box(
				"WallW",
				"wall",
				zone.id,
				a.minX,
				bottom,
				piece[1],
				a.minX + t,
				top,
				piece[2],
				zone.wallColor,
				"Concrete"
			)
		)
	end
	for _, piece in HubBuilder.cutSegment(a.minZ + t, a.maxZ - t, openings.east) do
		table.insert(
			out,
			box(
				"WallE",
				"wall",
				zone.id,
				a.maxX - t,
				bottom,
				piece[1],
				a.maxX,
				top,
				piece[2],
				zone.wallColor,
				"Concrete"
			)
		)
	end
end

function HubBuilder.propSpec(layout: Layout, prop: Prop): PartSpec
	local zone = HubBuilder.findZone(layout, prop.zone)
	local floor = if zone then HubBuilder.heightAt(zone, prop.x, prop.z) else 0
	local bottom = floor + (prop.lift or 0)
	return box(
		prop.name,
		"prop",
		prop.zone,
		prop.x - prop.w / 2,
		bottom,
		prop.z - prop.d / 2,
		prop.x + prop.w / 2,
		bottom + prop.h,
		prop.z + prop.d / 2,
		prop.color,
		prop.material or "SmoothPlastic"
	)
end

-- Every part the hub needs, in build order.
function HubBuilder.build(layout: Layout): { PartSpec }
	local out: { PartSpec } = {}
	for _, zone in layout.zones do
		buildFloor(zone, out)
		buildWalls(layout, zone, out)
	end
	for _, prop in layout.props do
		table.insert(out, HubBuilder.propSpec(layout, prop))
	end
	return out
end

-- Do two part specs (or boxes) overlap with real volume? Touching faces don't count.
function HubBuilder.overlaps(p: PartSpec, q: PartSpec): boolean
	for i = 1, 3 do
		local gap = math.abs(p.pos[i] - q.pos[i]) - (p.size[i] + q.size[i]) / 2
		if gap > -HubBuilder.EPS then
			return false
		end
	end
	return true
end

-- The walk-through space of a door: the opening plus `depth` studs into each side, from floor to head height.
function HubBuilder.doorPassage(layout: Layout, door: Door, depth: number): PartSpec
	local zone = HubBuilder.findZone(layout, door.between[1])
	local floor = if zone then HubBuilder.heightAt(zone, door.x, door.z) else 0
	local side = if zone then HubBuilder.doorSide(zone, door) else nil
	local acrossX = side == "north" or side == "south"
	local w = door.width - 2 * HubBuilder.EPS
	return {
		name = "DoorPassage",
		kind = "prop",
		zone = door.between[1],
		pos = { door.x, floor + 3.5, door.z },
		size = if acrossX then { w, 5, depth * 2 } else { depth * 2, 5, w },
		color = { 0, 0, 0 },
		material = "SmoothPlastic",
	}
end

return HubBuilder
