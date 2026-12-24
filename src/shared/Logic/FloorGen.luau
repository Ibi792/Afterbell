--!strict
-- Builds an Underside floor layout from a seed. Pure logic: no Roblox APIs, same seed = same floor.
--
-- How a floor is made:
--   1. Rooms sit on a small grid. The start room goes in the middle.
--   2. Grow: pick a random room already placed and a random direction. If that cell is free,
--      put a new room there with a door back. Repeat until there are enough rooms.
--      Every new room hangs off an old one, so every room is reachable from the start.
--   3. A few extra doors between rooms that touch but aren't linked yet, so it isn't all dead ends.
--   4. Kinds: stairs = the room farthest from the start. One safe room a couple of rooms in,
--      one treasure room, the rest are battle rooms.
--   5. Each room gets a piece (a greybox room name from Data/FloorPieces), shuffled per kind.
--   6. Each room gets a shape (Logic/RoomShapes: square, cut corners, a hall, an L, and sometimes one double
--      room). Shapes use their own rng, so adding them didn't change any floor's rooms, doors or kinds.

-- selene: allow(incorrect_standard_library_use)
local RoomShapes = if script then require(script.Parent.RoomShapes) else require("./RoomShapes")

local FloorGen = {}

FloorGen.DEFAULT_ROOMS = 9
FloorGen.DEFAULT_GRID = 5 -- 5 x 5 cells
FloorGen.LOOP_CHANCE = 20 -- percent chance each extra door between touching rooms gets added

export type Kind = "start" | "battle" | "treasure" | "safe" | "stairs" | "boss" -- boss: Underside's top floor only

export type Room = {
	id: number,
	x: number, -- grid column, 1 to grid
	y: number, -- grid row, 1 to grid
	kind: Kind,
	piece: string,
	doors: { number }, -- ids of linked rooms, sorted
	depth: number, -- fewest doors from the start room
	shape: RoomShapes.Shape?, -- missing = square
	turn: number?, -- which way the shape faces (RoomShapes)
	open: { number }?, -- linked rooms with no wall at all between (a double room)
}

export type Floor = {
	seed: number,
	grid: number,
	rooms: { Room }, -- index = room id
	start: number,
	stairs: number,
	safe: number,
}

export type Options = {
	rooms: number?,
	grid: number?,
}

-- Park-Miller RNG. Small enough to stay exact in Luau numbers, so every machine gets the same floor.
local function makeRng(seed: number): (min: number, max: number) -> number
	local s = (math.floor(math.abs(seed)) % 2147483646) + 1
	return function(min: number, max: number): number
		s = (s * 48271) % 2147483647
		return min + s % (max - min + 1)
	end
end

-- The same RNG, for other modules that need repeatable rolls from a seed.
FloorGen.rng = makeRng

local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local function key(x: number, y: number): number
	return y * 1000 + x
end

local function link(a: Room, b: Room)
	if not table.find(a.doors, b.id) then
		table.insert(a.doors, b.id)
		table.insert(b.doors, a.id)
	end
end

-- Fewest doors from `from` to every room (breadth-first). Unreachable rooms are left out.
function FloorGen.distances(floor: Floor, from: number?): { [number]: number }
	local origin = from or floor.start
	local dist = { [origin] = 0 }
	local queue = { origin }
	local head = 1
	while head <= #queue do
		local id = queue[head]
		head += 1
		for _, next in floor.rooms[id].doors do
			if dist[next] == nil then
				dist[next] = dist[id] + 1
				table.insert(queue, next)
			end
		end
	end
	return dist
end

local function shuffled<T>(list: { T }, rng: (number, number) -> number): { T }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = rng(1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

function FloorGen.generate(seed: number, pieces: { [string]: { string } }, options: Options?): Floor
	local opts = options or {}
	local count = opts.rooms or FloorGen.DEFAULT_ROOMS
	local grid = opts.grid or FloorGen.DEFAULT_GRID
	assert(count >= 4, "A floor needs at least 4 rooms (start, safe, treasure, stairs)")
	assert(count <= grid * grid, "Too many rooms for the grid")
	for _, kind in { "start", "battle", "treasure", "safe", "stairs" } do
		assert(pieces[kind] and #pieces[kind] > 0, "No room pieces for " .. kind)
	end
	local rng = makeRng(seed)

	-- 1 and 2: grow a tree of rooms from the middle.
	local rooms: { Room } = {}
	local byCell: { [number]: Room } = {}
	local function place(x: number, y: number): Room
		local room: Room = {
			id = #rooms + 1,
			x = x,
			y = y,
			kind = "battle",
			piece = "",
			doors = {},
			depth = 0,
		}
		table.insert(rooms, room)
		byCell[key(x, y)] = room
		return room
	end
	local mid = math.ceil(grid / 2)
	place(mid, mid)
	local tries = 0
	while #rooms < count do
		tries += 1
		assert(tries < 100000, "FloorGen got stuck")
		local from = rooms[rng(1, #rooms)]
		local dir = DIRS[rng(1, 4)]
		local x, y = from.x + dir[1], from.y + dir[2]
		if x >= 1 and x <= grid and y >= 1 and y <= grid and byCell[key(x, y)] == nil then
			link(from, place(x, y))
		end
	end

	-- 3: a few loops between touching rooms.
	for _, room in rooms do
		for _, dir in { DIRS[1], DIRS[3] } do -- right and down, so each pair is looked at once
			local other = byCell[key(room.x + dir[1], room.y + dir[2])]
			if other and not table.find(room.doors, other.id) and rng(1, 100) <= FloorGen.LOOP_CHANCE then
				link(room, other)
			end
		end
	end
	for _, room in rooms do
		table.sort(room.doors)
	end

	local floor: Floor = { seed = seed, grid = grid, rooms = rooms, start = 1, stairs = 1, safe = 1 }

	-- 4: kinds, by distance from the start.
	local dist = FloorGen.distances(floor)
	for _, room in rooms do
		room.depth = dist[room.id]
	end
	rooms[1].kind = "start"
	local stairs = rooms[1]
	for _, room in rooms do
		if room.depth > stairs.depth then -- ties keep the lower id, so it's stable
			stairs = room
		end
	end
	stairs.kind = "stairs"
	floor.stairs = stairs.id

	-- Safe room: somewhere past the start, never the stairs. Prefer 2+ doors in.
	local function pick(minDepth: number): Room?
		local choices = {}
		for _, room in rooms do
			if room.kind == "battle" and room.depth >= minDepth then
				table.insert(choices, room)
			end
		end
		return if #choices > 0 then choices[rng(1, #choices)] else nil
	end
	local safe = (pick(2) or pick(1)) :: Room
	safe.kind = "safe"
	floor.safe = safe.id
	local treasure = (pick(1)) :: Room
	treasure.kind = "treasure"

	-- 5: deal out the pieces, reshuffling a kind's deck when it runs out.
	local decks: { [string]: { string } } = {}
	for _, room in rooms do
		local deck = decks[room.kind]
		if deck == nil or #deck == 0 then
			deck = shuffled(pieces[room.kind], rng)
			decks[room.kind] = deck
		end
		room.piece = table.remove(deck) :: string
	end

	-- 6: shapes, from a second rng so steps 1 to 5 roll exactly as before.
	RoomShapes.assign(floor, makeRng(seed + 7919))

	return floor
end

return FloorGen
