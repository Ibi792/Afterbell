--!strict
-- Runs battles on the server. The rules live in Logic/BattleResolver; this owns the 30 second pick timer
-- and the remotes. A battle can hold one player or a whole co-op crew:
--   - every player gets their own fighter ("p<UserId>") and picks for it (Logic/BattleSeats)
--   - the host also brings their classmates and picks for them
--   - the item bag is the host's (it's the host's story run)
-- UndersideService starts battles when you bump into enemies; there's no other way in now.
--
-- Remotes:
--   BattleAction (client -> server): (actorId: string, action: { kind, skill?, item?, target? })
--   BattleUpdate (server -> client): a snapshot of the battle plus the events since the last update.
--     `you` is that player's own fighter id and `waitingOn` only lists the fighters they pick for.
--   RequestBattle (client -> server): resend the current battle, for when the UI starts late.
--   BattleTap (client -> server): (actorId: string) the timing tap for that fighter's pick.
--   BattleSwap (client -> server): (actorId: string, echoId: string) Swap your own fighter to another
--     Echo you own. Free, once per pick window, and you still pick after (BattleResolver.swap).
--     The snapshot's `swap` lists what you can switch to, only when you own more than one Echo.
--
-- The pick timer starts once the screen has played the last round out (Logic/BattlePace), so everyone gets
-- their full 30 seconds however much happened. `secondsLeft` counts from when the snapshot is sent, playback
-- included.
--
-- Timing tap (Logic/TimingTap): picking a skill marked `timing` opens a ring for that fighter. The client
-- starts its ring when it sends the pick; the server times pick-arrival to tap-arrival, so lag mostly cancels.
-- The round waits for open rings (at most TimingTap.WINDOW_END seconds), but never past the 30 second timer.
--
-- Levels: each player fights at their active Echo's level, the host's classmates at the host's level.
-- Winning gives every player in the fight the enemies' XP (LevelService: full to the active Echo, part to
-- the bench) and records boss clears. The won snapshot
-- carries `reward = { xp, level, levelUp, newSkills, joinAsk?, marks, drops }` for that player so the Victory
-- screen can show it.
--
-- Loot (Logic/Loot): every player in the fight gets the beaten enemies' Marks (WalletService) and their own
-- drop roll, which goes into their own bag. `drops` lists the item names that fit; `bagFull` the ones that didn't.
--
-- Echo joins (Logic/EchoJoin): on a win, each player rolls on their own. If an Echo asks, `joinAsk` is on
-- their reward and the ask stays open (even into the next fight) until they answer with EchoJoinAnswer
-- (client -> server):
-- (battleId: number, accept: boolean). Yes adds it through LevelService.addEcho.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattleResolver = require(ReplicatedStorage.Shared.Logic.BattleResolver)
local BattleSeats = require(ReplicatedStorage.Shared.Logic.BattleSeats)
local BattlePace = require(ReplicatedStorage.Shared.Logic.BattlePace)
local TimingTap = require(ReplicatedStorage.Shared.Logic.TimingTap)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local PartyService = require(script.Parent.PartyService)
local InventoryService = require(script.Parent.InventoryService)
local LevelService = require(script.Parent.LevelService)
local Levels = require(ReplicatedStorage.Shared.Logic.Levels)
local EchoJoin = require(ReplicatedStorage.Shared.Logic.EchoJoin)
local OwnedEchoes = require(ReplicatedStorage.Shared.Logic.OwnedEchoes)
local CalendarService = require(script.Parent.CalendarService)
local WalletService = require(script.Parent.WalletService)
local SideBondService = require(script.Parent.SideBondService)
local GearService = require(script.Parent.GearService)
local DialogueService = require(script.Parent.DialogueService)
local Evolution = require(ReplicatedStorage.Shared.Logic.Evolution)
local Gear = require(ReplicatedStorage.Shared.Logic.Gear)
local GearData = require(ReplicatedStorage.Shared.Data.Gear)
local Loot = require(ReplicatedStorage.Shared.Logic.Loot)
local Inventory = require(ReplicatedStorage.Shared.Logic.Inventory)

local CombatService = {}

