--!strict
-- One night's trip into the Underside: which floor you're on, where the enemies wait, and the party's
-- HP and SP between fights. Pure logic: UndersideService moves players and parts around, this decides.
--
-- How a run goes:
--   1. new() builds floor 1 with FloorGen. Every battle room gets one enemy group (1 to 3 enemies,
--      more on higher floors). You see them wander and bump into them to fight.
--   2. HP and SP carry over between fights. After a win everyone catches their breath (a bit of HP and SP
--      back, knocked-out fighters too).
--   3. Each floor has a safe room (rest once: everyone back to full) and a treasure room (one item).
--   4. Stairs go up. After floor FLOORS comes the boss floor: start, a safe room, then the boss.
--   5. Beat the boss: "cleared". Lose a fight: "fainted". Leave on your own: "left".
-- Who got the jump on whom: contact() says if an enemy caught you from behind.

-- selene: allow(incorrect_standard_library_use)
local FloorGen = if script then require(script.Parent.FloorGen) else require("./FloorGen")
-- selene: allow(incorrect_standard_library_use)
local Encounters = if script then require(script.Parent.Encounters) else require("./Encounters")

local Underside = {}

Underside.FLOORS = 3 -- normal floors before the boss floor
-- Enemies per group on floors 1, 2, 3 as { min, max }, by party size (fighters, counting classmates).
-- Day 1 is always solo, so a solo run gets small groups.
Underside.GROUP_SIZES = {
	[1] = { { 1, 1 }, { 1, 2 }, { 1, 2 } },
	[2] = { { 1, 2 }, { 1, 2 }, { 2, 2 } },
	[3] = { { 1, 2 }, { 2, 2 }, { 2, 3 } },
}
Underside.BOSS_HP_SHARE = { 0.6, 0.8, 1 } -- boss HP x this, by party size (3 or more = full)
Underside.REVIVE_HP = 1 -- knocked-out fighters get back up with at least this much after a win
Underside.BREATHER_HP = 0.25 -- after a win everyone catches their breath: this share of max HP back
Underside.BREATHER_SP = 0.15 -- and this share of max SP
Underside.TIRED_HP = 0.8 -- a Tired player starts the run at this share of max HP, until they rest
Underside.BEHIND_DOT = -0.3 -- an enemy is "behind" you when it's this far past your shoulder

export type Group = {
	id: string,
	room: number, -- FloorGen room id
	enemies: { string }, -- Data/Enemies ids
	boss: boolean,
	defeated: boolean,
}

export type Carry = { hp: number, sp: number }

export type Result = "cleared" | "fainted" | "left"

export type Run = {
	world: number,
	seed: number,
	floorNumber: number, -- 1 to FLOORS, then FLOORS + 1 is the boss floor
	partySize: number, -- fighters on your side (you, crewmates, classmates)
	pieces: { [string]: { string } }, -- this world's room pieces, used for every floor of the run
	floor: FloorGen.Floor,
	groups: { [string]: Group },
	groupOrder: { string }, -- group ids in room order, so loops over groups are stable
	rested: boolean, -- used this floor's safe room
	treasureTaken: boolean, -- opened this floor's treasure
	carry: { [string]: Carry }, -- fighter id -> HP and SP between fights. Missing = full.
	tired: { [string]: boolean }, -- fighter ids that came in Tired and haven't rested yet
	result: Result?,
}

local function floorSeed(run: Run, salt: number): number
	return run.seed * 31 + run.floorNumber * 1009 + salt
end

