local Decor = require("../src/shared/Logic/Decor")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")
local HubBase = require("../src/shared/Data/HubBase")
local HubSpread = require("../src/shared/Logic/HubSpread")
local Kits = require("../src/shared/Data/Kits")
local DecorData = require("../src/shared/Data/Decor")
local Mood = require("../src/shared/Data/Mood")

local function near(a, b)
	return math.abs(a - b) < 1e-6
end

local function allDecor()
	local specs = Decor.build(HubLayout, Kits, DecorData.placements)
	for zoneId, w in DecorData.wainscot do
		for _, s in Decor.wainscot(HubLayout, zoneId, w.height, w.panel, w.rail) do
			table.insert(specs, s)
		end
	end
	for zoneId, tile in DecorData.tiles do
		for _, s in Decor.tiles(HubLayout, zoneId, tile.size, tile.color, tile.border) do
			table.insert(specs, s)
		end
	end
	local c = DecorData.cladding
	for _, s in Decor.cladding(HubLayout, c.zones, c.color, c.material) do
		table.insert(specs, s)
	end
	for _, s in Decor.roofs(HubLayout, DecorData.roofs) do
		table.insert(specs, s)
	end
	return specs
end

-- Flat, walk-through floor details (tiles) may go anywhere.
local function flatFloor(spec)
	return not spec.collide and spec.pos[2] + spec.size[2] / 2 <= 0.3
end