local PLACEHOLDER_ECHO = "Reverb" -- only if the player somehow has no pick yet
CombatService.MAX_FIGHTERS = 4 -- players plus the host's classmates

export type EnemySpec = { id: string, hp: number? } -- Data/Enemies id, optional HP override (bosses)

export type Options = {
	ambush: ("party" | "enemy")?,
	-- Called with each party fighter before the fight starts (UndersideService sets carried HP/SP here).
	prepare: ((fighter: BattleResolver.Fighter) -> ())?,
	-- Called once when the battle ends: phase is "won", "lost" or "cancelled".
	onEnd: ((state: BattleResolver.State, phase: string) -> ())?,
	-- Friends who shout if an erasing boss erases the party (BattleResolver rule 13), in order.
	voices: { BattleResolver.Voice }?,
}

export type JoinAsk = { echo: string, name: string, level: number }
export type Reward = {
	xp: number,
	level: number,
	levelUp: boolean,
	newSkills: { string },
	joinAsk: JoinAsk?,
	marks: number?, -- Marks earned (Logic/Loot)
	drops: { string }?, -- names of the snacks that dropped into your bag
	bagFull: { string }?, -- names of the snacks that dropped but didn't fit
	gear: string?, -- name of a new gear piece (Logic/Loot.gear), already in their Gear screen
}

export type Battle = {
	state: BattleResolver.State,
	deadline: number,
	token: number, -- bumps each time the timer restarts, so old timers do nothing
	host: Player,
	players: { Player },
	seats: BattleSeats.Seats,
	onEnd: ((state: BattleResolver.State, phase: string) -> ())?,
	over: boolean,
	id: number, -- new number per battle, so the client can tell a new fight from the last one
	enemyDefs: { string }, -- Data/Enemies ids, for XP
	rewards: { [number]: Reward }, -- UserId -> what they got for winning
	rings: TimingTap.Rings, -- timing tap rings for this pick window
}

local battles: { [Player]: Battle } = {}
local updateRemote: RemoteEvent? = nil
local rng = Random.new()
local nextBattleId = 0
local joinAsks = EchoJoin.newPending()

local function roll(min: number, max: number): number
	return rng:NextInteger(min, max)
end

-- The player's own Echo. Only player-pickable Echoes (no classmate owner) count.
-- The player's Echo in use: the active one they own (Swap), or the day 1 pick before that loads.
function CombatService.playerEcho(player: Player): any
	local owned = LevelService.owned(player)
	local id = if owned then owned.active else player:GetAttribute("Echo")
	local echo = if type(id) == "string" then Echoes[id] else nil
	if echo == nil or echo.owner ~= nil then
		echo = Echoes[PLACEHOLDER_ECHO]
	end
	return echo
end

