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
		for world = 1, #Worlds do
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
		for world = 1, #Worlds do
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

	t.test("every kind of room has a centerpiece in every world", function()
		for world = 1, #Worlds do
			local d = Dressing[world]
			for _, kind in { "start", "battle", "treasure", "safe", "stairs", "boss" } do
				local center = d.centers[kind]
				t.ok(center ~= nil, string.format("world %d has a %s centerpiece", world, kind))
				t.ok(Kits[center.kit] ~= nil, "unknown centerpiece kit " .. center.kit)
			end
		end
		t.ok(
			Dressing[1].centers.battle.kit ~= Dressing[2].centers.battle.kit,
			"battle rooms differ per world"
		)
		t.ok(Dressing[1].centers.boss.kit ~= Dressing[3].centers.boss.kit, "boss rooms differ per world")
	end)

	t.test("centerpieces stay in the middle and keep the lanes between doors walkable", function()
		local reach = UndersideDecor.CENTER_REACH
		local lane = UndersideDecor.LANE
		for world = 1, #Worlds do
			for seed = 1, 6 do
				local floor = FloorGen.generate(seed * 37 + world, FloorPieces["World" .. world])
				local specs = UndersideDecor.centers(floor, ORIGIN, Dressing[world], Kits)
				t.ok(#specs >= #floor.rooms, "every room gets something")
				t.ok(#specs < 90 * #floor.rooms, "too many parts per room")
				for _, spec in specs do
					local box = Decor.bounds(spec)
					local room, c = roomAt(floor, box.pos[1], box.pos[3])
					t.ok(room ~= nil, spec.name .. " isn't in a room")
					local dx, dz = math.abs(box.pos[1] - c[1]), math.abs(box.pos[3] - c[3])
					local ex, ez = box.size[1] / 2, box.size[3] / 2
					t.ok(
						dx + ex <= reach + 1e-6 and dz + ez <= reach + 1e-6,
						string.format("%s reaches too far (%.2f, %.2f)", spec.name, dx + ex, dz + ez)
					)
					t.ok(box.pos[2] - box.size[2] / 2 >= ORIGIN[2] - 0.05, spec.name .. " is under the floor")
					-- Solid and taller than a step, below head height: only in the diagonals.
					local bottom = box.pos[2] - box.size[2] / 2 - ORIGIN[2]
					local top = box.pos[2] + box.size[2] / 2 - ORIGIN[2]
					if spec.collide and top > 1.5 and bottom < 7 then
						t.ok(
							dx - ex >= lane - 1e-6 and dz - ez >= lane - 1e-6,
							string.format("%s (%s) blocks a lane", spec.name, room.kind)
						)
					end
				end
			end
		end
	end)

	t.test("every centerpiece kit (boss stages too) keeps the lanes walkable", function()
		local reach = UndersideDecor.CENTER_REACH
		local lane = UndersideDecor.LANE
		for world = 1, #Worlds do
			for kind, center in Dressing[world].centers do
				for _, spec in Decor.place(Kits, { kit = center.kit, zone = "Underside", x = 0, z = 0 }, 0) do
					local box = Decor.bounds(spec)
					local dx, dz = math.abs(box.pos[1]), math.abs(box.pos[3])
					local ex, ez = box.size[1] / 2, box.size[3] / 2
					local bottom = box.pos[2] - box.size[2] / 2
					local top = box.pos[2] + box.size[2] / 2
					local what = string.format("%s.%s (world %d %s)", center.kit, spec.name, world, kind)
					t.ok(dx + ex <= reach + 1e-6 and dz + ez <= reach + 1e-6, what .. " reaches too far")
					t.ok(bottom >= -0.05, what .. " is under the floor")
					t.ok(top < UndersideBuilder.WALL_HEIGHT + 1, what .. " pokes over the walls")
					if spec.collide and top > 1.5 and bottom < 7 then
						t.ok(dx - ex >= lane - 1e-6 and dz - ez >= lane - 1e-6, what .. " blocks a lane")
					end
				end
			end
		end
	end)

	t.test("the gift sits on top of the treasure pedestal", function()
		for world = 1, #Worlds do
			local d = Dressing[world]
			local lift = UndersideDecor.lift(d, "treasure")
			local top = 0
			for _, spec in
				Decor.place(Kits, { kit = d.centers.treasure.kit, zone = "Underside", x = 0, z = 0 }, 0)
			do
				local box = Decor.bounds(spec)
				if spec.collide and math.abs(box.pos[1]) < 2 and math.abs(box.pos[3]) < 2 then
					top = math.max(top, box.pos[2] + box.size[2] / 2)
				end
			end
			t.ok(
				math.abs(top - lift) < 0.05,
				string.format("world %d gift lift %.2f, pedestal top %.2f", world, lift, top)
			)
			t.eq(UndersideDecor.lift(d, "battle"), 0)
		end
	end)

	t.test("same floor, same centerpieces", function()
		local floor = FloorGen.generate(9, FloorPieces.World3)
		local a = UndersideDecor.centers(floor, ORIGIN, Dressing[3], Kits)
		local b = UndersideDecor.centers(floor, ORIGIN, Dressing[3], Kits)
		t.eq(#a, #b)
		for i = 1, #a do
			t.eq(a[i].name, b[i].name)
			t.eq(a[i].pos[3], b[i].pos[3])
		end
	end)

	t.test(
		"the Silent City's lit windows: one per rallied friend, in the start room, out of the lanes",
		function()
			local SideBonds = require("../src/shared/Data/SideBonds")
			t.ok(Worlds[8].windows == true, "world 8 has lit windows")
			local colors = {}
			for _, def in SideBonds do
				table.insert(colors, def.color)
			end
			t.ok(#colors <= UndersideDecor.WINDOW_SLOTS, "a slot for every side Bond friend")
			local reach, lane = UndersideDecor.CENTER_REACH, UndersideDecor.LANE
			for seed = 1, 5 do
				local floor = FloorGen.generate(seed * 11, FloorPieces.World8)
				t.eq(#UndersideDecor.windows(floor, ORIGIN, {}, Kits), 0, "nobody rallied, no windows")
				for n = 1, #colors do
					local some = table.move(colors, 1, n, 1, {})
					local specs = UndersideDecor.windows(floor, ORIGIN, some, Kits)
					local windows, houses = {}, {}
					for _, spec in specs do
						local box = Decor.bounds(spec)
						local room, c = roomAt(floor, box.pos[1], box.pos[3])
						t.ok(room ~= nil and room.id == floor.start, spec.name .. " is in the start room")
						local dx, dz = math.abs(box.pos[1] - c[1]), math.abs(box.pos[3] - c[3])
						local ex, ez = box.size[1] / 2, box.size[3] / 2
						t.ok(
							dx + ex <= reach + 1e-6 and dz + ez <= reach + 1e-6,
							spec.name .. " reaches too far"
						)
						if spec.collide then
							t.ok(
								dx - ex >= lane - 1e-6 and dz - ez >= lane - 1e-6,
								spec.name .. " blocks a lane"
							)
						end
						if spec.name == "Window" then
							table.insert(windows, spec)
						elseif spec.name == "House" then
							table.insert(houses, box)
						end
					end
					t.eq(#windows, n, n .. " friends, " .. n .. " windows")
					for i, w in windows do
						t.eq(w.color[1], some[i][1], "window " .. i .. " glows in its friend's color")
						t.eq(w.color[3], some[i][3])
					end
					for i = 1, #houses do
						for j = i + 1, #houses do
							local a, b = houses[i], houses[j]
							local apart = math.abs(a.pos[1] - b.pos[1]) >= (a.size[1] + b.size[1]) / 2
								or math.abs(a.pos[3] - b.pos[3]) >= (a.size[3] + b.size[3]) / 2
							t.ok(apart, "houses " .. i .. " and " .. j .. " don't overlap")
						end
					end
				end
			end
			-- Extra colors past the slots are left out rather than stacked.
			local many = table.create(12, { 255, 0, 0 })
			local floor = FloorGen.generate(3, FloorPieces.World8)
			local count = 0
			for _, spec in UndersideDecor.windows(floor, ORIGIN, many, Kits) do
				if spec.name == "Window" then
					count += 1
				end
			end
			t.eq(count, UndersideDecor.WINDOW_SLOTS)
		end
	)
end
