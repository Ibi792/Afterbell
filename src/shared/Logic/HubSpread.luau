--!strict
-- Spreads the hub out (Isaac: "everything is clumped too close together") without hand-moving every
-- coordinate. Rooms, doors, spots and decor are scaled around the world origin on X and Z, so rooms get
-- bigger and everything gets more room. Furniture keeps its real size, heights don't change, and
-- anything within EDGE studs of a wall keeps its distance to that wall, so wall kits stay on the wall
-- and door frames stay in the door. Zones that share an edge still share it after scaling.
-- Pure logic: Data/HubLayout and Data/Decor run their raw numbers (Data/HubBase) through this.

-- selene: allow(incorrect_standard_library_use)
local HubBuilder = if script then require(script.Parent.HubBuilder) else require("./HubBuilder")

local HubSpread = {}

HubSpread.SCALE = 1.4
HubSpread.EDGE = 4 -- points this close to a zone edge keep their distance to it
HubSpread.OUTSIDE_REACH = 6 -- outside placements this close to a zone follow that zone's walls

type Area = HubBuilder.Area

local function scaleArea(a: Area, s: number): Area
	return { minX = a.minX * s, minZ = a.minZ * s, maxX = a.maxX * s, maxZ = a.maxZ * s }
end

-- One axis: keep the distance to a nearby (or passed) edge, otherwise scale around the origin.
local function axis(v: number, lo: number, hi: number, s: number, edge: number): number
	if v - lo <= edge then
		return lo * s + (v - lo)
	elseif hi - v <= edge then
		return hi * s - (hi - v)
	end
	return v * s
end

local function reachArea(layout: HubBuilder.Layout, x: number, z: number, reach: number): Area?
	local best: Area? = nil
	local bestDist = math.huge
	for _, zone in layout.zones do
		local a = zone.area
		local dx = math.max(a.minX - x, 0, x - a.maxX)
		local dz = math.max(a.minZ - z, 0, z - a.maxZ)
		local d = math.max(dx, dz)
		if d <= reach and d < bestDist then
			best, bestDist = a, d
		end
	end
	return best
end

-- Where a raw point ends up. `zoneId` is the zone it belongs to ("Outside" or unknown: the nearest
-- zone within OUTSIDE_REACH, or plain scaling if none).
function HubSpread.point(
	layout: HubBuilder.Layout,
	zoneId: string?,
	x: number,
	z: number,
	scale: number?
): (number, number)
	local s = scale or HubSpread.SCALE
	local zone = if zoneId then HubBuilder.findZone(layout, zoneId) else nil
	local area = if zone then zone.area else reachArea(layout, x, z, HubSpread.OUTSIDE_REACH)
	if area == nil then
		return x * s, z * s
	end
	return axis(x, area.minX, area.maxX, s, HubSpread.EDGE), axis(z, area.minZ, area.maxZ, s, HubSpread.EDGE)
end

-- A spread copy of a layout. Door and exit widths and prop sizes stay the same.
function HubSpread.layout(raw: HubBuilder.Layout, scale: number?): HubBuilder.Layout
	local s = scale or HubSpread.SCALE
	local zones = {}
	for _, zone in raw.zones do
		local z = table.clone(zone)
		z.area = scaleArea(zone.area, s)
		table.insert(zones, z)
	end
	local doors = {}
	for _, door in raw.doors do
		local d = table.clone(door)
		d.x, d.z = door.x * s, door.z * s
		table.insert(doors, d)
	end
	local exits = {}
	for _, exit in raw.exits or {} do
		local d = table.clone(exit)
		d.x, d.z = exit.x * s, exit.z * s
		table.insert(exits, d)
	end
	local props = {}
	for _, prop in raw.props do
		local p = table.clone(prop)
		p.x, p.z = HubSpread.point(raw, prop.zone, prop.x, prop.z, s)
		table.insert(props, p)
	end
	local spots = {}
	for _, spot in raw.spots do
		local p = table.clone(spot)
		p.x, p.z = HubSpread.point(raw, spot.zone, spot.x, spot.z, s)
		table.insert(spots, p)
	end
	return {
		zones = zones,
		doors = doors,
		exits = exits,
		props = props,
		spots = spots,
		spawnZone = raw.spawnZone,
	}
end

-- Spread copies of decor placements (anything with zone, x and z).
function HubSpread.placements<T>(raw: HubBuilder.Layout, list: { T }, scale: number?): { T }
	local out = {}
	for _, item in list do
		local p = table.clone(item :: any)
		p.x, p.z = HubSpread.point(raw, p.zone, p.x, p.z, scale)
		table.insert(out, p)
	end
	return out :: any
end

return HubSpread