-- How many fighters a crew brings: everyone's own fighter plus the host's classmates, capped.
function CombatService.partySize(host: Player, players: { Player }): number
	return math.min(CombatService.MAX_FIGHTERS, #players + #PartyService.get(host))
end

-- What this player can Swap to right now (nil unless they own more than one Echo).
local function swapView(battle: Battle, player: Player): any
	local owned = LevelService.owned(player)
	local you = battle.seats.own[player.UserId]
	local fighter = if you then battle.state.fighters[you] else nil
	if owned == nil or fighter == nil or not fighter.canSwap or OwnedEchoes.count(owned) < 2 then
		return nil
	end
	local options = {}
	for _, id in owned.order do
		local echo = Echoes[id]
		local lv = OwnedEchoes.levelOf(owned, id)
		if echo and lv and id ~= fighter.echo then
			table.insert(options, { id = id, name = echo.name, element = echo.element, level = lv.level })
		end
	end
	return { used = battle.state.swapped[you :: string] == true, options = options }
end

local function snapshot(battle: Battle, player: Player, events: { BattleResolver.Event })
	local state = battle.state
	local fighters = {}
	local scout = SideBondService.hasPerk(player, "scout") -- Grandpa Joe: see enemy weaknesses
	for _, list in { state.partyIds, state.enemyIds } do
		for _, id in list do
			local f = state.fighters[id]
			local skills = {}
			if f.side == "party" then
				for _, s in f.skills do
					table.insert(skills, {
						id = s.id,
						name = s.name,
						element = s.element,
						spCost = BattleResolver.skillCost(f, s), -- after side Bond discounts
						target = s.target,
						timing = s.timing,
						notSelf = s.refill,
					})
				end
			end
			table.insert(fighters, {
				id = f.id,
				name = f.name,
				side = f.side,
				hp = f.hp,
				maxHp = f.maxHp,
				sp = f.sp,
				maxSp = f.maxSp,
				down = f.down,
				guarding = f.guarding,
				delayed = f.delayed == true,
				style = f.style,
				marked = f.bookmarkHp ~= nil,
				faded = f.faded == true,
				erased = f.erased == true, -- world 8's boss erased their color (BattleResolver rule 13)
				weak = if scout and f.side == "enemy" then BattleResolver.weaknesses(f) else nil,
				rare = f.rare == true,
				-- Enemies: their Data/Enemies id, so the battle stage knows what to draw (Data/EnemyLooks).
				look = if f.side == "enemy"
					then battle.enemyDefs[tonumber(string.sub(f.id, 2)) or 0]
					else nil,
				skills = skills,
			})
		end
	end
	-- The bag, in a fixed order so buttons don't jump around.
	local items = {}
	for id, count in state.items do
		local def = Items[id]
		if def and count > 0 then
			table.insert(
				items,
				{ id = id, name = def.name, count = count, target = def.target, effect = def.effect }
			)
		end
	end
	table.sort(items, function(a, b)
		return a.name < b.name
	end)
	return {
		id = battle.id,
		you = battle.seats.own[player.UserId] or "",
		items = items,
		phase = state.phase,
		round = state.round,
		score = BattleResolver.scoreShown(state), -- Perfect Ten's points, nil without it
		waitingOn = BattleSeats.waitingFor(battle.seats, player.UserId, BattleResolver.waitingOn(state)),
		secondsLeft = math.max(0, math.ceil(battle.deadline - os.clock())),
		canRush = BattleResolver.canRush(state),
		turnOrder = BattleResolver.previewOrder(state), -- the battle screen's "NEXT" strip
		fighters = fighters,
		events = events,
		reward = battle.rewards[player.UserId],
		swap = swapView(battle, player),
	}
end

local function send(battle: Battle, events: { BattleResolver.Event })
	if updateRemote then
		for _, player in battle.players do
			updateRemote:FireClient(player, snapshot(battle, player, events))
		end
	end
end

-- Hands out XP to everyone still here. Runs once, right before the won snapshot goes out.
local function giveRewards(battle: Battle)
	local xp = Levels.battleXp(battle.enemyDefs, Enemies)
	for _, player in battle.players do
		if player.Parent ~= nil then
			local myXp = Loot.withBonus(xp, SideBondService.perkTotal(player, "xpBonus"))
			local gain, firstBossClear, bossAsk = LevelService.award(player, myXp, battle.enemyDefs)
			-- Gear: a rare piece on a boss's first clear (or that boss's own piece if they're missing it),
			-- otherwise a small chance at a common one.
			local gearState = GearService.get(player)
			local gearFound: string? = nil
			if gearState then
				local gearId = Loot.gear(GearData, function(id: string): boolean
					return Gear.owns(gearState, id)
				end, firstBossClear, roll, Loot.bossWorld(battle.enemyDefs, Enemies))
				if gearId and GearService.give(player, gearId) then
					gearFound = GearData[gearId].name
				end
			end
			local owned = LevelService.owned(player)
			if gain and owned then
				local ask = EchoJoin.roll(battle.enemyDefs, function(id: string): boolean
					return OwnedEchoes.has(owned, id) or EchoJoin.isAsking(joinAsks, player.UserId, id)
				end, bossAsk, Echoes, Enemies, roll)
				local joinAsk: JoinAsk? = nil
				if ask then
					EchoJoin.offer(joinAsks, player.UserId, battle.id, ask)
					joinAsk = { echo = ask.echo, name = Echoes[ask.echo].name, level = ask.level }
				end
				battle.rewards[player.UserId] = {
					xp = gain.xp,
					level = gain.to,
					levelUp = gain.to > gain.from,
					newSkills = Levels.newSkills(CombatService.playerEcho(player), gain.from, gain.to),
					joinAsk = joinAsk,
				}
			end
			-- Marks and snack drops, for everyone in the fight.
			local marks = Loot.withBonus(
				Loot.marks(battle.enemyDefs, Enemies),
				SideBondService.perkTotal(player, "marksBonus")
			)
			WalletService.add(player, marks)
			local found, full = {}, {}
			if InventoryService.isLoaded(player) then
				local bag = InventoryService.get(player)
				local dropBonus = SideBondService.perkTotal(player, "dropBonus")
				for _, item in Loot.drops(battle.enemyDefs, Enemies, roll, dropBonus) do
					local added
					bag, added = Inventory.add(bag, Items, item, 1)
					table.insert(if added > 0 then found else full, Items[item].name)
				end
				InventoryService.set(player, bag)
			end
			local reward = battle.rewards[player.UserId]
			if reward then
				reward.marks = marks
				reward.drops = found
				reward.bagFull = full
				reward.gear = gearFound
			end
		end
	end
end

local function finish(battle: Battle, phase: string)
	if battle.over then
		return
	end
	battle.over = true
	battle.token += 1
	for _, player in battle.players do
		if battles[player] == battle then
			battles[player] = nil
			player:SetAttribute("Battle", nil)
		end
		-- Won and lost already went out with their snapshot. A cancelled fight closes the screen.
		if phase == "cancelled" and updateRemote and player.Parent ~= nil then
			updateRemote:FireClient(player, { id = battle.id, phase = "cancelled" })
		end
	end
	if battle.onEnd then
		task.spawn(battle.onEnd, battle.state, phase)
	end
end

local startTimer: (battle: Battle, events: { BattleResolver.Event }) -> ()
local resolveNow: (battle: Battle) -> ()

-- Everyone has picked and no timing ring is still waiting for its tap.
local function isReady(battle: Battle): boolean
	return BattleResolver.ready(battle.state) and not TimingTap.waiting(battle.rings, os.clock())
end

-- Fighters whose player left just guard, so nobody waits on them.
local function guardOrphans(battle: Battle)
	for _, id in BattleSeats.unowned(battle.seats, BattleResolver.waitingOn(battle.state)) do
		BattleResolver.submit(battle.state, id, { kind = "guard" })
	end
end

resolveNow = function(battle: Battle)
	if battle.over then
		return
	end
	local events = BattleResolver.resolve(battle.state, roll)
	-- Used items stay used, even if you leave mid-fight.
	if battle.host.Parent ~= nil then
		InventoryService.set(battle.host, battle.state.items)
	end
	local phase = battle.state.phase
	if phase == "won" then
		giveRewards(battle)
	end
	if phase == "won" or phase == "lost" then
		send(battle, events)
		finish(battle, phase)
		return
	end
	startTimer(battle, events)
	send(battle, events)
	guardOrphans(battle)
	if isReady(battle) then
		task.defer(resolveNow, battle)
	end
end

-- `events` is what the screens are about to play; the 30 seconds start after that.
startTimer = function(battle: Battle, events: { BattleResolver.Event })
	battle.token += 1
	battle.rings = TimingTap.new() -- fresh pick window, fresh rings
	local token = battle.token
	local seconds = BattleResolver.TURN_SECONDS + BattlePace.total(events)
	battle.deadline = os.clock() + seconds
	task.delay(seconds, function()
		-- Time's up: anyone who didn't pick guards (BattleResolver handles that).
		if not battle.over and battle.token == token then
			resolveNow(battle)
		end
	end)
end

function CombatService.isInBattle(player: Player): boolean
	return battles[player] ~= nil
end

-- Starts a battle for these players (the first is the host) against these enemies.
-- Returns the battle, or nil if it can't start (someone's already fighting, bad enemy id...).
function CombatService.startBattle(players: { Player }, enemySpecs: { EnemySpec }, options: Options?): Battle?
	local opts = options or {}
	if #players == 0 or #enemySpecs == 0 then
		return nil
	end
	for _, player in players do
		if battles[player] ~= nil then
			return nil
		end
	end
	local host = players[1]
	local seats = BattleSeats.new()
	local party = {}
	for _, player in players do
		local id = BattleSeats.addPlayer(seats, player.UserId)
		local member = BattleResolver.partyMember(
			id,
			player.DisplayName,
			CombatService.playerEcho(player),
			LevelService.level(player)
		)
		member.canSwap = LevelService.owned(player) ~= nil -- only the main character holds more than one Echo
		-- Side Bond battle perks and equipped gear, for your own fighter only.
		local total = SideBondService.perkTotal
		local gear = GearService.totals(player)
		BattleResolver.applyPerks(member, {
			spDiscount = total(player, "spDiscount"),
			itemBoost = total(player, "itemBoost"),
			robotBuddy = total(player, "robotBuddy"),
			hpBonus = total(player, "hpBonus") + gear.maxHp,
			speedBonus = total(player, "speedBonus") + gear.speed,
			attackBonus = gear.attack,
			spBonus = gear.maxSp,
			rushBoost = total(player, "rushBoost"),
			timingBoost = total(player, "timingBoost"),
		})
		table.insert(party, member)
	end
	for _, id in PartyService.get(host) do
		local mate = Classmates[id]
		local echo = mate and Echoes[Evolution.echoFor(mate, DialogueService.getFlags(host))]
		if echo and #party < CombatService.MAX_FIGHTERS then
			BattleSeats.addHelper(seats, id, host.UserId)
			table.insert(party, BattleResolver.partyMember(id, id, echo, LevelService.level(host)))
		end
	end
	if opts.prepare then
		for _, f in party do
			opts.prepare(f)
		end
	end
	local enemies = {}
	local enemyDefs = {}
	for i, spec in enemySpecs do
		local def = Enemies[spec.id]
		if def == nil then
			warn("[CombatService] unknown enemy " .. tostring(spec.id))
			return nil
		end
		table.insert(enemyDefs, spec.id)
		local f = BattleResolver.enemy("e" .. i, def)
		if spec.hp then
			f.hp, f.maxHp = spec.hp, spec.hp
		end
		table.insert(enemies, f)
	end
	local battle: Battle = {
		state = BattleResolver.new(party, enemies, InventoryService.get(host), Items),
		deadline = 0,
		token = 0,
		host = host,
		players = table.clone(players),
		seats = seats,
		onEnd = opts.onEnd,
		over = false,
		id = nextBattleId + 1,
		enemyDefs = enemyDefs,
		rewards = {},
		rings = TimingTap.new(),
	}
	nextBattleId += 1
	if opts.voices then
		battle.state.voices = table.clone(opts.voices)
	end
	local boss = false
	for _, id in enemyDefs do
		if Enemies[id].boss then
			boss = true
		end
	end
	for _, player in players do
		battles[player] = battle
		player:SetAttribute("Battle", if boss then "boss" else "fight") -- the client picks battle music by it
	end
	local events = {}
	if opts.ambush then
		events = BattleResolver.ambush(battle.state, opts.ambush, roll)
	end
	if battle.state.phase == "lost" then -- an ambush can end it on the spot
		send(battle, events)
		finish(battle, "lost")
		return battle
	end
	startTimer(battle, events)
	send(battle, events)
	return battle
