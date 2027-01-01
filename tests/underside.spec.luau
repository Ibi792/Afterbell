local Underside = require("../src/shared/Logic/Underside")
local UndersideBuilder = require("../src/shared/Logic/UndersideBuilder")
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Encounters = require("../src/shared/Logic/Encounters")
local Enemies = require("../src/shared/Data/Enemies")
local Echoes = require("../src/shared/Data/Echoes")
local FloorPieces = require("../src/shared/Data/FloorPieces")
local Items = require("../src/shared/Data/Items")

local PIECES = FloorPieces.World1

local function itemIds()
	local ids = {}
	for id in Items do
		table.insert(ids, id)
	end
	return ids
end

local function lowRng(min, _max)
	return min
end

return function(t)
	t.test("a new run starts on floor 1 with one enemy group per battle room", function()
		for seed = 1, 50 do
			local run = Underside.new(seed, 1, Enemies, PIECES)
			t.eq(run.floorNumber, 1)
			t.ok(not Underside.isBossFloor(run))
			local battleRooms = 0
			for _, room in run.floor.rooms do
				if room.kind == "battle" then
					battleRooms += 1
				end
			end
			local groups = Underside.livingGroups(run)
			t.eq(#groups, battleRooms, "seed " .. seed)
			for _, g in groups do
				t.eq(run.floor.rooms[g.room].kind, "battle")
				t.eq(#g.enemies, 1, "solo floor 1 groups are single enemies")
				for _, e in g.enemies do
					t.ok(Enemies[e] ~= nil and not Enemies[e].boss, "normal world 1 enemy")
				end
			end
		end
	end)

	t.test("same seed, same run", function()
		local a, b = Underside.new(9, 1, Enemies, PIECES), Underside.new(9, 1, Enemies, PIECES)
		for _, id in a.groupOrder do
			t.eq(table.concat(a.groups[id].enemies, ","), table.concat(b.groups[id].enemies, ","))
		end
	end)

	t.test("stairs: 3 floors with bigger groups, then the boss floor, then no more stairs", function()
		local run = Underside.new(3, 1, Enemies, PIECES, 3)
		t.ok(Underside.climb(run, Enemies))
		t.eq(run.floorNumber, 2)
		t.eq(Underside.floorLabel(run), "Floor 2 of 3")
		for _, g in Underside.livingGroups(run) do
			t.eq(#g.enemies, 2)
		end
		t.ok(Underside.climb(run, Enemies))
		for _, g in Underside.livingGroups(run) do
			t.ok(#g.enemies >= 2 and #g.enemies <= 3)
		end
		t.ok(Underside.climb(run, Enemies))
		t.ok(Underside.isBossFloor(run))
		t.eq(Underside.floorLabel(run), "Top floor")
		t.eq(#run.floor.rooms, 3)
		t.eq(run.floor.rooms[2].kind, "safe")
		t.eq(run.floor.rooms[3].kind, "boss")
		local groups = Underside.livingGroups(run)
		t.eq(#groups, 1)
		t.ok(groups[1].boss)
		t.eq(groups[1].enemies[1], Encounters.boss(Enemies, 1))
		t.eq(groups[1].room, 3)
		t.ok(not Underside.climb(run, Enemies), "no stairs past the boss")
	end)

	t.test("beating the boss clears the run; other wins don't", function()
		local run = Underside.new(4, 1, Enemies, PIECES)
		Underside.defeat(run, run.groupOrder[1])
		t.eq(run.result, nil)
		t.eq(#Underside.livingGroups(run), #run.groupOrder - 1)
		for _ = 1, 3 do
			Underside.climb(run, Enemies)
		end
		Underside.defeat(run, "boss")
		t.eq(run.result, "cleared")
		Underside.finish(run, "left")
		t.eq(run.result, "cleared", "finish doesn't overwrite a result")
	end)

	t.test("HP and SP carry between fights; knocked out comes back at 1; resting refills", function()
		local run = Underside.new(5, 1, Enemies, PIECES)
		local hp, sp = Underside.startingStats(run, "p1", 110, 28)
		t.eq(hp, 110)
		t.eq(sp, 28)
		Underside.storeStats(run, {
			{ id = "p1", hp = 47, sp = 9, maxHp = 110, maxSp = 28 },
			{ id = "Juno", hp = 0, sp = 3, maxHp = 110, maxSp = 28 },
			{ id = "Theo", hp = 100, sp = 27, maxHp = 110, maxSp = 28 },
		})
		hp, sp = Underside.startingStats(run, "p1", 110, 28)
		t.eq(hp, 47 + 27, "a quarter of max HP back after the win")
		t.eq(sp, 9 + 4, "and a bit of SP")
		t.eq((Underside.startingStats(run, "Juno", 110, 28)), 27, "knocked out gets back up")
		t.eq((Underside.startingStats(run, "Theo", 110, 28)), 110, "capped at max")
		t.ok(Underside.rest(run))
		t.ok(not Underside.rest(run), "once per floor")
		t.eq((Underside.startingStats(run, "p1", 110, 28)), 110)
		Underside.climb(run, Enemies)
		t.ok(Underside.rest(run), "a new floor has a fresh safe room")
	end)

	t.test("Tired fighters start at 80% HP until they rest", function()
		local run = Underside.new(5, 1, Enemies, PIECES)
		Underside.setTired(run, "p1")
		local hp, sp = Underside.startingStats(run, "p1", 110, 28)
		t.eq(hp, 88)
		t.eq(sp, 28, "SP is untouched")
		t.eq((Underside.startingStats(run, "Juno", 110, 28)), 110, "only the tired one")
		Underside.climb(run, Enemies)
		t.eq((Underside.startingStats(run, "p1", 110, 28)), 88, "stairs don't fix it")
		Underside.rest(run)
		t.eq((Underside.startingStats(run, "p1", 110, 28)), 110, "resting does")
	end)

	t.test("small parties get small groups and a smaller boss", function()
		local solo = Underside.new(11, 1, Enemies, PIECES, 1)
		local trio = Underside.new(11, 1, Enemies, PIECES, 3)
		for _ = 1, 3 do
			Underside.climb(solo, Enemies)
			Underside.climb(trio, Enemies)
		end
		local boss = solo.groups.boss
		local base = Enemies[boss.enemies[1]].hp
		t.eq(Underside.enemyHp(solo, boss, base), math.floor(base * 0.6 + 0.5))
		t.eq(Underside.enemyHp(trio, trio.groups.boss, base), base)
		for seed = 1, 30 do
			local run = Underside.new(seed, 1, Enemies, PIECES, 1)
			Underside.climb(run, Enemies)
			Underside.climb(run, Enemies)
			for _, g in Underside.livingGroups(run) do
				t.ok(#g.enemies <= 2, "solo floor 3 groups are 1 or 2")
				t.eq(Underside.enemyHp(run, g, 40), 40, "normal enemies keep their HP")
			end
		end
	end)

	t.test("treasure opens once per floor and gives a real item", function()
		local run = Underside.new(6, 1, Enemies, PIECES)
		local item = Underside.openTreasure(run, itemIds())
		t.ok(item ~= nil and Items[item] ~= nil)
		t.eq(Underside.openTreasure(run, itemIds()), nil)
		Underside.climb(run, Enemies)
		t.ok(Underside.openTreasure(run, itemIds()) ~= nil)
	end)

	t.test("contact: an enemy behind you gets the jump, otherwise it's a normal fight", function()
		t.eq(Underside.contact(0, -1, 0, 5), "enemy", "straight behind")
		t.eq(Underside.contact(0, -1, 3, 3), "enemy", "behind and to the side")
		t.eq(Underside.contact(0, -1, 0, -5), "normal", "in front")
		t.eq(Underside.contact(0, -1, 5, 0), "normal", "right beside you")
		t.eq(Underside.contact(0, 0, 1, 1), "normal", "no facing")
	end)

	t.test("builder: one floor per room, door gaps open, other shared edges walled", function()
		local origin = { 3000, 200, 0 }
		for seed = 1, 50 do
			local run = Underside.new(seed, 1, Enemies, PIECES)
			for _ = 1, 4 do
				local floor = run.floor
				local specs = UndersideBuilder.build(floor, origin)
				local floors = 0
				for _, s in specs do
					if s.kind == "floor" then
						floors += 1
						t.ok(
							math.abs(s.pos[2] + s.size[2] / 2 - origin[2]) < 1e-6,
							"floor top at origin height"
						)
					end
				end
				t.eq(floors, #floor.rooms)
				local function wallAt(p)
					for _, s in specs do
						if s.kind == "wall" and UndersideBuilder.contains(s, p) then
							return true
						end
					end
					return false
				end
				local half = UndersideBuilder.ROOM / 2
				for _, room in floor.rooms do
					local c = UndersideBuilder.roomCenter(room, origin)
					local sides = {
						{ dx = 1, dy = 0, p = { c[1] + half, c[2] + 3, c[3] } },
						{ dx = -1, dy = 0, p = { c[1] - half, c[2] + 3, c[3] } },
						{ dx = 0, dy = 1, p = { c[1], c[2] + 3, c[3] + half } },
						{ dx = 0, dy = -1, p = { c[1], c[2] + 3, c[3] - half } },
					}
					for _, side in sides do
						local other
						for _, r in floor.rooms do
							if r.x == room.x + side.dx and r.y == room.y + side.dy then
								other = r
							end
						end
						local door = other ~= nil and table.find(room.doors, other.id) ~= nil
						t.eq(
							wallAt(side.p),
							not door,
							string.format("seed %d room %d side %d,%d", seed, room.id, side.dx, side.dy)
						)
					end
				end
				Underside.climb(run, Enemies)
			end
		end
	end)

	t.test("ambush by the party: enemies sit out round 1 only", function()
		local you = BattleResolver.partyMember("p1", "You", Echoes.Vandal, 1)
		local s = BattleResolver.new({ you }, { BattleResolver.enemy("e1", Enemies.SkipTrack) })
		s.fighters.e1.hp, s.fighters.e1.maxHp = 999, 999
		local events = BattleResolver.ambush(s, "party", lowRng)
		t.eq(events[1].kind, "ambush")
		t.eq(events[1].effect, "party")
		BattleResolver.submit(s, "p1", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		for _, e in events do
			t.ok(e.actor ~= "e1" or e.kind == "guard", "e1 sat out round 1")
		end
		BattleResolver.submit(s, "p1", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		local acted = false
		for _, e in events do
			if e.kind == "hit" and e.actor == "e1" then
				acted = true
			end
		end
		t.ok(acted, "e1 is back in round 2")
	end)

	t.test("ambush by the enemies: each gets one free move before you pick", function()
		local you = BattleResolver.partyMember("p1", "You", Echoes.Tardy, 1)
		local s = BattleResolver.new({ you }, {
			BattleResolver.enemy("e1", Enemies.PartyPopper),
			BattleResolver.enemy("e2", Enemies.Wallflower),
		})
		local events = BattleResolver.ambush(s, "enemy", lowRng)
		t.eq(events[1].effect, "enemy")
		local hits = 0
		for _, e in events do
			if e.kind == "hit" then
				hits += 1
			end
		end
		t.ok(hits >= 2, "both enemies hit")
		t.ok(s.fighters.p1.hp < s.fighters.p1.maxHp)
		t.eq(s.phase, "choosing")
		t.eq(s.round, 1)
		t.ok(not s.fighters.e1.acted and not s.fighters.e2.acted, "acted resets for round 1")
	end)
	t.test("worlds open one boss at a time", function()
		local Worlds = require("../src/shared/Data/Worlds")
		local none = function()
			return false
		end
		local w1 = function(w)
			return w == 1
		end
		t.eq(#Underside.openWorlds(Worlds, none), 1)
		t.eq(Underside.openWorlds(Worlds, w1)[2], 2)
		t.ok(not Underside.isOpen(Worlds, none, 2), "world 2 locked")
		t.ok(Underside.isOpen(Worlds, w1, 2), "world 2 open after the world 1 boss")
		t.ok(not Underside.isOpen(Worlds, w1, 3), "no world 3")
		t.ok(not Underside.isOpen(Worlds, w1, "2"), "junk from a client")
	end)

	t.test("the Silent City waits for Office Hours and Saturday night", function()
		local Worlds = require("../src/shared/Data/Worlds")
		local Story = require("../src/shared/Logic/Story")
		t.eq(Worlds[8].needs, Story.SATURDAY, "world 8 needs Saturday night")
		local all = function()
			return true
		end
		local upTo7 = function(w)
			return w <= 7
		end
		local saturday = function(beat)
			return beat == Story.SATURDAY
		end
		local nothing = function()
			return false
		end
		t.eq(#Underside.openWorlds(Worlds, upTo7), 7, "no story seen: stops at 7")
		t.eq(#Underside.openWorlds(Worlds, upTo7, nothing), 7, "Saturday not seen yet")
		t.ok(not Underside.isOpen(Worlds, upTo7, 8, nothing), "world 8 locked before Saturday")
		t.ok(Underside.isOpen(Worlds, upTo7, 8, saturday), "world 8 open after Saturday")
		t.ok(not Underside.isOpen(Worlds, upTo7, 8, nil), "no story info means locked")
		t.ok(not Underside.isOpen(Worlds, function(w)
			return w <= 6
		end, 8, saturday), "Saturday alone isn't enough: Office Hours has to fall too")
		t.eq(#Underside.openWorlds(Worlds, all, saturday), #Worlds, "everything open at the end")
		for i, w in Worlds do
			if i < 8 then
				t.eq(w.needs, nil, w.name .. " opens by bosses alone")
			end
		end
	end)

	t.test("every world has enemies, a boss and real floor pieces", function()
		local Worlds = require("../src/shared/Data/Worlds")
		local Enemies = require("../src/shared/Data/Enemies")
		local FloorPieces = require("../src/shared/Data/FloorPieces")
		local Encounters = require("../src/shared/Logic/Encounters")
		for i, w in Worlds do
			t.eq(w.id, i, "worlds are in order")
			t.ok(#Encounters.pool(Enemies, w.id) >= 3, w.name .. " has enemies")
			t.ok(Encounters.boss(Enemies, w.id) ~= nil, w.name .. " has a boss")
			t.ok(FloorPieces[w.pieces] ~= nil, w.name .. " pieces")
		end
	end)

	t.test("a world 2 run only meets world 2 enemies", function()
		local Enemies = require("../src/shared/Data/Enemies")
		local FloorPieces = require("../src/shared/Data/FloorPieces")
		local met = 0
		for seed = 1, 20 do
			local run = Underside.new(seed, 2, Enemies, FloorPieces.World1, 1)
			for _, group in run.groups do
				for _, id in group.enemies do
					t.eq(Enemies[id].world, 2, "seed " .. seed .. " met " .. id)
					met += 1
				end
			end
		end
		t.ok(met > 0, "met some enemies")
	end)
	t.test("each world builds in its own colors", function()
		local FloorPieces = require("../src/shared/Data/FloorPieces")
		local Enemies = require("../src/shared/Data/Enemies")
		local Worlds = require("../src/shared/Data/Worlds")
		local run1 = Underside.new(5, 1, Enemies, FloorPieces.World1, 1)
		local run2 = Underside.new(5, 2, Enemies, FloorPieces.World2, 1)
		local w1 = UndersideBuilder.build(run1.floor, { 0, 0, 0 }, 1)
		local w2 = UndersideBuilder.build(run2.floor, { 0, 0, 0 }, 2)
		local function wallColor(specs)
			for _, sp in specs do
				if sp.kind == "wall" then
					return table.concat(sp.color, ",")
				end
			end
			return ""
		end
		t.ok(wallColor(w1) ~= wallColor(w2), "different walls")
		t.eq(
			wallColor(UndersideBuilder.build(run1.floor, { 0, 0, 0 })),
			wallColor(w1),
			"world 1 is the default"
		)
		for _, w in Worlds do
			t.ok(UndersideBuilder.Palettes[w.id] ~= nil, w.name .. " has a palette")
			local pal = UndersideBuilder.Palettes[w.id]
			for _, kind in { "start", "battle", "treasure", "safe", "stairs", "boss" } do
				t.ok(pal.floor[kind] ~= nil, w.name .. " " .. kind .. " color")
			end
		end
	end)

	t.test("world 2 rooms come from world 2 pieces", function()
		local FloorPieces = require("../src/shared/Data/FloorPieces")
		local Enemies = require("../src/shared/Data/Enemies")
		for _, kind in { "start", "battle", "treasure", "safe", "stairs", "boss" } do
			t.ok(#(FloorPieces.World2[kind] or {}) > 0, "World2 has " .. kind .. " pieces")
		end
		local run = Underside.new(9, 2, Enemies, FloorPieces.World2, 1)
		for _, room in run.floor.rooms do
			t.ok(table.find(FloorPieces.World2[room.kind], room.piece) ~= nil, room.piece)
		end
	end)

	t.test("every floor of a run uses its own world's rooms, all the way to the boss", function()
		local Worlds = require("../src/shared/Data/Worlds")
		for _, w in Worlds do
			local pieces = FloorPieces[w.pieces]
			local run = Underside.new(12, w.id, Enemies, pieces, 1)
			repeat
				for _, room in run.floor.rooms do
					t.ok(
						table.find(pieces[room.kind], room.piece) ~= nil,
						string.format("world %d floor %d has a %s", w.id, run.floorNumber, room.piece)
					)
				end
			until not Underside.climb(run, Enemies)
			t.ok(Underside.isBossFloor(run), "made it to the top")
		end
	end)

	t.test("each world's cleared text names its own boss", function()
		local Worlds = require("../src/shared/Data/Worlds")
		for i, w in Worlds do
			t.eq(w.id, i, "worlds are looked up by id")
			local boss = Enemies[Encounters.boss(Enemies, w.id) :: string]
			t.ok(string.find(w.clearedText, boss.name, 1, true) ~= nil, w.name)
		end
	end)
end
