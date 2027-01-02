--!strict
-- Night runs into the Underside. The rules live in Logic/Underside (floors, groups, HP carry) and
-- Logic/UndersideBuilder (greybox rooms); this builds the parts, moves the enemies around, starts fights
-- and moves players in and out.
--
-- Flow: in the Evening the calendar HUD's "Into the Underside" button fires EnterUnderside. The host's
-- calendar marks tonight as used, the run is built far away from the hub and everyone is moved to the
-- start room. Bump into enemies to fight (tap Strike! first for a free turn, get caught from behind and
-- they get one). Rest in the safe room, open the gift, take the stairs (fatigue +1 per floor).
-- The run ends when you beat the boss, get knocked out, or tap Leave. Everyone goes back to where they
-- were in the hub, and the host's calendar moves on to the next Morning.
--
-- Story credit only goes to the host: their calendar, fatigue and item finds. Guests' days don't move.
--
-- Remotes:
--   EnterUnderside (client -> server)
--   LeaveUnderside (client -> server)
--   UndersideState (server -> client): { floor: string, host: boolean, notice: string? } or nil when out
--   RequestUnderside (client -> server): resend the state

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Underside = require(ReplicatedStorage.Shared.Logic.Underside)
local UndersideBuilder = require(ReplicatedStorage.Shared.Logic.UndersideBuilder)
local RoomShapes = require(ReplicatedStorage.Shared.Logic.RoomShapes)
local UndersideDecor = require(ReplicatedStorage.Shared.Logic.UndersideDecor)
local UndersideDressing = require(ReplicatedStorage.Shared.Data.UndersideDecor)
local Kits = require(ReplicatedStorage.Shared.Data.Kits)
local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local BattleSeats = require(ReplicatedStorage.Shared.Logic.BattleSeats)
local Inventory = require(ReplicatedStorage.Shared.Logic.Inventory)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local FloorPieces = require(ReplicatedStorage.Shared.Data.FloorPieces)
local Worlds = require(ReplicatedStorage.Shared.Data.Worlds)
local Story = require(ReplicatedStorage.Shared.Logic.Story)
local SideBondDefs = require(ReplicatedStorage.Shared.Data.SideBonds)
local FinaleVoices = require(ReplicatedStorage.Shared.Data.FinaleVoices)
local OwnedEchoes = require(ReplicatedStorage.Shared.Logic.OwnedEchoes)
local LevelService = require(script.Parent.LevelService)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local CalendarService = require(script.Parent.CalendarService)
local CombatService = require(script.Parent.CombatService)
local DialogueService = require(script.Parent.DialogueService)
local InventoryService = require(script.Parent.InventoryService)
local WorldBuilder = require(script.Parent.WorldBuilder)
local SideBondService = require(script.Parent.SideBondService)
local SaveService = require(script.Parent.SaveService)

local UndersideService = {}

local ORIGIN = Vector3.new(4000, 400, 0) -- far from the hub, up in the air
local SLOT_SPACING = 400 -- studs between runs side by side (a floor is at most 5 rooms = 220 studs)
local TICK = 0.1 -- seconds between enemy moves
local WANDER_SPEED = 5 -- studs per second
local CHASE_SPEED = 11 -- a bit slower than you run (16), so you can get away
local CHASE_RANGE = 28
local CONTACT_RANGE = 4.5
local STRIKE_RANGE = 10
local GRACE = 2.5 -- seconds after a fight before enemies can bump you again
local ENTER_COOLDOWN = 2