end

-- Ends a battle with no winner (the run was abandoned). onEnd gets "cancelled".
function CombatService.cancel(battle: Battle)
	finish(battle, "cancelled")
end

local function onAction(player: Player, actorId: any, action: any)
	local battle = battles[player]
	if battle == nil or battle.over or type(actorId) ~= "string" or type(action) ~= "table" then
		return
	end
	if not BattleSeats.controls(battle.seats, player.UserId, actorId) then
		return -- not your fighter
	end
	-- Only copy the fields we know, as plain values.
	local clean = {
		kind = if type(action.kind) == "string" then action.kind else nil,
		skill = if type(action.skill) == "string" then action.skill else nil,
		item = if type(action.item) == "string" then action.item else nil,
		target = if type(action.target) == "string" then action.target else nil,
	}
	local ok = BattleResolver.submit(battle.state, actorId, clean)
	if not ok then
		if updateRemote then
			updateRemote:FireClient(player, snapshot(battle, player, {})) -- resend the truth
		end
		return
	end
	-- A timing skill opens its ring. When the ring runs out untapped, check again so the round goes on.
	if
		BattleResolver.timingSkill(battle.state, actorId)
		and TimingTap.open(battle.rings, actorId, os.clock())
	then
		local token = battle.token
		task.delay(TimingTap.WINDOW_END + 0.05, function()
			if not battle.over and battle.token == token and isReady(battle) then
				resolveNow(battle)
			end
		end)
	end
	if isReady(battle) then
		resolveNow(battle)
	end
