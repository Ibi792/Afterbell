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
local BattleStage = require("../../src/shared/Logic/BattleStage")
local BattleStages = require("../../src/shared/Data/BattleStages")
local EnemyLooks = require("../../src/shared/Data/EnemyLooks")
local BattleFrame = require("../../src/shared/Logic/BattleFrame")
local ElementFx = require("../../src/shared/Logic/ElementFx")
local Elements = require("../../src/shared/Logic/Elements")
local Story = require("../../src/shared/Logic/Story")
local Hangouts = require("../../src/shared/Logic/Hangouts")
local SideBonds = require("../../src/shared/Logic/SideBonds")
local SideBondDefs = require("../../src/shared/Data/SideBonds")
local Classmates = require("../../src/shared/Data/Classmates")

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

-- `seen` (story beats that happened) applies Story.hubLook like StoryHubController: parts waiting for a
-- beat are left out, dark parts are dimmed. Default: a new save.
local function hub(seen: { [string]: boolean }?, cleared: { [number]: boolean }?): any
	local story = seen or {}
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
		local look = Story.hubLook(spec, story, cleared)
		if look.dark then
			spec = table.clone(spec)
			spec.color = Story.dim(spec.color)
			spec.light = nil
			if spec.material == "Neon" or spec.material == "Glass" then
				spec.material = "SmoothPlastic"
			end
			if spec.text then
				spec.text = table.clone(spec.text)
				spec.text.color = Story.dim(spec.text.color or { 30, 30, 40 })
			end
		end
		if look.visible then
			add(spec)
		end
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
	for _, spec in UndersideDecor.centers(run.floor, origin, dressing, Kits) do
		table.insert(parts, part(spec))
	end
	-- The Silent City's lit windows, as if every side Bond friend said yes.
	if world.windows then
		local colors = {}
		for _, def in SideBondDefs do
			table.insert(colors, def.color)
		end
		for _, spec in UndersideDecor.windows(run.floor, origin, colors, Kits) do
			table.insert(parts, part(spec))
		end
	end
	local rooms = {}
	for _, room in run.floor.rooms do
		local c = UndersideBuilder.roomCenter(room, origin)
		table.insert(rooms, { id = room.id, kind = room.kind, piece = room.piece, center = c })
	end
	return {
		parts = parts,
		rooms = rooms,
		name = world.name,
		room = UndersideBuilder.ROOM,
		mood = Mood.underside[world.id],
	}
end

