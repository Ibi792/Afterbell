local FloorGen = require("../src/shared/Logic/FloorGen")
local FloorPieces = require("../src/shared/Data/FloorPieces")

local KINDS = { "start", "battle", "treasure", "safe", "stairs", "boss" }

local function count(floor, kind)
	local n = 0
	for _, room in floor.rooms do
		if room.kind == kind then
			n += 1
		end
	end
	return n
end

local function layout(floor)
	local parts = {}
	for _, room in floor.rooms do
		table.insert(
			parts,
			string.format("%d,%d:%s:%s", room.x, room.y, room.kind, table.concat(room.doors, "/"))
		)
	end
	return table.concat(parts, " ")
end

-- Every rule a floor has to follow. Fails with the seed in the message so a bad layout is easy to replay.
local function checkFloor(t, floor, rooms, grid)
	local tag = "seed " .. tostring(floor.seed) .. ": "
	t.eq(#floor.rooms, rooms, tag .. "room count")
	local cells = {}
	for id, room in floor.rooms do
		t.eq(room.id, id, tag .. "id matches index")
		t.ok(room.x >= 1 and room.x <= grid and room.y >= 1 and room.y <= grid, tag .. "inside the grid")
		local cell = room.x .. "," .. room.y
		t.ok(cells[cell] == nil, tag .. "two rooms in " .. cell)
		cells[cell] = true
		t.ok(#room.doors >= 1, tag .. "room " .. id .. " has a door")
		for _, other in room.doors do
			local o = floor.rooms[other]
			t.ok(o ~= nil, tag .. "door to a real room")
			t.ok(table.find(o.doors, id) ~= nil, tag .. "doors go both ways")
			t.eq(math.abs(o.x - room.x) + math.abs(o.y - room.y), 1, tag .. "doors only join touching rooms")
		end
		t.ok(table.find(FloorPieces.World1[room.kind], room.piece) ~= nil, tag .. "piece fits the kind")
	end

	-- The point of this module: you can walk from the start to every room.
	local dist = FloorGen.distances(floor)
	for id, room in floor.rooms do
		t.ok(dist[id] ~= nil, tag .. "room " .. id .. " is reachable")
		t.eq(room.depth, dist[id], tag .. "depth")
	end

	t.eq(count(floor, "start"), 1, tag .. "one start")
	t.eq(count(floor, "stairs"), 1, tag .. "one stairs")
	t.eq(count(floor, "safe"), 1, tag .. "one safe room")
	t.eq(count(floor, "treasure"), 1, tag .. "one treasure room")
	t.eq(floor.rooms[floor.start].kind, "start")
	t.eq(floor.rooms[floor.stairs].kind, "stairs")
	t.eq(floor.rooms[floor.safe].kind, "safe")
	for _, room in floor.rooms do
		t.ok(room.depth <= floor.rooms[floor.stairs].depth, tag .. "stairs are the farthest room")
	end
	t.ok(floor.rooms[floor.safe].depth >= 1, tag .. "safe room isn't the start")
end

return function(t)
	t.test("every room is reachable, for 100 seeds", function()
		for seed = 1, 100 do
			checkFloor(
				t,
				FloorGen.generate(seed, FloorPieces.World1),
				FloorGen.DEFAULT_ROOMS,
				FloorGen.DEFAULT_GRID
			)
		end
	end)

	t.test("small and packed floors follow the rules too", function()
		for seed = 1, 100 do
			checkFloor(t, FloorGen.generate(seed * 7919, FloorPieces.World1, { rooms = 4, grid = 3 }), 4, 3)
			checkFloor(t, FloorGen.generate(seed, FloorPieces.World1, { rooms = 16, grid = 4 }), 16, 4)
		end
	end)

	t.test("same seed, same floor; different seeds, different floors", function()
		t.eq(
			layout(FloorGen.generate(42, FloorPieces.World1)),
			layout(FloorGen.generate(42, FloorPieces.World1))
		)
		local seen, unique = {}, 0
		for seed = 1, 100 do
			local l = layout(FloorGen.generate(seed, FloorPieces.World1))
			if not seen[l] then
				seen[l] = true
				unique += 1
			end
		end
		t.ok(unique >= 80, "only " .. unique .. " different layouts in 100 seeds")
	end)

	t.test("floors use the whole piece list over time", function()
		local used = {}
		for seed = 1, 50 do
			for _, room in FloorGen.generate(seed, FloorPieces.World1).rooms do
				used[room.piece] = true
			end
		end
		for _, kind in KINDS do
			for _, piece in if kind == "boss" then {} else FloorPieces.World1[kind] do -- boss floors are Underside's
				t.ok(used[piece], piece .. " never showed up")
			end
		end
	end)

	t.test("bad options are refused", function()
		t.ok(not pcall(FloorGen.generate, 1, FloorPieces.World1, { rooms = 3 }), "too few rooms")
		t.ok(
			not pcall(FloorGen.generate, 1, FloorPieces.World1, { rooms = 10, grid = 3 }),
			"too many for the grid"
		)
		t.ok(not pcall(FloorGen.generate, 1, { start = { "A" } }), "missing pieces")
	end)

	t.test("every world's piece set covers every room kind", function()
		for world, set in FloorPieces do
			for _, kind in KINDS do
				t.ok(set[kind] ~= nil and #set[kind] > 0, world .. " has " .. kind .. " pieces")
				local seen = {}
				for _, piece in set[kind] do
					t.ok(not seen[piece], world .. " duplicate piece " .. piece)
					seen[piece] = true
				end
			end
		end
	end)
end