end

local function onSwap(player: Player, actorId: any, echoId: any)
	local battle = battles[player]
	if battle == nil or battle.over or type(actorId) ~= "string" or type(echoId) ~= "string" then
		return
	end
	local owned = LevelService.owned(player)
	local lv = if owned then OwnedEchoes.levelOf(owned, echoId) else nil
	if battle.seats.own[player.UserId] ~= actorId or lv == nil then
		return -- only your own fighter, only to an Echo you own
	end
	local ok, _why, event = BattleResolver.swap(battle.state, actorId, Echoes[echoId], lv.level)
	if ok then
		LevelService.setActive(player, echoId)
	end
	-- Only the swapper gets it right away, so a crewmate mid-pick isn't interrupted. Everyone sees it next round.
	if updateRemote then
		updateRemote:FireClient(player, snapshot(battle, player, if event then { event } else {}))
	end
end

local function onTap(player: Player, actorId: any)
	local battle = battles[player]
	if battle == nil or battle.over or type(actorId) ~= "string" then
		return
	end
	if not BattleSeats.controls(battle.seats, player.UserId, actorId) then
		return
	end
	-- The server times it. A late, early or extra tap just closes the ring with no bonus.
	if TimingTap.tap(battle.rings, actorId, os.clock()) == true then
		BattleResolver.markTiming(battle.state, actorId)
	end
	if isReady(battle) then
		resolveNow(battle)
	end
