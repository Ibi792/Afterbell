local Worlds = require("../src/shared/Data/Worlds")
local Decor = require("../src/shared/Logic/Decor")
local FloorGen = require("../src/shared/Logic/FloorGen")
local RoomShapes = require("../src/shared/Logic/RoomShapes")
local Underside = require("../src/shared/Logic/Underside")
local UndersideBuilder = require("../src/shared/Logic/UndersideBuilder")
local UndersideDecor = require("../src/shared/Logic/UndersideDecor")
local Dressing = require("../src/shared/Data/UndersideDecor")
local Enemies = require("../src/shared/Data/Enemies")
local FloorPieces = require("../src/shared/Data/FloorPieces")
local Kits = require("../src/shared/Data/Kits")

local HALF = UndersideBuilder.ROOM / 2
local ORIGIN = { 4000, 400, 0 }

local function floors(n)
	local out = {}
	for world = 1, #Worlds do
		for seed = 1, n do
			table.insert(out, {
				world = world,
				floor = FloorGen.generate(seed * 131 + world, FloorPieces["World" .. world]),
			})
		end
	end
	return out
end

return function(t)
	t.test("every room gets a known shape; start rooms stay square", function()
		local seen = {}
		local doubles = 0
		for _, f in floors(40) do
			local floorDoubles = 0
			for _, room in f.floor.rooms do
				t.ok(table.find({ "square", "cut", "hall", "notch" }, room.shape) ~= nil, "unknown shape")
				seen[room.shape] = true
				if room.kind == "start" then
					t.eq(room.shape, "square", "start room is square")
				end
				for _, id in room.open do
					t.ok(table.find(room.doors, id) ~= nil, "open walls only between linked rooms")
					t.ok(table.find(f.floor.rooms[id].open, room.id) ~= nil, "open both ways")
					t.eq(room.kind, "battle")
					t.eq(room.shape, "square", "double room halves are square")
					floorDoubles += 1
				end
			end
			t.ok(floorDoubles == 0 or floorDoubles == 2, "at most one double room per floor")
			doubles += floorDoubles / 2
		end
		for _, shape in { "square", "cut", "hall", "notch" } do
			t.ok(seen[shape], shape .. " shows up")
		end
		t.ok(doubles > 10, "double rooms show up")
	end)

	t.test("shapes didn't change the floors: same rooms, doors and kinds as before shapes", function()
		-- Layouts from before room shapes existed. Shapes use their own rng, so these must not move.
		local before = {
			[42] = "3,3:start:Front Door:2/4/5/8 2,3:battle:Bounce Room:1/3 1,3:battle:Karaoke Corner:2/9 4,3:treasure:Gift Table:1/6 3,2:battle:Balloon Hall:1 5,3:battle:Pizza Pile:4/7 5,4:stairs:Spiral Stairs:6 3,4:battle:Dance Floor:1 1,2:safe:Backyard Bench:3",
			[7] = "3,3:start:Front Door:2/3/5 4,3:battle:Streamer Maze:1/6/9 3,2:treasure:Gift Table:1/4/8 2,2:battle:Snack Table:3/7 3,4:battle:Dance Floor:1 5,3:battle:Photo Booth:2 2,1:stairs:Spiral Stairs:4 3,1:battle:Karaoke Corner:3 4,4:safe:Quiet Hallway:2",
		}
		for seed, expected in before do
			local floor = FloorGen.generate(seed, FloorPieces.World1)
			local parts = {}
			for _, room in floor.rooms do
				table.insert(
					parts,
					string.format(
						"%d,%d:%s:%s:%s",
						room.x,
						room.y,
						room.kind,
						room.piece,
						table.concat(room.doors, "/")
					)
				)
			end
			t.eq(table.concat(parts, " "), expected, "seed " .. seed)
			local again = FloorGen.generate(seed, FloorPieces.World1)
			for i, room in floor.rooms do
				t.eq(room.shape, again.rooms[i].shape, "same seed, same shapes")
				t.eq(room.turn, again.rooms[i].turn)
			end
		end
	end)

	t.test("the middle and a lane from every door to the middle stay open", function()
		local lane = RoomShapes.LANE - 0.5
		local mid = RoomShapes.OPEN - 0.01
		for _, f in floors(40) do
			for _, room in f.floor.rooms do
				local layout = RoomShapes.layout(f.floor, room, HALF)
				local tag = string.format("seed %d room %d (%s)", f.floor.seed, room.id, room.shape)
				for x = -mid, mid, 2 do
					for z = -mid, mid, 2 do
						t.ok(RoomShapes.isOpen(layout, x, z, HALF), tag .. " middle blocked")
					end
				end
				for side in layout.doors do
					for along = 0, HALF - 0.01, 1 do
						for across = -lane, lane, 1 do
							local x, z
							if side == "N" then
								x, z = across, -along
							elseif side == "S" then
								x, z = across, along
							elseif side == "E" then
								x, z = along, across
							else
								x, z = -along, across
							end
							t.ok(
								RoomShapes.isOpen(layout, x, z, HALF),
								tag .. " lane to " .. side .. " blocked"
							)
						end
					end
				end
			end
		end
	end)

	t.test("shaped rooms really are smaller, and each shape takes a different bite", function()
		local floor = { rooms = { { id = 1, x = 2, y = 2, doors = {}, kind = "battle" } } }
		local room = floor.rooms[1]
		local function openShare()
			local layout = RoomShapes.layout(floor, room, HALF)
			local open, total = 0, 0
			for x = -HALF + 0.5, HALF - 0.5, 1 do
				for z = -HALF + 0.5, HALF - 0.5, 1 do
					total += 1
					if RoomShapes.isOpen(layout, x, z, HALF) then
						open += 1
					end
				end
			end
			return open / total
		end
		room.shape = "square"
		t.eq(openShare(), 1)
		for _, shape in { "cut", "hall", "notch" } do
			room.shape = shape
			local share = openShare()
			t.ok(share < 0.95 and share > 0.4, shape .. " open share " .. share)
		end
		-- A notch fills only its own corner.
		room.shape = "notch"
		room.turn = 0 -- NE
		local layout = RoomShapes.layout(floor, room, HALF)
		t.ok(not RoomShapes.isOpen(layout, 18, -18, HALF), "NE corner filled")
		t.ok(RoomShapes.isOpen(layout, -18, 18, HALF), "SW corner open")
		t.ok(RoomShapes.isOpen(layout, 18, 18, HALF), "SE corner open")
	end)

	t.test("a hall runs the way its doors go, with stubs to side doors", function()
		local floor = {
			rooms = {
				{ id = 1, x = 2, y = 2, doors = { 2, 3, 4 }, kind = "battle", shape = "hall", turn = 0 },
				{ id = 2, x = 2, y = 1, doors = { 1 }, kind = "battle" },
				{ id = 3, x = 2, y = 3, doors = { 1 }, kind = "battle" },
				{ id = 4, x = 3, y = 2, doors = { 1 }, kind = "battle" },
			},
		}
		local layout = RoomShapes.layout(floor, floor.rooms[1], HALF)
		t.ok(RoomShapes.isOpen(layout, 0, -20, HALF), "north end open")
		t.ok(not RoomShapes.isOpen(layout, -18, 0, HALF), "west side filled (no door)")
		t.ok(RoomShapes.isOpen(layout, 20, 0, HALF), "stub out to the east door")
		t.ok(not RoomShapes.isOpen(layout, 18, 15, HALF), "east side filled away from the stub")
	end)

	t.test("builder: double rooms have no wall between, filler is solid wall", function()
		for _, f in floors(30) do
			local specs = UndersideBuilder.build(f.floor, ORIGIN, f.world)
			for _, room in f.floor.rooms do
				local c = UndersideBuilder.roomCenter(room, ORIGIN)
				for _, id in room.open do
					local o = UndersideBuilder.roomCenter(f.floor.rooms[id], ORIGIN)
					-- Every point on the shared edge, at waist height, is clear.
					local ex, ez = (c[1] + o[1]) / 2, (c[3] + o[3]) / 2
					for step = -HALF + 2, HALF - 2, 2 do
						local p = if c[1] == o[1]
							then { ex + step, c[2] + 3, ez }
							else { ex, c[2] + 3, ez + step }
						for _, s in specs do
							if s.kind == "wall" and not s.rot then
								t.ok(not UndersideBuilder.contains(s, p), "wall in a double room's middle")
							end
						end
					end
				end
				local layout = RoomShapes.layout(f.floor, room, HALF)
				local walls = 0
				for _, s in specs do
					if
						s.room == room.id
						and s.kind == "wall"
						and (s.name:sub(1, 6) == "Filler" or s.name:sub(1, 6) == "Corner")
					then
						walls += 1
						t.eq(s.size[2], UndersideBuilder.WALL_HEIGHT, "filler is full height")
					end
				end
				t.eq(walls, #layout.blocks + #layout.cuts, "one part per filler block and cut")
			end
		end
	end)

	t.test("decor never pokes into filler, and double rooms lose the wall kits on the open side", function()
		for _, f in floors(20) do
			local specs = UndersideDecor.build(f.floor, ORIGIN, Dressing[f.world], Kits)
			for _, room in f.floor.rooms do
				local c = UndersideBuilder.roomCenter(room, ORIGIN)
				local layout = RoomShapes.layout(f.floor, room, HALF)
				for _, spec in specs do
					local b = Decor.bounds(spec)
					local dx, dz = b.pos[1] - c[1], b.pos[3] - c[3]
					if math.abs(dx) <= HALF and math.abs(dz) <= HALF then
						local box = {
							x0 = dx - b.size[1] / 2,
							x1 = dx + b.size[1] / 2,
							z0 = dz - b.size[3] / 2,
							z1 = dz + b.size[3] / 2,
						}
						t.ok(
							RoomShapes.boxClear(layout, box, HALF),
							spec.name .. " pokes into " .. room.shape
						)
					end
				end
				if #room.open > 0 then
					local open = layout.open
					t.ok(next(open) ~= nil, "double room knows its open side")
					t.eq(
						#UndersideDecor.placements(room, 0, 0, Dressing[f.world], open),
						7,
						"one wall kit dropped"
					)
				end
			end
		end
	end)

	t.test("enemies roam inside the open middle of shaped rooms", function()
		t.eq(RoomShapes.roam({ shape = "square" }, 16), 16)
		t.eq(RoomShapes.roam({}, 16), 16)
		t.ok(RoomShapes.roam({ shape = "hall" }, 16) <= RoomShapes.OPEN - 2)
		t.ok(RoomShapes.roam({ shape = "cut" }, 19) <= RoomShapes.OPEN - 2)
	end)

	t.test("the boss floor still builds (its rooms have no shapes)", function()
		local run = Underside.new(9, 1, Enemies, FloorPieces.World1)
		for _ = 1, 3 do
			Underside.climb(run, Enemies)
		end
		t.ok(Underside.isBossFloor(run), "on the boss floor")
		local specs = UndersideBuilder.build(run.floor, ORIGIN, 1)
		t.ok(#specs > 0)
		for _, s in specs do
			t.ok(s.name:sub(1, 6) ~= "Filler" and s.name:sub(1, 6) ~= "Corner", "boss floor stays square")
		end
	end)
end
