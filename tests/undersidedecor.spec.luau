local Decor = require("../src/shared/Logic/Decor")
local FloorGen = require("../src/shared/Logic/FloorGen")
local UndersideBuilder = require("../src/shared/Logic/UndersideBuilder")
local UndersideDecor = require("../src/shared/Logic/UndersideDecor")
local Dressing = require("../src/shared/Data/UndersideDecor")
local FloorPieces = require("../src/shared/Data/FloorPieces")
local Kits = require("../src/shared/Data/Kits")
local Worlds = require("../src/shared/Data/Worlds")

local ORIGIN = { 4000, 400, 0 }

-- Which room's square is this point in?
local function roomAt(floor, x, z)
	local half = UndersideBuilder.ROOM / 2
	for _, room in floor.rooms do
		local c = UndersideBuilder.roomCenter(room, ORIGIN)
		if math.abs(x - c[1]) <= half and math.abs(z - c[3]) <= half then
			return room, c
		end
	end
	return nil, nil
end

return function(t)
	t.test("every world has dressing with real kits", function()
		for world = 1, 3 do
			local d = Dressing[world]
			t.ok(d ~= nil, "world " .. world .. " has dressing")
			t.ok(#d.corners >= 2 and #d.walls >= 2 and #d.accents >= 1, "world " .. world .. " has enough")
			for _, kit in d.corners do
				t.ok(Kits[kit] ~= nil, "unknown corner kit " .. kit)
			end
			for _, w in d.walls do
				t.ok(Kits[w.kit] ~= nil, "unknown wall kit " .. w.kit)
				t.ok(w.y > 2 and w.y < UndersideBuilder.WALL_HEIGHT - 1, w.kit .. " hangs on the wall")
			end
		end
		t.ok(#Worlds >= 3 or Worlds[3] ~= nil, "3 worlds")
	end)

	t.test("decor stays inside its room, off the doorways and out of the middle", function()
		local half = UndersideBuilder.ROOM / 2 - UndersideBuilder.WALL_THICKNESS / 2
		local gap = UndersideBuilder.DOOR / 2
		for world = 1, 3 do
			for seed = 1, 12 do
				local floor = FloorGen.generate(seed * 101 + world, FloorPieces["World" .. world])
				local specs = UndersideDecor.build(floor, ORIGIN, Dressing[world], Kits)
				t.ok(#specs > 0)
				t.ok(#specs < 60 * #floor.rooms, "too many parts per room")
				for _, spec in specs do
					local box = Decor.bounds(spec)
					local x, z = box.pos[1], box.pos[3]
					local room, c = roomAt(floor, x, z)
					t.ok(room ~= nil, spec.name .. " isn't in a room")
					local dx, dz = x - c[1], z - c[3]
					local ex, ez = box.size[1] / 2, box.size[3] / 2
					t.ok(
						math.abs(dx) + ex <= half + 1e-6 and math.abs(dz) + ez <= half + 1e-6,
						string.format(
							"%s is in a wall (%.3f, %.3f, ext %.3f, %.3f)",
							spec.name,
							dx,
							dz,
							ex,
							ez
						)
					)
					-- The middle 28 x 28 stays clear for the room's own things and the enemies.
					t.ok(math.abs(dx) - ex >= 14 or math.abs(dz) - ez >= 14, spec.name .. " is in the middle")
					-- Door gaps (the middle 12 studs of each wall) stay clear near the walls.
					local nearNS = math.abs(dz) + ez > half - 4
					local nearWE = math.abs(dx) + ex > half - 4
					if nearNS then
						t.ok(math.abs(dx) - ex >= gap, spec.name .. " blocks a north/south door")
					end
					if nearWE then
						t.ok(math.abs(dz) - ez >= gap, spec.name .. " blocks a west/east door")
					end
					t.ok(spec.pos[2] >= ORIGIN[2] - 0.5, spec.name .. " is under the floor")
				end
			end
		end
	end)

	t.test("same floor, same decor", function()
		local floor = FloorGen.generate(42, FloorPieces.World1)
		local a = UndersideDecor.build(floor, ORIGIN, Dressing[1], Kits)
		local b = UndersideDecor.build(floor, ORIGIN, Dressing[1], Kits)
		t.eq(#a, #b)
		for i = 1, #a do
			t.eq(a[i].name, b[i].name)
			t.eq(a[i].pos[1], b[i].pos[1])
		end
	end)

	t.test("rooms next to each other don't all look the same", function()
		local floor = FloorGen.generate(7, FloorPieces.World2)
		local seen = {}
		for _, room in floor.rooms do
			local p = UndersideDecor.placements(room, 0, 0, Dressing[2])
			seen[p[1].kit] = true
		end
		local kinds = 0
		for _ in seen do
			kinds += 1
		end
		t.ok(kinds >= 2, "first corner varies between rooms")
	end)
end
