local HubSpread = require("../src/shared/Logic/HubSpread")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local Decor = require("../src/shared/Logic/Decor")
local HubBase = require("../src/shared/Data/HubBase")
local HubLayout = require("../src/shared/Data/HubLayout")
local DecorData = require("../src/shared/Data/Decor")
local Kits = require("../src/shared/Data/Kits")

local function near(a, b)
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("rooms get bigger by the spread scale", function()
		local s = HubSpread.SCALE
		t.ok(s > 1, "spread actually spreads")
		for i, zone in HubBase.zones do
			local a, b = zone.area, HubLayout.zones[i].area
			t.ok(near(b.maxX - b.minX, (a.maxX - a.minX) * s), zone.id .. " width")
			t.ok(near(b.maxZ - b.minZ, (a.maxZ - a.minZ) * s), zone.id .. " depth")
			t.eq(HubLayout.zones[i].floorY, zone.floorY, "heights don't change")
		end
	end)

	t.test("things against a wall stay against it", function()
		local layout = {
			zones = { { id = "A", area = { minX = -10, minZ = -10, maxX = 10, maxZ = 10 } } },
			doors = {},
			props = {},
			spots = {},
			spawnZone = "A",
		} :: any
		local x, z = HubSpread.point(layout, "A", -9, 9, 2)
		t.eq(x, -19, "one stud from the west wall")
		t.eq(z, 19, "one stud from the south wall")
		x, z = HubSpread.point(layout, "A", 3, -2, 2)
		t.eq(x, 6, "middle spreads")
		t.eq(z, -4)
		-- Outside, just past a wall: keeps its distance (outer windows); far away: plain scaling.
		x, z = HubSpread.point(layout, "Outside", 12, 0, 2)
		t.eq(x, 22)
		t.eq(z, 0)
		x, z = HubSpread.point(layout, "Outside", 50, 50, 2)
		t.eq(x, 100)
		t.eq(z, 100)
	end)

	t.test("doors still sit on the edge both zones share", function()
		for _, door in HubLayout.doors do
			local a = HubBuilder.findZone(HubLayout, door.between[1])
			local b = HubBuilder.findZone(HubLayout, door.between[2])
			t.ok(HubBuilder.doorSide(a, door) ~= nil, "door on " .. a.id)
			t.ok(HubBuilder.doorSide(b, door) ~= nil, "door on " .. b.id)
		end
	end)

	t.test("every spot and prop is still in its zone", function()
		for _, spot in HubLayout.spots do
			local zone = HubBuilder.zoneAt(HubLayout, spot.x, spot.z)
			t.ok(zone and zone.id == spot.zone, spot.id .. " in " .. spot.zone)
		end
		for _, prop in HubLayout.props do
			local zone = HubBuilder.zoneAt(HubLayout, prop.x, prop.z)
			t.ok(zone and zone.id == prop.zone, prop.name .. " in " .. prop.zone)
		end
	end)

	t.test("spread decor passes the decor checks", function()
		local problems = Decor.validate(HubLayout, Kits, DecorData.placements)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)
end
