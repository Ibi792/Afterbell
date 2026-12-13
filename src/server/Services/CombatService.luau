--!strict
-- Runs battles on the server. The rules live in Logic/BattleResolver; this owns the 30 second pick timer
-- and the remotes. Solo for now (co-op comes with the multiplayer slice): the player picks for everyone
-- in their party, which is them plus classmates who've joined.
--
-- Remotes:
--   BattleAction (client -> server): (actorId: string, action: { kind, skill?, target? })
--   BattleUpdate (server -> client): a snapshot of the battle plus the events since the last update.
--   RequestBattle (client -> server): resend the current battle, for when the UI starts late.
-- For now the only way in is the practice dummy in the hallway (2 random world 1 enemies).
-- The Underside item will call CombatService.startBattle instead and can remove the dummy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattleResolver = require(ReplicatedStorage.Shared.Logic.BattleResolver)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local Encounters = require(ReplicatedStorage.Shared.Logic.Encounters)
local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local PartyService = require(script.Parent.PartyService)
local InventoryService = require(script.Parent.InventoryService)
local CalendarService = require(script.Parent.CalendarService)
local DialogueService = require(script.Parent.DialogueService)

local CombatService = {}

local PLAYER_ID = "you"
local PLACEHOLDER_ECHO = "Reverb" -- only if the player somehow has no pick yet
local LEVEL = 1 -- until Echo levels are in

type Battle = {
	state: BattleResolver.State,
	deadline: number,
	token: number, -- bumps each time the timer restarts, so old timers do nothing
}

local battles: { [Player]: Battle } = {}
local updateRemote: RemoteEvent? = nil
local rng = Random.new()

local function roll(min: number, max: number): number
	return rng:NextInteger(min, max)
end

-- The player's own Echo. Only player-pickable Echoes (no classmate owner) count.
local function playerEcho(player: Player): any
	local id = player:GetAttribute("Echo")
	local echo = if type(id) == "string" then Echoes[id] else nil
	if echo == nil or echo.owner ~= nil then
		echo = Echoes[PLACEHOLDER_ECHO]
	end
	return echo
end

local function snapshot(battle: Battle, events: { BattleResolver.Event })
	local state = battle.state
	local fighters = {}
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
						spCost = s.spCost,
						target = s.target,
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
		items = items,
		phase = state.phase,
		round = state.round,
		waitingOn = BattleResolver.waitingOn(state),
		secondsLeft = math.max(0, math.ceil(battle.deadline - os.clock())),
		canRush = BattleResolver.canRush(state),
		fighters = fighters,
		events = events,
	}
end

local function send(player: Player, battle: Battle, events: { BattleResolver.Event })
	if updateRemote then
		updateRemote:FireClient(player, snapshot(battle, events))
	end
end

local startTimer: (player: Player, battle: Battle) -> ()

local function resolveNow(player: Player, battle: Battle)
	local events = BattleResolver.resolve(battle.state, roll)
	InventoryService.set(player, battle.state.items) -- used items stay used, even if you leave mid-fight
	local phase = battle.state.phase
	if phase == "won" or phase == "lost" then
		battles[player] = nil
		battle.token += 1
		send(player, battle, events)
		return
	end
	startTimer(player, battle)
	send(player, battle, events)
end

startTimer = function(player: Player, battle: Battle)
	battle.token += 1
	local token = battle.token
	battle.deadline = os.clock() + BattleResolver.TURN_SECONDS
	task.delay(BattleResolver.TURN_SECONDS, function()
		-- Time's up: anyone who didn't pick guards (BattleResolver handles that).
		if battles[player] == battle and battle.token == token then
			resolveNow(player, battle)
		end
	end)
end

function CombatService.isInBattle(player: Player): boolean
	return battles[player] ~= nil
end

-- Starts a battle against these enemies (ids from Data/Enemies). Returns false if it can't.
function CombatService.startBattle(player: Player, enemyIds: { string }): boolean
	if battles[player] ~= nil or #enemyIds == 0 then
		return false
	end
	local party = { BattleResolver.partyMember(PLAYER_ID, player.DisplayName, playerEcho(player), LEVEL) }
	for _, id in PartyService.get(player) do
		local mate = Classmates[id]
		local echo = mate and Echoes[mate.echo]
		if echo then
			table.insert(party, BattleResolver.partyMember(id, id, echo, LEVEL))
		end
	end
	local enemies = {}
	for i, id in enemyIds do
		local def = Enemies[id]
		if def == nil then
			warn("[CombatService] unknown enemy " .. tostring(id))
			return false
		end
		table.insert(enemies, BattleResolver.enemy("e" .. i, def))
	end
	local battle: Battle = {
		state = BattleResolver.new(party, enemies, InventoryService.get(player), Items),
		deadline = 0,
		token = 0,
	}
	battles[player] = battle
	startTimer(player, battle)
	send(player, battle, {})
	return true
end

local function onAction(player: Player, actorId: any, action: any)
	local battle = battles[player]
	if battle == nil or type(actorId) ~= "string" or type(action) ~= "table" then
		return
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
		send(player, battle, {}) -- resend the truth so the client can fix its buttons
		return
	end
	if BattleResolver.ready(battle.state) then
		resolveNow(player, battle)
	end
end

local function canPractice(player: Player): boolean
	return battles[player] == nil
		and player:GetAttribute("InQuiz") ~= true
		and player:GetAttribute("NeedsEcho") ~= true
		and not DialogueService.isTalking(player)
end

-- Temporary: a dummy in the hallway that starts a practice fight.
local function buildPracticeDummy()
	local spot = HubSpots.position("Practice")
	if spot == nil then
		return
	end
	local dummy = Instance.new("Part")
	dummy.Name = "PracticeDummy"
	dummy.Anchored = true
	dummy.Size = Vector3.new(3, 6, 3)
	dummy.Position = spot + Vector3.new(0, 3, 0)
	dummy.Color = Color3.fromRGB(200, 160, 110)
	dummy.Material = Enum.Material.Fabric
	dummy.Parent = workspace

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Practice fight"
	prompt.ObjectText = "Practice dummy"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = dummy
	prompt.Triggered:Connect(function(player: Player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root == nil or not root:IsA("BasePart") then
			return
		end
		local offset = root.Position - spot
		if not Hangouts.inRange(offset.X, math.max(0, math.abs(offset.Y) - 4), offset.Z) then
			return
		end
		if canPractice(player) then
			CombatService.startBattle(
				player,
				Encounters.practice(Enemies, 1, playerEcho(player).element, roll)
			)
		end
	end)
end

function CombatService.start(remotes: Folder)
	local actionRemote = Instance.new("RemoteEvent")
	actionRemote.Name = "BattleAction"
	actionRemote.Parent = remotes
	actionRemote.OnServerEvent:Connect(onAction)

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
		if battle then
			send(player, battle, {})
		end
	end)

	-- No moving time on mid-fight.
	CalendarService.addAdvanceGuard(CombatService.isInBattle)
	buildPracticeDummy()

	Players.PlayerRemoving:Connect(function(player: Player)
		local battle = battles[player]
		if battle then
			battle.token += 1
			battles[player] = nil
		end
	end)
end

return CombatService