-- The boss floor: three rooms in a row. Start, a safe room to rest in, then the boss.
local function bossFloor(seed: number, pieces: { [string]: { string } }): FloorGen.Floor
	local function room(id: number, x: number, kind: FloorGen.Kind, doors: { number }): FloorGen.Room
		local list = pieces[kind]
		assert(list and #list > 0, "No room pieces for " .. kind)
		return { id = id, x = x, y = 1, kind = kind, piece = list[1], doors = doors, depth = id - 1 }
	end
	return {
		seed = seed,
		grid = 3,
		rooms = {
			room(1, 1, "start", { 2 }),
			room(2, 2, "safe", { 1, 3 }),
			room(3, 3, "boss", { 2 }),
		},
		start = 1,
		stairs = 3, -- no stairs up here; this points at the boss room
		safe = 2,
	}
end

function Underside.isBossFloor(run: Run): boolean
	return run.floorNumber > Underside.FLOORS
end

local function fillFloor(run: Run, enemies: { [string]: any })
	local pieces = run.pieces
	run.groups = {}
	run.groupOrder = {}
	run.rested = false
	run.treasureTaken = false
	if Underside.isBossFloor(run) then
		run.floor = bossFloor(floorSeed(run, 0), pieces)
		local boss = Encounters.boss(enemies, run.world)
		assert(boss ~= nil, "World " .. run.world .. " has no boss")
		local id = "boss"
		run.groups[id] =
			{ id = id, room = run.floor.stairs, enemies = { boss }, boss = true, defeated = false }
		table.insert(run.groupOrder, id)
		return
	end
	run.floor = FloorGen.generate(floorSeed(run, 0), pieces)
	local rng = FloorGen.rng(floorSeed(run, 1))
	local bySize = Underside.GROUP_SIZES[math.clamp(run.partySize, 1, #Underside.GROUP_SIZES)]
	local size = bySize[math.min(run.floorNumber, #bySize)]
	for _, room in run.floor.rooms do
		if room.kind == "battle" then
			local id = string.format("f%dr%d", run.floorNumber, room.id)
			run.groups[id] = {
				id = id,
				room = room.id,
				enemies = Encounters.roll(enemies, run.world, rng(size[1], size[2]), rng),
				boss = false,
				defeated = false,
			}
			table.insert(run.groupOrder, id)
		end
	end
end

-- Which worlds you can go into: world 1 always, and each next world once the boss of the world before it
-- is beaten (`cleared(world)`). `worlds` is Data/Worlds, in order. A world with `needs` (a story beat id)
-- also waits for that beat: `seen(id)` says if it has happened (no `seen` means none have).
function Underside.openWorlds(
	worlds: { any },
	cleared: (number) -> boolean,
	seen: ((string) -> boolean)?
): { number }
	local out = {}
	for i, w in worlds do
		local storyOk = w.needs == nil or (seen ~= nil and seen(w.needs))
		if (i == 1 or cleared(worlds[i - 1].id)) and storyOk then
			table.insert(out, w.id)
		else
			break
		end
	end
	return out
end

-- Whether `world` is one of the open ones (the server checks a client's pick with this).
function Underside.isOpen(
	worlds: { any },
	cleared: (number) -> boolean,
	world: any,
	seen: ((string) -> boolean)?
): boolean
	return table.find(Underside.openWorlds(worlds, cleared, seen), world) ~= nil
end

function Underside.new(
	seed: number,
	world: number,
	enemies: { [string]: any },
	pieces: { [string]: { string } },
	partySize: number?
): Run
	local run: Run = {
		world = world,
		seed = math.floor(math.abs(seed)),
		floorNumber = 1,
		partySize = math.max(1, math.floor(partySize or 1)),
		pieces = pieces,
		floor = nil :: any, -- filled right below
		groups = {},
		groupOrder = {},
		rested = false,
		treasureTaken = false,
		carry = {},
		tired = {},
		result = nil,
	}
	fillFloor(run, enemies)
	return run
end

-- Takes the stairs, staying in the same world's rooms. Returns false on the boss floor (no stairs) or
-- once the run is over.
function Underside.climb(run: Run, enemies: { [string]: any }): boolean
	if run.result ~= nil or Underside.isBossFloor(run) then
		return false
	end
	run.floorNumber += 1
	fillFloor(run, enemies)
	return true
end

-- Groups still wandering this floor, in a stable order.
function Underside.livingGroups(run: Run): { Group }
	local out = {}
	for _, id in run.groupOrder do
		local g = run.groups[id]
		if not g.defeated then
			table.insert(out, g)
		end
	end
	return out
end

-- HP to give an enemy in this group: bosses scale with party size so a solo run can still win.
function Underside.enemyHp(run: Run, group: Group, baseHp: number): number
	if not group.boss then
		return baseHp
	end
	local share = Underside.BOSS_HP_SHARE[math.clamp(run.partySize, 1, #Underside.BOSS_HP_SHARE)]
	return math.max(1, math.floor(baseHp * share + 0.5))
end

-- A fight with this group was won. Beating the boss clears the run.
function Underside.defeat(run: Run, groupId: string)
	local g = run.groups[groupId]
	if g == nil or g.defeated then
		return
	end
	g.defeated = true
	if g.boss then
		run.result = "cleared"
	end
end

function Underside.finish(run: Run, result: Result)
	if run.result == nil then
		run.result = result
	end
end

-- Rest in the safe room: everyone back to full. Once per floor. Returns whether it worked.
function Underside.rest(run: Run): boolean
	if run.rested or run.result ~= nil then
		return false
	end
	run.rested = true
	run.carry = {}
	run.tired = {}
	return true
end

-- Open this floor's treasure. Returns the item id inside (from `itemIds`), or nil if it's already open.
function Underside.openTreasure(run: Run, itemIds: { string }): string?
	if run.treasureTaken or run.result ~= nil or #itemIds == 0 or Underside.isBossFloor(run) then
		return nil
	end
	run.treasureTaken = true
	local sorted = table.clone(itemIds)
	table.sort(sorted)
	local rng = FloorGen.rng(floorSeed(run, 2))
	return sorted[rng(1, #sorted)]
end

-- This fighter's player came in Tired (Logic/Calendar.isTired): TIRED_HP until a fight or a rest changes it.
function Underside.setTired(run: Run, fighterId: string)
	run.tired[fighterId] = true
end

-- HP and SP a fighter starts the next fight with, capped at their max. Full if nothing's stored
-- (or TIRED_HP of their HP if they came in Tired).
function Underside.startingStats(run: Run, fighterId: string, maxHp: number, maxSp: number): (number, number)
	local c = run.carry[fighterId]
	if c == nil then
		if run.tired[fighterId] then
			return math.max(Underside.REVIVE_HP, math.floor(maxHp * Underside.TIRED_HP + 0.5)), maxSp
		end
		return maxHp, maxSp
	end
	return math.clamp(c.hp, Underside.REVIVE_HP, maxHp), math.clamp(c.sp, 0, maxSp)
end

-- A story helper who patches the crew up after every won fight (Data/Worlds `helper`, Ms. Okafor in the
-- Silent City): this much more of max HP and SP on top of the breather.
Underside.HELPER_HP = 0.15
Underside.HELPER_SP = 0.15

-- After a won fight: remember everyone's HP and SP, plus the breather (and the helper's share if the world
-- has one). Knocked out gets back up.
function Underside.storeStats(
	run: Run,
	fighters: { { id: string, hp: number, sp: number, maxHp: number, maxSp: number } },
	helper: boolean?
)
	local hpShare = Underside.BREATHER_HP + (if helper then Underside.HELPER_HP else 0)
	local spShare = Underside.BREATHER_SP + (if helper then Underside.HELPER_SP else 0)
	for _, f in fighters do
		local hp = f.hp + math.floor(f.maxHp * hpShare)
		local sp = f.sp + math.floor(f.maxSp * spShare)
		run.carry[f.id] = {
			hp = math.clamp(hp, Underside.REVIVE_HP, f.maxHp),
			sp = math.clamp(sp, 0, f.maxSp),
		}
	end
end

-- An enemy touched you. If it came from behind (relative to where you're facing), it gets the jump.
-- look: the way the player faces (x, z). toEnemy: from the player to the enemy (x, z).
function Underside.contact(
	lookX: number,
	lookZ: number,
	toEnemyX: number,
	toEnemyZ: number
): "enemy" | "normal"
	local lookLen = math.sqrt(lookX * lookX + lookZ * lookZ)
	local toLen = math.sqrt(toEnemyX * toEnemyX + toEnemyZ * toEnemyZ)
	if lookLen < 1e-6 or toLen < 1e-6 then
		return "normal"
	end
	local dot = (lookX * toEnemyX + lookZ * toEnemyZ) / (lookLen * toLen)
	return if dot <= Underside.BEHIND_DOT then "enemy" else "normal"
end

-- "Floor 2 of 3", or "Top floor" on the boss floor.
function Underside.floorLabel(run: Run): string
	if Underside.isBossFloor(run) then
		return "Top floor"
	end
	return string.format("Floor %d of %d", run.floorNumber, Underside.FLOORS)
end

return Underside
