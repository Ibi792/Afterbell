local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")
local HubBase = require("../src/shared/Data/HubBase")
local Classmates = require("../src/shared/Data/Classmates")

local function specsOfKind(specs, kinds)
	local out = {}
	for _, s in specs do
		if kinds[s.kind] then
			table.insert(out, s)
		end
	end
	return out
end

return function(t)
	t.test("cutSegment leaves the pieces around openings", function()
		local pieces = HubBuilder.cutSegment(0, 20, { { 12, 16 }, { 2, 4 } })
		t.eq(#pieces, 3)
		t.eq(pieces[1][1], 0)
		t.eq(pieces[1][2], 2)
		t.eq(pieces[2][1], 4)
		t.eq(pieces[2][2], 12)
		t.eq(pieces[3][1], 16)
		t.eq(pieces[3][2], 20)
		t.eq(#HubBuilder.cutSegment(0, 8, { { 0, 8 } }), 0, "door as wide as the wall")
	end)

	t.test("zone ids are unique and the 4 main areas exist", function()
		local seen = {}
		local areas = 0
		for _, zone in HubLayout.zones do
			t.ok(not seen[zone.id], "duplicate zone " .. zone.id)
			seen[zone.id] = true
			if not zone.connector then
				areas += 1
			end
		end
		for _, id in { "Classroom", "Hallway", "Rooftop", "Street" } do
			t.ok(seen[id], id .. " exists")
		end
		t.eq(areas, 4)
	end)

	t.test("zones do not overlap", function()
		local zones = HubLayout.zones
		for i = 1, #zones do
			for j = i + 1, #zones do
				local a, b = zones[i].area, zones[j].area
				local overlapX = math.min(a.maxX, b.maxX) - math.max(a.minX, b.minX)
				local overlapZ = math.min(a.maxZ, b.maxZ) - math.max(a.minZ, b.minZ)
				t.ok(overlapX <= 0 or overlapZ <= 0, zones[i].id .. " overlaps " .. zones[j].id)
			end
		end
	end)

	t.test("spawn is inside the spawn zone", function()
		local zone = HubBuilder.zoneAt(HubLayout, 0, 0)
		t.ok(zone ~= nil, "spawn point is in a zone")
		t.eq(zone.id, HubLayout.spawnZone)
	end)

	t.test("every door sits on the shared edge of two real zones at the same height", function()
		for _, door in HubLayout.doors do
			local name = door.between[1] .. "/" .. door.between[2]
			local a = HubBuilder.findZone(HubLayout, door.between[1])
			local b = HubBuilder.findZone(HubLayout, door.between[2])
			t.ok(a and b, name .. " zones exist")
			t.ok(HubBuilder.doorSide(a, door) ~= nil, name .. " on edge of " .. a.id)
			t.ok(HubBuilder.doorSide(b, door) ~= nil, name .. " on edge of " .. b.id)
			local ha = HubBuilder.heightAt(a, door.x, door.z)
			local hb = HubBuilder.heightAt(b, door.x, door.z)
			t.ok(math.abs(ha - hb) <= 1, name .. " floor heights match (" .. ha .. " vs " .. hb .. ")")
		end
	end)

	t.test("you can walk from spawn to every zone", function()
		local reach = HubBuilder.reachable(HubLayout, HubLayout.spawnZone)
		for _, zone in HubLayout.zones do
			t.ok(reach[zone.id], zone.id .. " is reachable")
		end
	end)

	t.test("no wall or prop blocks a doorway", function()
		local specs = HubBuilder.build(HubLayout)
		local blockers = specsOfKind(specs, { wall = true, prop = true })
		for _, door in HubLayout.doors do
			local passage = HubBuilder.doorPassage(HubLayout, door, 4)
			for _, s in blockers do
				t.ok(
					not HubBuilder.overlaps(passage, s),
					s.name .. " (" .. s.zone .. ") blocks door " .. door.between[1] .. "/" .. door.between[2]
				)
			end
		end
	end)

	t.test("every wall side without a door is closed", function()
		-- Total wall length per zone = perimeter minus door widths.
		local specs = HubBuilder.build(HubLayout)
		local tWall = HubBuilder.WALL_THICKNESS
		for _, zone in HubLayout.zones do
			local a = zone.area
			local w, d = a.maxX - a.minX, a.maxZ - a.minZ
			local expected = 2 * w + 2 * (d - 2 * tWall)
			local gaps = table.clone(HubLayout.doors)
			for _, exit in HubLayout.exits or {} do
				table.insert(gaps, exit)
			end
			for _, door in gaps do
				if
					(door.between[1] == zone.id or door.between[2] == zone.id)
					and HubBuilder.doorSide(zone, door)
				then
					expected -= door.width
				end
			end
			local total = 0
			for _, s in specs do
				if s.kind == "wall" and s.zone == zone.id then
					total += math.max(s.size[1], s.size[3])
				end
			end
			t.ok(math.abs(total - expected) < 0.01, zone.id .. " wall length " .. total .. " vs " .. expected)
		end
	end)

	t.test("stairs climb 1 stud per step and meet the rooftop", function()
		local specs = HubBuilder.build(HubBase)
		local stairs = HubBuilder.findZone(HubBase, "Stairs")
		local rooftop = HubBuilder.findZone(HubBase, "Rooftop")
		local tops = {}
		for _, s in specs do
			if s.kind == "step" then
				table.insert(tops, s.pos[2] + s.size[2] / 2)
			end
		end
		t.eq(#tops, stairs.stairs.rise)
		table.sort(tops)
		local last = stairs.floorY
		for _, top in tops do
			t.ok(top - last <= 1 + 1e-6, "step too tall")
			last = top
		end
		t.eq(last, rooftop.floorY)
		t.eq(HubBuilder.heightAt(stairs, -92, 0), 16)
		t.eq(HubBuilder.heightAt(stairs, -60, 0), 0)
		t.eq(HubBuilder.heightAt(stairs, -76, 0), 8)
	end)

	t.test("props sit inside their zone on real materials", function()
		for _, prop in HubLayout.props do
			local zone = HubBuilder.findZone(HubLayout, prop.zone)
			t.ok(zone ~= nil, prop.name .. " zone exists")
			local a = zone.area
			t.ok(prop.x - prop.w / 2 >= a.minX and prop.x + prop.w / 2 <= a.maxX, prop.name .. " fits in X")
			t.ok(prop.z - prop.d / 2 >= a.minZ and prop.z + prop.d / 2 <= a.maxZ, prop.name .. " fits in Z")
			t.ok(HubBuilder.Materials[prop.material or "SmoothPlastic"], prop.name .. " material")
		end
		for _, zone in HubLayout.zones do
			t.ok(HubBuilder.Materials[zone.floorMaterial], zone.id .. " floor material")
		end
		for _, s in HubBuilder.build(HubLayout) do
			t.ok(HubBuilder.Materials[s.material], s.name .. " material " .. s.material)
			t.ok(s.size[1] > 0 and s.size[2] > 0 and s.size[3] > 0, s.name .. " has size")
		end
	end)

	t.test("spots are inside their zone and not inside a prop", function()
		local seen = {}
		for _, spot in HubLayout.spots do
			t.ok(not seen[spot.id], "duplicate spot " .. spot.id)
			seen[spot.id] = true
			local zone = HubBuilder.zoneAt(HubLayout, spot.x, spot.z)
			t.ok(zone and zone.id == spot.zone, spot.id .. " is in " .. spot.zone)
			for _, prop in HubLayout.props do
				local inside = math.abs(spot.x - prop.x) < prop.w / 2
					and math.abs(spot.z - prop.z) < prop.d / 2
				t.ok(not inside or prop.h <= 0.5, spot.id .. " is inside " .. prop.name)
			end
		end
	end)

	t.test("every classmate hangout has a spot in the hub", function()
		local labels = {}
		for _, spot in HubLayout.spots do
			labels[spot.label] = true
		end
		for id, mate in Classmates do
			for _, hangout in mate.hangouts do
				t.ok(labels[hangout], id .. " hangout '" .. hangout .. "' has a spot")
			end
		end
	end)

	t.test("zoneAt finds the right area", function()
		t.eq(HubBuilder.zoneAt(HubBase, 0, -20).id, "Classroom")
		t.eq(HubBuilder.zoneAt(HubBase, -110, 0).id, "Rooftop")
		t.eq(HubBuilder.zoneAt(HubBase, 100, 0).id, "Street")
		t.eq(HubBuilder.zoneAt(HubBase, -76, 0).id, "Stairs")
		t.eq(HubBuilder.zoneAt(HubBase, 0, 100), nil)
	end)

	t.test("exits sit on their zone's outer edge and nothing blocks them", function()
		t.ok(#(HubLayout.exits or {}) >= 1, "the town street has a way out")
		local specs = HubBuilder.build(HubLayout)
		local blockers = specsOfKind(specs, { wall = true, prop = true })
		for _, exit in HubLayout.exits or {} do
			t.eq(exit.between[2], HubBuilder.OUTSIDE)
			local zone = HubBuilder.findZone(HubLayout, exit.between[1])
			t.ok(zone ~= nil, exit.between[1] .. " exists")
			t.ok(HubBuilder.doorSide(zone, exit) ~= nil, "exit on the edge of " .. exit.between[1])
			local passage = HubBuilder.doorPassage(HubLayout, exit, 4)
			for _, s in blockers do
				t.ok(
					not HubBuilder.overlaps(passage, s),
					s.name .. " blocks the " .. exit.between[1] .. " exit"
				)
			end
			-- Just outside is open ground, not another zone.
			local side = HubBuilder.doorSide(zone, exit)
			local ox = exit.x + (if side == "east" then 2 elseif side == "west" then -2 else 0)
			local oz = exit.z + (if side == "south" then 2 elseif side == "north" then -2 else 0)
			t.eq(HubBuilder.zoneAt(HubLayout, ox, oz), nil, "exit leads outside")
		end
	end)
end