type Run = {
	slot: number,
	host: Player,
	members: { Player },
	run: Underside.Run,
	origin: Vector3,
	folder: Folder?,
	symbols: { [string]: { part: BasePart, target: Vector3 } },
	fighting: boolean,
	graceUntil: number,
	homes: { [Player]: CFrame },
	speeds: { [Player]: number },
	battle: CombatService.Battle?,
	over: boolean,
	ending: boolean, -- won the boss or lost: the run is about to end, nothing new can start
	loading: boolean, -- a floor is being built and everyone moved onto it: no fights, stairs or gifts yet
	respawns: { [Player]: RBXScriptConnection },
	climbs: number?, -- floors finished this run (Coach Dale's fatigue perk skips every other one)
}

local runs: { [number]: Run } = {}
local playerRun: { [Player]: Run } = {}
local stateRemote: RemoteEvent
local lastEnter: { [Player]: number } = {}
local rng = Random.new()

-- Other services can veto someone joining (CrewService adds guests through `crewFor`).
local crewFor: (host: Player) -> { Player } = function(_host: Player)
	return {}
end

function UndersideService.setCrewProvider(provider: (host: Player) -> { Player })
	crewFor = provider
end

function UndersideService.isInRun(player: Player): boolean
	return playerRun[player] ~= nil
end

local function root(player: Player): BasePart?
	local character = player.Character
	local r = character and character:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

local function humanoid(player: Player): Humanoid?
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

-- Not in the middle of something else (quiz, talking, Echo pick, a fight, another run).
function UndersideService.isFree(player: Player): boolean
	return playerRun[player] == nil
		and not CombatService.isInBattle(player)
		and player:GetAttribute("InQuiz") ~= true
		and player:GetAttribute("NeedsEcho") ~= true
		and not DialogueService.isTalking(player)
		and root(player) ~= nil
end

local function v3(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function roomCenter(r: Run, roomId: number): Vector3
	local room = r.run.floor.rooms[roomId]
	return v3(UndersideBuilder.roomCenter(room, { r.origin.X, r.origin.Y, r.origin.Z }))
end

-- `hostNote` is added to the notice for the host only (things that happen to their own story).
-- `sound` is a Data/Sounds name everyone in the run hears (stairs, rest, gift).
local function sendState(r: Run, notice: string?, hostNote: string?, sound: string?)
	for _, player in r.members do
		stateRemote:FireClient(player, {
			floor = Underside.floorLabel(r.run),
			host = player == r.host,
			notice = if hostNote and player == r.host then (notice or "") .. hostNote else notice,
			sound = sound,
		})
	end
end

-- Loading can take a moment, so `stillGoing` is checked after it: if they went home meanwhile, they stay there.
local function teleport(player: Player, pos: Vector3, stillGoing: () -> boolean)
	-- If streaming is on, load the area first so nobody drops through a floor that isn't there yet.
	pcall(function()
		player:RequestStreamAroundAsync(pos)
	end)
	local character = player.Character
	if character and stillGoing() then
		character:PivotTo(CFrame.new(pos + Vector3.new(0, 4, 0)))
	end
end

local function freeze(r: Run, on: boolean)
	for _, player in r.members do
		local h = humanoid(player)
		if h then
			if on then
				r.speeds[player] = r.speeds[player] or h.WalkSpeed
				h.WalkSpeed = 0
			else
				h.WalkSpeed = r.speeds[player] or 16
				r.speeds[player] = nil
			end
		end
	end
end

-- A random spot inside a room, away from the walls (and inside the open middle of a shaped room).
local function spotIn(r: Run, roomId: number): Vector3
	local c = roomCenter(r, roomId)
	local reach = RoomShapes.roam(r.run.floor.rooms[roomId], UndersideBuilder.ROOM / 2 - 6)
	return c + Vector3.new(rng:NextNumber(-reach, reach), 0, rng:NextNumber(-reach, reach))
end

local function prompt(parent: BasePart, action: string, object: string, range: number?): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = range or 10
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end

local function prop(parent: Instance, name: string, pos: Vector3, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = pos + Vector3.new(0, size.Y / 2, 0)
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

local endRun: (r: Run, result: Underside.Result) -> ()
local buildFloor: (r: Run) -> ()
local startFight: (r: Run, groupId: string, ambush: ("party" | "enemy")?) -> ()

local function member(r: Run, player: Player): boolean
	return table.find(r.members, player) ~= nil
end

local function busy(r: Run): boolean
	return r.fighting or r.over or r.ending or r.loading
end

-- A floor is done: the host gets more tired. Coach Dale's perk makes every other floor free.
-- Returns whether fatigue really went up (not with the perk, and not once it's at the most it can be).
local function addFatigue(r: Run, cal: Calendar.State): boolean
	r.climbs = (r.climbs or 0) + 1
	if SideBondService.hasPerk(r.host, "fatigueGuard") and (r.climbs :: number) % 2 == 1 then
		return false
	end
	local after = Calendar.clearFloor(cal)
	CalendarService.set(r.host, after)
	return after.fatigue > cal.fatigue
end

local function onStairs(r: Run, player: Player)
	if busy(r) or not member(r, player) then
		return
	end
	if not Underside.climb(r.run, Enemies) then
		return
	end
	local cal = CalendarService.get(r.host)
	local moreTired = cal ~= nil and addFatigue(r, cal)
	buildFloor(r)
	sendState(
		r,
		Underside.floorLabel(r.run) .. ".",
		if moreTired then " You feel a little more tired." else nil,
		"stairs"
	)
end

local function onRest(r: Run, player: Player)
	if busy(r) or not member(r, player) then
		return
	end
	if Underside.rest(r.run) then
		sendState(r, "Everyone takes a breather. HP and SP are full!", nil, "rest")
	else
		sendState(r, "You already rested on this floor.")
	end
end

local function onTreasure(r: Run, player: Player, box: BasePart)
	if busy(r) or not member(r, player) then
		return
	end
	-- Only snacks that fit, so a gift is never wasted. No room at all? It stays closed for later.
	local held = InventoryService.get(r.host)
	local ids = Inventory.fitting(held, Items)
	if #ids == 0 and not r.run.treasureTaken then
		-- Finds go in the host's bag, so say whose bag it is when a guest opens it.
		local whose = if player == r.host then "The bag" else r.host.DisplayName .. "'s bag"
		sendState(r, whose .. " is full, so the gift can wait. Use a snack in a fight, then come back.")
		return
	end
	local item = Underside.openTreasure(r.run, ids)
	if item == nil then
		return
	end
	box:Destroy()
	InventoryService.set(r.host, (Inventory.add(held, Items, item, 1)))
	sendState(r, "Found a " .. Items[item].name .. "!", nil, "gift")
end

-- The enemy symbol for a group: a bouncy ball with a name tag and a Strike! prompt.
local function makeSymbol(r: Run, group: Underside.Group)
	local folder = r.folder :: Folder
	local first = Enemies[group.enemies[1]]
	-- A Collector in the group: the ball goes flat grey and its tag says so (docs/STORY.md hint).
	local collector: any = nil
	for _, id in group.enemies do
		if Enemies[id] and Enemies[id].rare then
			collector = Enemies[id]
			first = collector
		end
	end
	local size = if group.boss then 9 else 4
	local start = if group.boss then roomCenter(r, group.room) else spotIn(r, group.room)
	local ball = Instance.new("Part")
	ball.Name = "Enemy_" .. group.id
	ball.Shape = Enum.PartType.Ball
	ball.Anchored = true
	ball.CanCollide = false
	ball.Size = Vector3.new(size, size, size)
	ball.Position = start + Vector3.new(0, size / 2, 0)
	ball.Color = if group.boss
		then Color3.fromRGB(230, 70, 140)
		elseif collector then Color3.fromRGB(150, 152, 158)
		else Color3.fromRGB(240, 120, 60)
	ball.Material = if collector then Enum.Material.SmoothPlastic else Enum.Material.Neon
	ball.Parent = folder
	local tag = if #group.enemies > 1
		then string.format("%s +%d", first.name, #group.enemies - 1)
		else first.name
	-- Borrow a sign's name tag and hang it on the ball itself, so it follows the ball around.
	local sign = WorldBuilder.makeSign(folder, "Tag", tag, ball.Position, false)
	local gui = sign:FindFirstChildOfClass("BillboardGui")
	if gui then
		gui.StudsOffset = Vector3.new(0, size / 2 + 2, 0)
		gui.Parent = ball
	end
	sign:Destroy()
	local strike = prompt(ball, "Strike!", first.name, STRIKE_RANGE)
	strike.Triggered:Connect(function(player: Player)
		if member(r, player) and not busy(r) then
			startFight(r, group.id, "party")
		end
	end)
	r.symbols[group.id] = { part = ball, target = start }
end

buildFloor = function(r: Run)
	-- Until everyone is on the new floor, nothing can start: players are still standing where they were,
	-- which might be next to an enemy or on the new stairs (teleporting waits for the floor to load).
	r.loading = true
	if r.folder then
		r.folder:Destroy()
	end
	r.symbols = {}
	local folder = Instance.new("Folder")
	folder.Name = "Underside" .. r.slot
	r.folder = folder
	local origin = { r.origin.X, r.origin.Y, r.origin.Z }
	for _, spec in UndersideBuilder.build(r.run.floor, origin, r.run.world) do
		local part = WorldBuilder.makePart(spec, folder)
		part.Locked = true
	end
	-- Furniture and details for each room, in the world's style.
	local dressing = UndersideDressing[r.run.world or 1] or UndersideDressing[1]
	local decorFolder = Instance.new("Folder")
	decorFolder.Name = "Decor"
	decorFolder.Parent = folder
	for _, spec in UndersideDecor.build(r.run.floor, origin, dressing, Kits) do
		WorldBuilder.makePart(spec, decorFolder)
	end
	-- A centerpiece in the middle of each room (dance floor, pedestal, lounge, stairway, boss stage...).
	for _, spec in UndersideDecor.centers(r.run.floor, origin, dressing, Kits) do
		WorldBuilder.makePart(spec, decorFolder)
	end
	-- The Silent City: a lit window in the start room for every friend the host rallied (Story.rallied).
	local worldDef = Worlds[r.run.world or 1]
	if worldDef and worldDef.windows then
		local colors = {}
		for _, id in Story.rallied(DialogueService.getFlags(r.host), SideBondService.ranks(r.host)) do
			local friend = SideBondDefs[id]
			if friend then
				table.insert(colors, friend.color)
			end
		end
		for _, spec in UndersideDecor.windows(r.run.floor, origin, colors, Kits) do
			WorldBuilder.makePart(spec, decorFolder)
		end
	end
	for _, room in r.run.floor.rooms do
		local c = roomCenter(r, room.id)
		WorldBuilder.makeSign(folder, "Room" .. room.id, room.piece, c + Vector3.new(0, 14, 0), true)
		if room.kind == "stairs" then
			local stairs = prop(folder, "Stairs", c, Vector3.new(8, 1, 8), Color3.fromRGB(110, 170, 255))
			prompt(stairs, "Go up", "Stairs").Triggered:Connect(function(player: Player)
				onStairs(r, player)
			end)
		elseif room.kind == "safe" then
			local bench = prop(folder, "Bench", c, Vector3.new(8, 2, 3), Color3.fromRGB(120, 210, 170))
			prompt(bench, "Rest", "Bench").Triggered:Connect(function(player: Player)
				onRest(r, player)
			end)
		elseif room.kind == "treasure" and not r.run.treasureTaken then
			local lift = Vector3.new(0, UndersideDecor.lift(dressing, "treasure"), 0)
			local box = prop(folder, "Gift", c + lift, Vector3.new(3, 3, 3), Color3.fromRGB(255, 210, 80))
			prompt(box, "Open", "Gift").Triggered:Connect(function(player: Player)
				onTreasure(r, player, box)
			end)
		end
	end
	folder.Parent = workspace
	for _, group in Underside.livingGroups(r.run) do
		makeSymbol(r, group)
	end
	local start = roomCenter(r, r.run.floor.start)
	-- A copy, since someone can leave while the others load in.
	for i, player in table.clone(r.members) do
		teleport(player, start + Vector3.new((i - 1) * 4, 0, 0), function()
			return playerRun[player] == r and r.folder == folder
		end)
	end
	if r.folder == folder then
		r.loading = false
		r.graceUntil = os.clock() + GRACE
	end
end

startFight = function(r: Run, groupId: string, ambush: ("party" | "enemy")?)
	local group = r.run.groups[groupId]
	if busy(r) or group == nil or group.defeated then
		return
	end
	local specs = {}
	for _, id in group.enemies do
		table.insert(specs, { id = id, hp = Underside.enemyHp(r.run, group, Enemies[id].hp) })
	end
	local present = {}
	for _, player in r.members do
		if player.Parent ~= nil and not CombatService.isInBattle(player) then
			table.insert(present, player)
		end
	end
	if #present == 0 or present[1] ~= r.host then
		return -- the host always leads the fight
	end
	r.fighting = true
	freeze(r, true)
	local world = Worlds[r.run.world]
	-- World 8's boss erases the crew's color; every friend the host rallied shouts it back.
	local voices = Story.finaleVoices(
		Story.rallied(DialogueService.getFlags(r.host), SideBondService.ranks(r.host)),
		FinaleVoices
	)
	local battle = CombatService.startBattle(present, specs, {
		ambush = ambush,
		voices = voices,
		prepare = function(f)
			f.hp, f.sp = Underside.startingStats(r.run, f.id, f.maxHp, f.maxSp)
		end,
		onEnd = function(state, phase)
			r.battle = nil
			r.fighting = false
			freeze(r, false)
			if r.over then
				return
			end
			if phase == "won" then
				local list = {}
				for _, id in state.partyIds do
					local f = state.fighters[id]
					table.insert(list, { id = id, hp = f.hp, sp = f.sp, maxHp = f.maxHp, maxSp = f.maxSp })
				end
				Underside.storeStats(r.run, list, world.helper ~= nil)
				Underside.defeat(r.run, groupId)
				local sym = r.symbols[groupId]
				if sym then
					sym.part:Destroy()
					r.symbols[groupId] = nil
				end
				r.graceUntil = os.clock() + GRACE
				if world.helper and r.run.result ~= "cleared" then
					local who = SideBondDefs[world.helper]
					sendState(
						r,
						(if who then who.name else "A friend") .. " patches everyone up between fights."
					)
				end
				if r.run.result == "cleared" then
					local cal = CalendarService.get(r.host)
					if cal then
						addFatigue(r, cal)
					end
					r.ending = true
					task.wait(1)
					endRun(r, "cleared")
				end
			elseif phase == "lost" then
				r.ending = true
				task.wait(1)
				endRun(r, "fainted")
			end
		end,
	})
	if battle == nil then
		r.fighting = false
		freeze(r, false)
		return
	end
	r.battle = battle
end

-- Beating the boss uses the world's own `clearedText` (Data/Worlds).
local RESULT_TEXT = {
	fainted = "Knocked out... you wake up back home.",
	left = "You slip out of the Underside and head home.",
}

-- Sends one player home without ending the run (a guest leaving, or someone who left the game).
local function sendHome(r: Run, player: Player, notice: string?)
	local i = table.find(r.members, player)
	if i then
		table.remove(r.members, i)
	end
	playerRun[player] = nil
	if player.Parent == nil then
		return
	end
	local h = humanoid(player)
	if h and r.speeds[player] then
		h.WalkSpeed = r.speeds[player]
	end
	r.speeds[player] = nil
	local respawn = r.respawns[player]
	if respawn then
		respawn:Disconnect()
		r.respawns[player] = nil
	end
	local home = r.homes[player]
	local character = player.Character
	if character and home then
		character:PivotTo(home)
	end
	player:SetAttribute("InUnderside", false)
	stateRemote:FireClient(player, nil, notice)
end

endRun = function(r: Run, result: Underside.Result)
	if r.over then
		return
	end
	r.over = true
	Underside.finish(r.run, result)
	if r.battle then
		CombatService.cancel(r.battle)
		r.battle = nil
	end
	-- The run's own result, which may already be "cleared" (the host can leave right after the boss).
	local final = r.run.result or result
	local notice = if final == "cleared" then Worlds[r.run.world].clearedText else RESULT_TEXT[final]
	for _, player in table.clone(r.members) do
		sendHome(r, player, notice)
	end
	if r.folder then
		r.folder:Destroy()
		r.folder = nil
	end
	runs[r.slot] = nil
	-- The night is over for the host: on to tomorrow morning.
	if r.host.Parent ~= nil then
		local cal = CalendarService.get(r.host)
		if cal and cal.block == "Evening" then
			CalendarService.set(r.host, Calendar.advance(cal))
		end
	end
end

local function freeSlot(): number
	local slot = 1
	while runs[slot] ~= nil do
		slot += 1
	end
	return slot
end

-- Starts tonight's run for the host and whoever in their crew is free to come, in `world` (default 1).
-- The host must have beaten the boss of the world before it (Data/Worlds, Underside.openWorlds), and seen
-- its story beat if it needs one (world 8 waits for Saturday night).
function UndersideService.enter(host: Player, world: any?): boolean
	local cal = CalendarService.get(host)
	if cal == nil or not Calendar.canEnterUnderside(cal) or not UndersideService.isFree(host) then
		return false
	end
	local pick = if world == nil then 1 else world
	local owned = LevelService.owned(host)
	local cleared = function(w: number): boolean
		return owned ~= nil and OwnedEchoes.hasClearedBoss(owned, w)
	end
	local flags = DialogueService.getFlags(host)
	local seen = function(beat: string): boolean
		return Story.happened(beat, flags)
	end
	if not Underside.isOpen(Worlds, cleared, pick, seen) then
		return false
	end
	local worldDef = Worlds[pick :: number]
	local members = { host }
	local leftBehind = {}
	for _, guest in crewFor(host) do
		if guest ~= host and UndersideService.isFree(guest) then
			table.insert(members, guest)
		elseif guest ~= host then
			table.insert(leftBehind, guest)
		end
	end
	CalendarService.set(host, Calendar.enterUnderside(cal))
	local slot = freeSlot()
	local partySize = CombatService.partySize(host, members)
	local r: Run = {
		slot = slot,
		host = host,
		members = members,
		run = Underside.new(
			rng:NextInteger(1, 2 ^ 30),
			worldDef.id,
			Enemies,
			FloorPieces[worldDef.pieces],
			partySize
		),
		origin = ORIGIN + Vector3.new((slot - 1) * SLOT_SPACING, 0, 0),
		folder = nil,
		symbols = {},
		fighting = false,
		graceUntil = 0,
		homes = {},
		speeds = {},
		battle = nil,
		over = false,
		ending = false,
		loading = false,
		respawns = {},
	}
	runs[slot] = r
	for _, player in members do
		playerRun[player] = r
		local character = player.Character
		if character then
			r.homes[player] = character:GetPivot()
		end
		player:SetAttribute("UndersideWorld", r.run.world) -- MoodController picks the world's night mood
		player:SetAttribute("InUnderside", true)
		-- Reset or fell? Come back at this floor's start instead of waking up in the hub mid-run.
		r.respawns[player] = player.CharacterAdded:Connect(function(newCharacter: Model)
			newCharacter:WaitForChild("HumanoidRootPart", 5)
			if playerRun[player] == r and not r.over and r.folder then
				local folder = r.folder
				teleport(player, roomCenter(r, r.run.floor.start), function()
					return playerRun[player] == r and r.folder == folder
				end)
			end
		end)
	end
	-- Each Tired player (by their own calendar) starts their own fighter a little low. Resting fixes it.
	local tiredNote = ""
	for _, player in members do
		local theirs = CalendarService.get(player)
		if theirs and Calendar.isTired(theirs) then
			Underside.setTired(r.run, BattleSeats.fighterId(player.UserId))
			tiredNote ..= " " .. player.DisplayName .. " is Tired and starts low on HP. Rest in the safe room!"
		end
	end
	buildFloor(r)
	local who = if #members > 1 then "You and your crew step" else "You step"
	local missing = ""
	for _, guest in leftBehind do
		missing ..= " " .. guest.DisplayName .. " was busy and stayed behind."
		stateRemote:FireClient(guest, nil, host.DisplayName .. " went into the Underside, but you were busy.")
	end
	sendState(r, who .. " into the Underside. " .. Underside.floorLabel(r.run) .. "." .. tiredNote .. missing)
	return true
end

-- Leave button: the host ends the run for everyone, a guest just goes home.
function UndersideService.leave(player: Player)
	local r = playerRun[player]
	if r == nil or busy(r) then
		return -- mid-fight, or the run is already wrapping up (it sends everyone home itself)
	end
	if player == r.host then
		endRun(r, "left")
	else
		sendHome(r, player, "You head home. Your crew keeps going.")
		sendState(r, player.DisplayName .. " headed home.")
	end
end

-- Moves every enemy a little: wander around its room, or chase a crew member who comes close.
local function step(r: Run, dt: number)
	if busy(r) or r.folder == nil then
		return
	end
	local now = os.clock()
	local roots: { { player: Player, part: BasePart } } = {}
	for _, player in r.members do
		local rp = root(player)
		if rp then
			table.insert(roots, { player = player, part = rp })
		end
	end
	local roomHalf = UndersideBuilder.ROOM / 2 - 3
	for groupId, sym in r.symbols do
		local group = r.run.groups[groupId]
		local part = sym.part
		local pos = part.Position
		local center = roomCenter(r, group.room)
		local half = RoomShapes.roam(r.run.floor.rooms[group.room], roomHalf)
		local flat = Vector3.new(pos.X, center.Y, pos.Z)
		-- Closest crew member in the same room.
		local best: { player: Player, part: BasePart }? = nil
		local bestDist = CHASE_RANGE
		for _, entry in roots do
			local p = entry.part.Position
			local inRoom = math.abs(p.X - center.X) <= roomHalf + 3
				and math.abs(p.Z - center.Z) <= roomHalf + 3
			local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
			if inRoom and d < bestDist and math.abs(p.Y - pos.Y) < 10 then
				best, bestDist = entry, d
			end
		end
		if best and bestDist <= CONTACT_RANGE and now >= r.graceUntil then
			local look = best.part.CFrame.LookVector
			local to = pos - best.part.Position
			local side = Underside.contact(look.X, look.Z, to.X, to.Z)
			startFight(r, groupId, if side == "enemy" then "enemy" else nil)
			return
		end
		if group.boss then
			continue -- the boss waits for you on the stage
		end
		local goal = if best
			then Vector3.new(best.part.Position.X, center.Y, best.part.Position.Z)
			else sym.target
		local speed = if best then CHASE_SPEED else WANDER_SPEED
		local delta = goal - flat
		if delta.Magnitude < 1 then
			if not best then
				sym.target = spotIn(r, group.room)
			end
		else
			local move = delta.Unit * math.min(delta.Magnitude, speed * dt)
			local nextPos = flat + move
			nextPos = Vector3.new(
				math.clamp(nextPos.X, center.X - half, center.X + half),
				center.Y,
				math.clamp(nextPos.Z, center.Z - half, center.Z + half)
			)
			part.CFrame = CFrame.new(nextPos + Vector3.new(0, part.Size.Y / 2, 0))
		end
	end
end

function UndersideService.start(remotes: Folder)
	local enter = Instance.new("RemoteEvent")
	enter.Name = "EnterUnderside"
	enter.Parent = remotes
	enter.OnServerEvent:Connect(function(player: Player, world: any)
		local now = os.clock()
		if lastEnter[player] and now - lastEnter[player] < ENTER_COOLDOWN then
			return
		end
		lastEnter[player] = now
		UndersideService.enter(player, world)
	end)

	local leave = Instance.new("RemoteEvent")
	leave.Name = "LeaveUnderside"
	leave.Parent = remotes
	leave.OnServerEvent:Connect(UndersideService.leave)

	stateRemote = Instance.new("RemoteEvent")
	stateRemote.Name = "UndersideState"
	stateRemote.Parent = remotes

	local request = Instance.new("RemoteEvent")
	request.Name = "RequestUnderside"
	request.Parent = remotes
	request.OnServerEvent:Connect(function(player: Player)
		local r = playerRun[player]
		if r then
			stateRemote:FireClient(player, { floor = Underside.floorLabel(r.run), host = player == r.host })
		end
	end)

	-- No skipping time while you're down there.
	CalendarService.addAdvanceGuard(UndersideService.isInRun)

	-- Through SaveService so a host leaving mid-run ends the run (and moves their day on) before the
	-- last save is collected, not maybe after it.
	SaveService.beforeLeave(function(player: Player)
		lastEnter[player] = nil
		local r = playerRun[player]
		if r == nil then
			return
		end
		if player == r.host then
			endRun(r, "left")
		else
			sendHome(r, player)
			sendState(r, player.DisplayName .. " left the game.")
		end
	end)

	task.spawn(function()
		while true do
			local dt = task.wait(TICK)
			for _, r in runs do
				step(r, dt)
			end
		end
	end)
end

return UndersideService