return function(t)
	t.test("turning matches Roblox's CFrame.Angles(0, yaw, 0)", function()
		local x, z = Decor.turn(1, 0, 90)
		t.ok(near(x, 0) and near(z, -1), "+X turns to -Z")
		x, z = Decor.turn(0, 1, 90)
		t.ok(near(x, 1) and near(z, 0), "+Z turns to +X")
		x, z = Decor.turn(0, 1, -90)
		t.ok(near(x, -1) and near(z, 0), "+Z turns to -X")
	end)

	t.test("a placement moves, turns and lifts its kit", function()
		local kits =
			{ Box = { { name = "A", pos = { 1, 0.5, 0 }, size = { 1, 1, 1 }, color = { 1, 2, 3 } } } }
		local specs = Decor.expand(
			HubLayout,
			kits,
			{ kit = "Box", zone = "Classroom", x = 10, z = -20, y = 3, yaw = 90 }
		)
		t.eq(#specs, 1)
		-- 3.6: the classroom floor's top is 0.1 above the baseplate (FLOOR_LIP).
		t.ok(near(specs[1].pos[1], 10) and near(specs[1].pos[2], 3.6) and near(specs[1].pos[3], -21))
		t.eq(specs[1].rot[2], 90)
		t.eq(specs[1].collide, true)
	end)

	t.test("flat things like rugs show above the floor", function()
		local rug = Decor.expand(HubLayout, Kits, { kit = "Rug", zone = "Classroom", x = 0, z = -20 })[1]
		t.ok(rug.pos[2] - rug.size[2] / 2 >= HubBuilder.FLOOR_LIP - 1e-6, "rug is under the floor")
	end)

	t.test("accent colors and poster text come from the placement", function()
		local specs = Decor.expand(HubLayout, Kits, {
			kit = "Poster",
			zone = "Classroom",
			x = 0,
			z = -9,
			yaw = 180,
			text = "Hi!",
			accent = { 1, 2, 3 },
		})
		t.eq(specs[1].text.text, "Hi!")
		t.eq(specs[1].color[1], 1)
		t.eq(Kits.Poster[1].text.text, "Be kind!", "the kit itself is unchanged")
	end)

	t.test("bounds of a turned box cover it", function()
		local b = Decor.bounds({
			name = "Bar",
			kind = "decor",
			zone = "Classroom",
			pos = { 0, 0, 0 },
			size = { 4, 1, 1 },
			color = { 0, 0, 0 },
			material = "Wood",
			collide = true,
			rot = { 0, 90, 0 },
		})
		t.ok(near(b.size[1], 1) and near(b.size[3], 4), "4 long bar turned 90 runs along Z")
	end)

	t.test("kits and placements are valid", function()
		local problems = Decor.validate(HubLayout, Kits, DecorData.placements)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("no solid decor blocks a doorway", function()
		for _, spec in allDecor() do
			if spec.collide then
				local box = Decor.bounds(spec)
				for _, door in HubLayout.doors do
					local passage = HubBuilder.doorPassage(HubLayout, door, 4)
					t.ok(
						not HubBuilder.overlaps(passage, box),
						spec.name .. " blocks door " .. door.between[1] .. "/" .. door.between[2]
					)
				end
			end
		end
	end)

	t.test("nobody has to stand inside furniture at a hangout spot", function()
		for _, spec in allDecor() do
			if spec.collide then
				local box = Decor.bounds(spec)
				for _, spot in HubLayout.spots do
					local zone = HubBuilder.findZone(HubLayout, spot.zone)
					local floor = HubBuilder.heightAt(zone, spot.x, spot.z)
					local standing = {
						name = "Spot",
						kind = "prop",
						zone = spot.zone,
						pos = { spot.x, floor + 2.5, spot.z },
						size = { 2.4, 4.8, 2.4 },
						color = { 0, 0, 0 },
						material = "SmoothPlastic",
					}
					t.ok(
						not HubBuilder.overlaps(standing, box),
						spec.name .. " is in the way at spot " .. spot.id
					)
				end
			end
		end
	end)

	t.test("solid furniture doesn't sit inside other solid furniture", function()
		local solid = {}
		for i, p in DecorData.placements do
			for _, spec in Decor.expand(HubLayout, Kits, p) do
				if spec.collide then
					table.insert(solid, { spec = spec, box = Decor.bounds(spec), from = i })
				end
			end
		end
		for i = 1, #solid do
			for j = i + 1, #solid do
				local a, b = solid[i], solid[j]
				-- Pieces of the same kit may touch or overlap (chair legs under a seat), different kits may not.
				if a.from ~= b.from then
					t.ok(
						not HubBuilder.overlaps(a.box, b.box),
						string.format(
							"%s (%s) overlaps %s (%s)",
							a.spec.name,
							DecorData.placements[a.from].kit,
							b.spec.name,
							DecorData.placements[b.from].kit
						)
					)
				end
			end
		end
	end)

	t.test("solid furniture stays out of the hub's solid props", function()
		local props = {}
		for _, s in HubBuilder.build(HubLayout) do
			if s.kind == "prop" then
				table.insert(props, s)
			end
		end
		for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
			if spec.collide then
				local box = Decor.bounds(spec)
				for _, prop in props do
					t.ok(
						not HubBuilder.overlaps(box, prop),
						spec.name .. " is inside the " .. prop.name .. " prop"
					)
				end
			end
		end
	end)

	t.test("the spawn stays clear", function()
		local spawn = {
			name = "Spawn",
			kind = "prop",
			zone = "Hallway",
			pos = { 0, 3, 0 },
			size = { 8, 6, 8 },
			color = { 0, 0, 0 },
			material = "SmoothPlastic",
		}
		for _, spec in allDecor() do
			if not flatFloor(spec) then
				t.ok(not HubBuilder.overlaps(spawn, Decor.bounds(spec)), spec.name .. " is on the spawn")
			end
		end
	end)

	t.test("wainscoting leaves the door open and stays low", function()
		local w = DecorData.wainscot.Classroom
		local specs = Decor.wainscot(HubLayout, "Classroom", w.height, w.panel, w.rail)
		t.ok(#specs > 0)
		for _, s in specs do
			t.ok(s.pos[2] + s.size[2] / 2 <= w.height + 0.36, "panel too tall")
			t.ok(not (math.abs(s.pos[1]) < 4 and s.pos[3] > -9.5), "panel across the classroom door")
		end
	end)

	t.test("the hub stays small enough for phones", function()
		local decor = #allDecor()
		local hub = #HubBuilder.build(HubLayout)
		-- Anchored, mostly non-colliding parts: a few thousand run fine on phones. Raised from 1500 when the
		-- hub got its town ground (roads, lawns, buildings).
		t.ok(decor + hub < 2500, "too many parts: " .. (decor + hub))
	end)

	t.test("floor tiles make a checker inside the walls", function()
		local specs = Decor.tiles(HubBase, "Hallway", 4, { 1, 2, 3 }, { 4, 5, 6 })
		local tiles, borders = {}, 0
		for _, s in specs do
			t.eq(s.collide, false, "tiles aren't solid")
			t.ok(flatFloor(s), "tiles are flat")
			t.ok(
				s.pos[1] - s.size[1] / 2 >= -59 - 1e-6 and s.pos[1] + s.size[1] / 2 <= 59 + 1e-6,
				"inside in X"
			)
			t.ok(
				s.pos[3] - s.size[3] / 2 >= -7 - 1e-6 and s.pos[3] + s.size[3] / 2 <= 7 + 1e-6,
				"inside in Z"
			)
			if s.name == "Tile" then
				table.insert(tiles, s)
			else
				borders += 1
			end
		end
		t.eq(borders, 4)
		-- 117.8 x 12.8 inside the border with ~4 stud tiles: 29 x 3, half of them colored.
		t.eq(#tiles, math.ceil(29 * 3 / 2))
		for i = 1, #tiles do
			for j = i + 1, #tiles do
				t.ok(not HubBuilder.overlaps(tiles[i], tiles[j]), "tiles overlap")
			end
		end
		local plain = Decor.tiles(HubBase, "Classroom", 4, { 1, 2, 3 })
		t.eq(#plain, math.ceil(12 * 8 / 2), "no border: 46 x 30 makes 12 x 8")
	end)

	t.test("the snack machine and gear stand keep their names for the prompts", function()
		for _, spec in allDecor() do
			t.ok(
				spec.name ~= "SnackMachine" and spec.name ~= "GearStand",
				"a decor part took the name " .. spec.name
			)
		end
		local names = {}
		for _, prop in HubLayout.props do
			names[prop.name] = (names[prop.name] or 0) + 1
		end
		t.eq(names.SnackMachine, 1)
		t.eq(names.GearStand, 1)
	end)

	t.test("each hallway hangout spot has its own furniture nearby", function()
		local wanted = {
			NoticeBoard = "NoticeBoard",
			LunchCounter = "LunchCounter",
			LostAndFound = "LostAndFound",
			BookCart = "BookCart",
		}
		for spotId, kit in wanted do
			local spot
			for _, s in HubLayout.spots do
				if s.id == spotId then
					spot = s
				end
			end
			t.ok(spot ~= nil, spotId .. " spot exists")
			local found = false
			for _, p in DecorData.placements do
				if
					p.kit == kit
					and math.abs(p.x - spot.x) + math.abs(p.z - spot.z) <= 8 * HubSpread.SCALE
				then
					found = true
				end
			end
			t.ok(found, spotId .. " has a " .. kit .. " nearby")
		end
	end)

	t.test("hallway furniture stays out of the walls", function()
		for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
			if spec.zone == "Hallway" and spec.collide then
				local box = Decor.bounds(spec)
				local a = HubBuilder.findZone(HubLayout, "Hallway").area
				t.ok(box.pos[3] - box.size[3] / 2 >= a.minZ + 1 - 0.01, spec.name .. " is in the north wall")
				t.ok(box.pos[3] + box.size[3] / 2 <= a.maxZ - 1 + 0.01, spec.name .. " is in the south wall")
			end
		end
	end)

	t.test("roofs cover their zones, with a rim only on the outside edges", function()
		local specs = Decor.roofs(HubBase, DecorData.roofs)
		local roofs, rims = {}, {}
		for _, s in specs do
			t.eq(s.collide, false, "roofs aren't solid")
			if s.name == "Roof" then
				roofs[s.zone] = s
			else
				table.insert(rims, s)
			end
		end
		local hall = roofs.Hallway
		t.ok(hall ~= nil, "hallway has a roof")
		t.ok(near(hall.size[1], 120) and near(hall.size[3], 16), "hallway roof covers the hallway")
		t.ok(near(hall.pos[2] - hall.size[2] / 2, 12), "sits on the walls")
		t.ok(near(roofs.Stairs.pos[2] - roofs.Stairs.size[2] / 2, 24), "stairs roof sits on its taller walls")
		for _, r in rims do
			-- No rim on the line where the classroom and hallway roofs meet (z = -8, x -24 to 24).
			local onSeam = math.abs(r.pos[3] - -8) < 1
				and r.pos[1] + r.size[1] / 2 > -24 + 1e-6
				and r.pos[1] - r.size[1] / 2 < 24 - 1e-6
			t.ok(not onSeam, "rim across the classroom/hallway seam")
		end
	end)

	t.test("roofs hide only while you're inside", function()
		t.ok(Decor.roofHidden(DecorData.roofs, "Hallway"))
		t.ok(Decor.roofHidden(DecorData.roofs, "Classroom"))
		t.ok(not Decor.roofHidden(DecorData.roofs, "Street"))
		t.ok(not Decor.roofHidden(DecorData.roofs, "Rooftop"))
		t.ok(not Decor.roofHidden(DecorData.roofs, nil))
	end)

	t.test("brick facing covers the outside and keeps the street door open", function()
		local c = DecorData.cladding
		local specs = Decor.cladding(HubBase, c.zones, c.color, c.material)
		t.ok(#specs > 0)
		local streetDoor = HubBuilder.doorPassage(HubBase, HubBase.doors[4], 4)
		t.eq(HubBase.doors[4].between[2], "Street")
		local southHall = 0
		for _, s in specs do
			t.eq(s.collide, false)
			t.ok(not HubBuilder.overlaps(Decor.bounds(s), streetDoor), "facing over the street door")
			-- Facing is always outside every zone's floor area, or above a lower zone's walls.
			if s.zone == "Hallway" and s.pos[3] > 8 then
				southHall += s.size[1]
				t.ok(near(s.pos[2] - s.size[2] / 2, 0) and near(s.pos[2] + s.size[2] / 2, 12), "full height")
			end
			if s.zone == "Hallway" and s.pos[1] > 59 then
				t.ok(s.pos[2] - s.size[2] / 2 >= 4 - 1e-6, "street side starts above the fence")
			end
		end
		t.ok(near(southHall, 120), "the whole south side of the hallway is faced")
	end)

	t.test("outside placements stay out of the zones", function()
		local problems = Decor.validate(HubLayout, Kits, {
			{ kit = "Tree", zone = Decor.OUTSIDE, x = 0, z = 0 },
			{ kit = "Tree", zone = Decor.OUTSIDE, x = 0, z = 100 },
		})
		t.eq(#problems, 1)
		local outside = 0
		for _, p in DecorData.placements do
			if p.zone == Decor.OUTSIDE then
				outside += 1
			end
		end
		t.ok(outside > 20, "trees and windows outside")
	end)

	t.test("mood values are sane", function()
		t.ok(Mood.lighting.ClockTime >= 0 and Mood.lighting.ClockTime < 24)
		t.ok(Mood.lighting.Brightness > 0 and Mood.lighting.Brightness <= 5)
		t.ok(Mood.atmosphere.Density >= 0 and Mood.atmosphere.Density <= 1)
		t.ok(Mood.bloom.Intensity >= 0 and Mood.bloom.Intensity <= 1)
		for _, group in { Mood.lighting, Mood.atmosphere, Mood.color } do
			for key, value in group do
				if type(value) == "table" then
					t.eq(#value, 3, key .. " is an RGB color")
				end
			end
		end
	end)

	t.test("the street gate's path and crosswalk line up with the exit and miss the road dashes", function()
		local exit = (HubLayout.exits :: any)[1]
		local found = {}
		for _, p in DecorData.placements do
			if p.kit == "GatePosts" or p.kit == "GatePath" or p.kit == "TownCrosswalk" then
				found[p.kit] = p
				t.ok(near(p.x, exit.x), p.kit .. " lines up with the gate")
			end
		end
		t.ok(found.GatePosts and found.GatePath and found.TownCrosswalk, "gate, path and crosswalk placed")
		t.ok(near(found.GatePosts.z, exit.z), "posts sit in the fence line")
		-- The path runs from the fence to the road's curb (a 30 wide road centered on the crosswalk).
		local road = found.TownCrosswalk.z
		t.ok(
			near(found.GatePath.z - 12, exit.z) or math.abs(found.GatePath.z - 12 - exit.z) < 0.5,
			"path starts at the gate"
		)
		t.ok(math.abs(found.GatePath.z + 12 - (road - 15)) < 0.5, "path ends at the curb")
		-- TownRoad dashes are 9 long every 30 studs from x = 0; the crossing (8 wide) sits between two.
		local offset = (exit.x % 30 + 30) % 30
		t.ok(offset - 4 > 4.5 and offset + 4 < 30 - 4.5, "crosswalk misses the dashes")
	end)

	t.test("the street's sidewalks run from the front door to the park", function()
		for _, p in DecorData.placements do
			if p.kit == "Sidewalks" then
				local len = Kits.Sidewalks[1].size[1]
				local street = HubBuilder.findZone(HubLayout, "Street")
				t.ok(math.abs(p.x - len / 2 - street.area.minX) < 2, "starts at the front door")
				local lawn
				for _, q in DecorData.placements do
					if q.kit == "Lawn" and q.zone == "Street" then
						lawn = q
					end
				end
				t.ok(lawn ~= nil)
				t.ok(p.x + len / 2 <= lawn.x - 11.5 + 0.5, "ends at the park")
				t.ok(p.x + len / 2 >= lawn.x - 11.5 - 6, "reaches the park")
			end
		end
	end)
end