-- A crew stand-in for previews (the game uses each player's own character).
local function standIn(pos: any, color: any): { any }
	return {
		part({
			name = "Legs",
			pos = { pos[1], pos[2] + 1, pos[3] },
			size = { 2, 2, 1 },
			color = { 40, 40, 60 },
		}),
		part({ name = "Body", pos = { pos[1], pos[2] + 3, pos[3] }, size = { 2, 2, 1 }, color = color }),
		part({
			name = "Head",
			pos = { pos[1], pos[2] + 4.6, pos[3] },
			size = { 1.2, 1.2, 1.2 },
			color = { 200, 150, 110 },
		}),
	}
end

-- One fight per world as the game camera sees it (three normal enemies, a crew of three), and a lineup of
-- every enemy in that world for checking the designs.
local function battle(world: any): any
	local parts = {}
	for _, spec in BattleStage.place(BattleStages[world.id], BattleStage.ORIGIN, 0) do
		table.insert(parts, part(spec))
	end
	local regular, special = {}, {}
	for id, e in Enemies do
		if e.world == world.id then
			table.insert(if e.boss or e.rare then special else regular, id)
		end
	end
	table.sort(regular)
	table.sort(special)
	local who = {
		{ id = "p1", side = "party" },
		{ id = "p2", side = "party" },
		{ id = "p3", side = "party" },
	}
	for i = 1, 3 do
		table.insert(who, { id = regular[i], side = "enemy" })
	end
	local spots = BattleStage.layout(who)
	local colors = { { 255, 79, 154 }, { 18, 181, 176 }, { 255, 225, 77 } }
	for i = 1, 3 do
		for _, p in standIn(spots["p" .. i].pos, colors[i]) do
			table.insert(parts, p)
		end
		local id = regular[i]
		for _, spec in BattleStage.place(EnemyLooks[id], spots[id].pos, 0, BattleStage.scaleOf(Enemies[id])) do
			table.insert(parts, part(spec))
		end
	end
	-- The lineup: everyone in the world, side by side, a little further back.
	local lineup = {}
	local all = table.clone(regular)
	for _, id in special do
		table.insert(all, id)
	end
	local widths = {}
	for _, id in all do
		table.insert(widths, if Enemies[id].boss then 26 else 14)
	end
	local xs = BattleStage.row(widths)
	local o = BattleStage.ORIGIN
	for i, id in all do
		for _, spec in
			BattleStage.place(
				EnemyLooks[id],
				{ o[1] + xs[i], o[2], o[3] - 60 },
				0,
				BattleStage.scaleOf(Enemies[id])
			)
		do
			table.insert(lineup, part(spec))
		end
	end
	local wide = BattleStage.wide()
	-- Phone-sized shots with the HUD's boxes (BattleFrame), so the picture shows what the HUD covers.
	local phones = {}
	for _, screen in BattleFrame.SCREENS do
		table.insert(phones, {
			name = screen.name,
			w = screen.w,
			h = screen.h,
			shot = BattleStage.wide(screen.h),
			boxes = BattleFrame.hud(screen.w, screen.h, 3, 3, true),
		})
	end
	return {
		parts = parts,
		lineup = lineup,
		wide = wide,
		phones = phones,
		origin = o,
		names = all,
		xs = xs,
		mood = Mood.underside[world.id],
	}
end

-- Every room kind's centerpiece for one world, as a row of six linked rooms (render.js centers).
local CENTER_KINDS = { "start", "battle", "treasure", "safe", "stairs", "boss" }
local function centers(world: any): any
	local floor = { rooms = {} }
	for i, kind in CENTER_KINDS do
		local doors = {}
		if i > 1 then
			table.insert(doors, i - 1)
		end
		if i < #CENTER_KINDS then
			table.insert(doors, i + 1)
		end
		table.insert(floor.rooms, { id = i, x = i, y = 1, kind = kind, piece = kind, doors = doors })
	end
	local origin = { 0, 0, 0 }
	local parts = {}
	local dressing = UndersideDressing[world.id] or UndersideDressing[1]
	for _, spec in UndersideBuilder.build(floor, origin, world.id) do
		table.insert(parts, part(spec))
	end
	for _, spec in UndersideDecor.build(floor, origin, dressing, Kits) do
		table.insert(parts, part(spec))
	end
	for _, spec in UndersideDecor.centers(floor, origin, dressing, Kits) do
		table.insert(parts, part(spec))
	end
	local rooms = {}
	for _, room in floor.rooms do
		table.insert(
			rooms,
			{ id = room.id, kind = room.kind, center = UndersideBuilder.roomCenter(room, origin) }
		)
	end
	return { parts = parts, rooms = rooms, room = UndersideBuilder.ROOM, mood = Mood.underside[world.id] }
end

-- Every element's hit effect frozen halfway through, side by side, each on a grey stand-in, and an Echo
-- rising behind a crew stand-in (render.js fx).
local ELEMENT_COLORS = {
	Blaze = { 255, 110, 50 },
	Frost = { 120, 210, 255 },
	Volt = { 255, 230, 70 },
	Gale = { 110, 240, 160 },
	Radiant = { 255, 245, 190 },
	Void = { 170, 90, 255 },
	Physical = { 230, 230, 230 },
}
local function fx(): any
	local parts = {
		part({ name = "Floor", pos = { 0, -0.5, 0 }, size = { 160, 1, 60 }, color = { 40, 30, 60 } }),
	}
	local all = table.clone(Elements.List)
	table.insert(all, "Physical")
	local xs = BattleStage.row(table.create(#all, 14))
	for i, element in all do
		local center = { xs[i], 5, 0 }
		table.insert(
			parts,
			part({ name = "Target", pos = { xs[i], 2.5, -2 }, size = { 3, 5, 2 }, color = { 90, 90, 100 } })
		)
		local main = ELEMENT_COLORS[element]
		local tones = {
			main = main,
			light = { (main[1] + 255) / 2, (main[2] + 255) / 2, (main[3] + 255) / 2 },
			dark = { 14, 8, 24 },
		}
		for _, b in ElementFx.bits(element, true) do
			local k = math.max(1, math.floor(#b.path / 2))
			local o = b.path[k + 1] or b.path[k]
			local grow = 1 + (b.grow - 1) * 0.5
			table.insert(
				parts,
				part({
					name = element,
					pos = { center[1] + o[1], center[2] + o[2], center[3] + o[3] },
					size = { b.size[1] * grow, b.size[2] * grow, b.size[3] * grow },
					color = tones[b.tone],
					material = "Neon",
					shape = b.shape,
					rot = {
						b.rot[1] + b.turn[1] * 0.5,
						b.rot[2] + b.turn[2] * 0.5,
						b.rot[3] + b.turn[3] * 0.5,
					},
					transparency = 0.2,
				})
			)
		end
	end
	-- The Echo, behind a stand-in at the front, both facing away from the camera.
	local feet = { 0, 0, 18 }
	table.insert(
		parts,
		part({ name = "You", pos = { 0, 2.5, 18 }, size = { 2, 5, 1 }, color = { 255, 79, 154 } })
	)
	for _, piece in ElementFx.echoFigure() do
		table.insert(
			parts,
			part({
				name = "Echo",
				pos = { feet[1] + piece.pos[1], feet[2] + piece.pos[2], feet[3] + piece.pos[3] },
				size = piece.size,
				color = if piece.name == "Eye" then { 255, 255, 255 } else ELEMENT_COLORS.Gale,
				material = "Neon",
				shape = piece.shape,
				rot = piece.rot,
				transparency = 0.5,
			})
		)
	end
	return { parts = parts, xs = xs, mood = Mood.underside[1] }
end

-- The crew and side Bond people on day 1, as NpcController draws them, tinted for a save that just saw
-- the scene after the Lonely Jukebox (world 1 cleared, no side Bonds yet): Juno has her color back,
-- Priya and Theo are still grey, and so are Grandpa Joe and Pip. Matches src/client/Theme.luau colors.
local CREW_COLORS = { Juno = { 255, 200, 90 }, Theo = { 110, 200, 160 }, Priya = { 120, 150, 255 } }
local function town(): any
	local seen = { storyHeardIt = true, storyJukebox = true }
	local cleared = { [1] = true }
	local people = {}
	local parts = {}
	local function figure(id: string, label: string?, color: { number }, grey: boolean)
		local spot = nil
		for _, s in HubLayout.spots do
			if label and (s.label == label or s.id == label) then
				spot = s
			end
		end
		if spot == nil then
			return
		end
		local zone = HubBuilder.findZone(HubLayout, spot.zone)
		local y = if zone then HubBuilder.heightAt(zone, spot.x, spot.z) else 0
		local x, z = spot.x, spot.z - 3
		local function tone(c: { number }): { number }
			return if grey then Story.drain(c) else c
		end
		table.insert(
			parts,
			part({ name = id, pos = { x, y + 2.5, z }, size = { 2, 3, 1 }, color = tone(color) })
		)
		table.insert(
			parts,
			part({ name = id, pos = { x, y + 0.8, z }, size = { 2, 1.6, 1 }, color = tone({ 60, 60, 80 }) })
		)
		table.insert(
			parts,
			part({
				name = id,
				pos = { x, y + 4.8, z },
				size = { 1.6, 1.6, 1.6 },
				color = tone({ 240, 220, 200 }),
				shape = "Ball",
			})
		)
		table.insert(people, { id = id, pos = { x, y, z }, grey = grey })
	end
	for id, c in CREW_COLORS do
		figure(id, Hangouts.spotFor(Classmates[id].hangouts, 1), c, Story.greyedOut(Worlds, id, cleared))
	end
	for id, def in SideBondDefs do
		figure(id, SideBonds.spotFor(def, 1), def.color, Story.townGreyedOut(id, seen, {}))
	end
	return { parts = parts, people = people }
end

-- The arcade's front before and after the Act 2 opener (Logic/Story "storyArcade"), and lit again after
-- world 4 ("storyArcadeBack"), then the library's closing sign ("storyLibrary"), then the Lakeday sign by
-- the lunch counter ("storyLake", with Mrs. Lim grey).
local function act2(): any
	local at = nil
	local libraryAt = nil
	local lakeAt = nil
	local paleAt = nil
	for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
		if spec.darkAfter == "storyArcade" and spec.name == "Sign" then
			at = spec.pos
		end
		if spec.showAfter == "storyLibrary" and spec.name == "Board" then
			libraryAt = spec.pos
		end
		if spec.showAfter == "storyLake" and spec.name == "Board" then
			lakeAt = spec.pos
		end
		if spec.showAfter == "storyPale" and spec.name == "Banner" then
			paleAt = spec.pos
		end
	end
	return {
		after = hub({ storyHeardIt = true, storyBadge = true, storyArcade = true }),
		-- After Closing Time (world 4): lights back on, SOLD banner down.
		back = hub(
			{ storyHeardIt = true, storyBadge = true, storyArcade = true, storyArcadeBack = true },
			{ [1] = true, [2] = true, [3] = true, [4] = true }
		),
		at = at,
		-- The day after: Ms. Hale's closing sign by Ms. Okafor's book cart ("storyLibrary").
		library = hub({
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
		}, { [1] = true, [2] = true, [3] = true, [4] = true }),
		libraryAt = libraryAt,
		-- The day after the library reopens: Stillwater's Lakeday sign by Mrs. Lim's counter ("storyLake").
		lake = hub({
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
		}, { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }),
		lakeAt = lakeAt,
		-- Act 3's opener: the One Quiet Night banner under the billboard ("storyPale").
		pale = hub({
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
			storyLakeBack = true,
			storyHale = true,
			storyHaleBack = true,
			storyPale = true,
		}, { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true }),
		paleAt = paleAt,
	}
end

local scenes = {
	hub = hub(),
	act2 = act2(),
	underside = {},
	battle = {},
	centers = {},
	intro = require("../../src/shared/Data/Intro"),
	fx = fx(),
	town = town(),
}
for _, world in Worlds do
	table.insert(scenes.underside, underside(world))
	table.insert(scenes.battle, battle(world))
	table.insert(scenes.centers, centers(world))
end

fs.writeDir("tools/preview/out")
fs.writeFile("tools/preview/out/scenes.json", serde.encode("json", scenes))
print(string.format("hub: %d parts", #scenes.hub.parts))
for _, u in scenes.underside do
	print(string.format("%s: %d parts, %d rooms", u.name, #u.parts, #u.rooms))
end
