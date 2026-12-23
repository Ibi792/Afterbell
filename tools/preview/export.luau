-- Exports what the game builds (hub, and one floor of each Underside world) as JSON part lists,
-- so tools/preview can render screenshots without Roblox. Uses the same Logic and Data as WorldBuilder
-- and UndersideService. Run from the repo root: lune run tools/preview/export
-- Writes tools/preview/out/scenes.json.

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local HubBuilder = require("../../src/shared/Logic/HubBuilder")
local Decor = require("../../src/shared/Logic/Decor")
local Underside = require("../../src/shared/Logic/Underside")
local UndersideBuilder = require("../../src/shared/Logic/UndersideBuilder")
local UndersideDecor = require("../../src/shared/Logic/UndersideDecor")
local HubLayout = require("../../src/shared/Data/HubLayout")
local DecorData = require("../../src/shared/Data/Decor")
local Kits = require("../../src/shared/Data/Kits")
local Mood = require("../../src/shared/Data/Mood")
local Worlds = require("../../src/shared/Data/Worlds")
local Enemies = require("../../src/shared/Data/Enemies")
local FloorPieces = require("../../src/shared/Data/FloorPieces")
local UndersideDressing = require("../../src/shared/Data/UndersideDecor")

local function part(spec: any): any
	return {
		name = spec.name,
		pos = spec.pos,
		size = spec.size,
		color = spec.color,
		material = spec.material or "SmoothPlastic",
		shape = spec.shape or "Block",
		rot = spec.rot,
		transparency = spec.transparency or 0,
		light = spec.light,
		text = if spec.text then spec.text.text else nil,
	}
end

-- The baseplate from default.project.json (Rojo builds it, not WorldBuilder).
local function baseplate(): any
	local project = serde.decode("json", fs.readFile("default.project.json"))
	local props = project.tree.Workspace.Baseplate["$properties"]
	local c = props.Color
	return part({
		name = "Baseplate",
		pos = props.Position,
		size = props.Size,
		color = { math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255) },
		material = props.Material,
	})
end

local function hub(): any
	local parts = { baseplate() }
	local function add(spec: any)
		table.insert(parts, part(spec))
	end
	for _, spec in HubBuilder.build(HubLayout) do
		add(spec)
	end
	for zoneId, w in DecorData.wainscot do
		for _, spec in Decor.wainscot(HubLayout, zoneId, w.height, w.panel, w.rail) do
			add(spec)
		end
	end
	for zoneId, tile in DecorData.tiles do
		for _, spec in Decor.tiles(HubLayout, zoneId, tile.size, tile.color, tile.border) do
			add(spec)
		end
	end
	for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
		add(spec)
	end
	local c = DecorData.cladding
	for _, spec in Decor.cladding(HubLayout, c.zones, c.color, c.material) do
		add(spec)
	end
	local roofs = {}
	for _, spec in Decor.roofs(HubLayout, DecorData.roofs) do
		table.insert(roofs, part(spec))
	end
	local zones = {}
	for _, zone in HubLayout.zones do
		table.insert(zones, {
			id = zone.id,
			label = zone.label,
			area = zone.area,
			floorY = zone.floorY,
			wallHeight = zone.wallHeight,
			connector = zone.connector == true,
		})
	end
	return { parts = parts, roofs = roofs, zones = zones, spots = HubLayout.spots, mood = Mood }
end

local function underside(world: any): any
	local run = Underside.new(12345 + world.id, world.id, Enemies, FloorPieces[world.pieces], 1)
	local origin = { 0, 0, 0 }
	local parts = {}
	for _, spec in UndersideBuilder.build(run.floor, origin, world.id) do
		table.insert(parts, part(spec))
	end
	local dressing = UndersideDressing[world.id] or UndersideDressing[1]
	for _, spec in UndersideDecor.build(run.floor, origin, dressing, Kits) do
		table.insert(parts, part(spec))
	end
	local rooms = {}
	for _, room in run.floor.rooms do
		local c = UndersideBuilder.roomCenter(room, origin)
		table.insert(rooms, { id = room.id, kind = room.kind, piece = room.piece, center = c })
	end
	return { parts = parts, rooms = rooms, name = world.name, room = UndersideBuilder.ROOM, mood = Mood.underside[world.id] }
end

local scenes = { hub = hub(), underside = {}, intro = require("../../src/shared/Data/Intro") }
for _, world in Worlds do
	table.insert(scenes.underside, underside(world))
end

fs.writeDir("tools/preview/out")
fs.writeFile("tools/preview/out/scenes.json", serde.encode("json", scenes))
print(string.format("hub: %d parts", #scenes.hub.parts))
for _, u in scenes.underside do
	print(string.format("%s: %d parts, %d rooms", u.name, #u.parts, #u.rooms))
end