end

local function onPlayerRemoving(player: Player)
	EchoJoin.forget(joinAsks, player.UserId)
	local battle = battles[player]
	if battle == nil then
		return
	end
	battles[player] = nil
	local i = table.find(battle.players, player)
	if i then
		table.remove(battle.players, i)
	end
	BattleSeats.release(battle.seats, player.UserId)
	if #battle.players == 0 then
		finish(battle, "cancelled")
		return
	end
	guardOrphans(battle)
	if isReady(battle) then
		resolveNow(battle)
	end
end

function CombatService.start(remotes: Folder)
	local actionRemote = Instance.new("RemoteEvent")
	actionRemote.Name = "BattleAction"
	actionRemote.Parent = remotes
	actionRemote.OnServerEvent:Connect(onAction)

	local swapRemote = Instance.new("RemoteEvent")
	swapRemote.Name = "BattleSwap"
	swapRemote.Parent = remotes
	swapRemote.OnServerEvent:Connect(onSwap)

	local tapRemote = Instance.new("RemoteEvent")
	tapRemote.Name = "BattleTap"
	tapRemote.Parent = remotes
	tapRemote.OnServerEvent:Connect(onTap)

	local update = Instance.new("RemoteEvent")
	update.Name = "BattleUpdate"
	update.Parent = remotes
	updateRemote = update

	-- Client asks for the current battle when its UI is ready (e.g. after a respawn).
	local request = Instance.new("RemoteEvent")
	request.Name = "RequestBattle"
	request.Parent = remotes
	request.OnServerEvent:Connect(function(player: Player)
		local battle = battles[player]
		if battle and updateRemote then
			updateRemote:FireClient(player, snapshot(battle, player, {}))
		end
	end)

	-- Yes / Not now on the Victory screen's join ask.
	local joinRemote = Instance.new("RemoteEvent")
	joinRemote.Name = "EchoJoinAnswer"
	joinRemote.Parent = remotes
	joinRemote.OnServerEvent:Connect(function(player: Player, battleId: any, accept: any)
		local ask = EchoJoin.answer(joinAsks, player.UserId, battleId, accept)
		if ask then
			LevelService.addEcho(player, ask.echo, ask.level)
		end
	end)

	-- No moving time on mid-fight.
	CalendarService.addAdvanceGuard(CombatService.isInBattle)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return CombatService
