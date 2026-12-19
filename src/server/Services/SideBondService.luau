--!strict
-- Side Bonds (Logic/SideBonds, Data/SideBonds): people with their own storylines who never join the
-- night party. Their figures are drawn by each player's client (NpcController) at today's spot.
-- Tapping one asks the server here (SideTalk remote, with their id). The server checks you're really
-- near their spot today, then plays what SideBonds.pick says:
--   a hangout (After school, or an Evening you skip the Underside) uses up that block when it ends;
--   a chat or a "not yet" (a stat gate is holding the story) never uses time.
-- Reaching the top rank plays their finale right after the hangout.
--
-- Perks (see SideBonds.KINDS): perkTotal() / hasPerk() for other services. Stat bonuses are a StatsService
-- gain modifier. A title perk shows over your head for everyone (placeholder look).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bonds = require(ReplicatedStorage.Shared.Logic.Bonds)
local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local SideBonds = require(ReplicatedStorage.Shared.Logic.SideBonds)
local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local Defs = require(ReplicatedStorage.Shared.Data.SideBonds)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local BondsService = require(script.Parent.BondsService)
local CalendarService = require(script.Parent.CalendarService)
local DialogueService = require(script.Parent.DialogueService)
local StatsService = require(script.Parent.StatsService)
local GearService = require(script.Parent.GearService)
local InventoryService = require(script.Parent.InventoryService)
local Inventory = require(ReplicatedStorage.Shared.Logic.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)

local SideBondService = {}

local TALK_COOLDOWN = 0.5
local lastTalk: { [Player]: number } = {}

-- Side Bond id -> rank, for everyone this player has Bond points with.
function SideBondService.ranks(player: Player): { [string]: number }
	local out = {}
	for id in Defs do
		local points = BondsService.get(player, id)
		if points > 0 then
			out[id] = Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
		end
	end
	return out
end

-- Everything this player has unlocked of a perk kind, added up (0 = none). See SideBonds.KINDS.
function SideBondService.perkTotal(player: Player, kind: string, stat: string?): number
	return SideBonds.total(Defs, SideBondService.ranks(player), kind, stat)
end

-- Whether this player has an on/off perk (quizHint, fatigueGuard).
function SideBondService.hasPerk(player: Player, kind: string): boolean
	return SideBondService.perkTotal(player, kind) > 0
end

local function isNear(player: Player, spot: Vector3): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local offset = root.Position - spot
	return Hangouts.inRange(offset.X, math.max(0, math.abs(offset.Y) - 4), offset.Z)
end

local function statRanks(player: Player): { [string]: number }
	local out = {}
	local stats = StatsService.get(player)
	for _, name in Stats.Names do
		out[name] = if stats then Stats.rankOf(stats, name) else 0
	end
	return out
end

local function rankOf(player: Player, id: string): number
	return Bonds.rankFor(BondsService.get(player, id), Bonds.SLICE_MAX_RANK)
end

-- After a hangout: mark it seen, play the finale if they just hit the top rank, and use up the block.
-- The finale has to start before time moves: an Evening hangout rolls over to Morning, and the Morning
-- quiz would block it. The quiz waits for the finale to end instead.
local function finishHangout(player: Player, def: SideBonds.Def, scene: string, block: string)
	DialogueService.setFlag(player, SideBonds.seenFlag(scene))
	if SideBonds.finaleDue(def, rankOf(player, def.id), DialogueService.getFlags(player)) then
		DialogueService.begin(player, def.finale, function(p: Player)
			DialogueService.setFlag(p, SideBonds.seenFlag(def.finale))
		end)
	end
	local calendar = CalendarService.get(player)
	if
		calendar
		and calendar.block == block
		and SideBonds.isFreeTime(block, calendar.wentToUndersideToday)
	then
		CalendarService.set(player, Calendar.advance(calendar))
	end
end

local function onTalk(player: Player, id: any)
	local def = if type(id) == "string" then Defs[id] else nil
	if def == nil then
		return
	end
	local now = os.clock()
	if lastTalk[player] and now - lastTalk[player] < TALK_COOLDOWN then
		return
	end
	lastTalk[player] = now

	local calendar = CalendarService.get(player)
	if calendar == nil then
		return
	end
	local label = SideBonds.spotFor(def, calendar.day)
	local spotId = if label then HubSpots.idFor(label) else nil
	local spot = if spotId then HubSpots.position(spotId) else nil
	if spot == nil or not isNear(player, spot) then
		return
	end
	if player:GetAttribute("InQuiz") == true or DialogueService.isTalking(player) then
		return
	end

	local pick = SideBonds.pick(def, {
		rank = rankOf(player, def.id),
		flags = DialogueService.getFlags(player),
		statRanks = statRanks(player),
		freeTime = SideBonds.isFreeTime(calendar.block, calendar.wentToUndersideToday),
		day = calendar.day,
	})
	if pick.isHangout then
		local scene, block = pick.dialogue, calendar.block
		DialogueService.begin(player, scene, function(p: Player)
			finishHangout(p, def, scene, block)
		end)
	else
		DialogueService.begin(player, pick.dialogue)
	end
end

-- The title over your head (placeholder look, Isaac owns the final one). Visible to everyone.
local function showTitle(player: Player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if head == nil then
		return
	end
	local title = SideBonds.title(Defs, SideBondService.ranks(player))
	local tag = head:FindFirstChild("BondTitle") :: BillboardGui?
	if title == nil then
		if tag then
			tag:Destroy()
		end
		return
	end
	if tag == nil then
		local gui = Instance.new("BillboardGui")
		gui.Name = "BondTitle"
		gui.Size = UDim2.new(0, 160, 0, 24)
		gui.StudsOffset = Vector3.new(0, 2.6, 0)
		gui.MaxDistance = 60
		gui.LightInfluence = 0
		local label = Instance.new("TextLabel")
		label.Name = "Title"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = Color3.fromRGB(255, 220, 240)
		label.TextStrokeTransparency = 0.4
		label.Parent = gui
		gui.Parent = head
		tag = gui
	end
	((tag :: BillboardGui):FindFirstChild("Title") :: TextLabel).Text = title
end

-- Gear gifts (Data/SideBonds `gifts`): gives every gift for their rank that you don't have yet.
-- Safe to call any time: you only ever own one of each piece. The client toasts the rank-up itself.
local function giveGifts(player: Player, id: string)
	local def = Defs[id]
	if def and GearService.get(player) ~= nil then
		for _, gearId in SideBonds.giftsAt(def, rankOf(player, id)) do
			GearService.give(player, gearId)
		end
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("Head", 10)
		showTitle(player)
	end)
	for id in Defs do
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(function()
			showTitle(player)
			giveGifts(player, id)
		end)
	end
	if player.Character then
		showTitle(player)
	end
	-- Catch up on gifts once their gear has loaded (saves from before gifts existed, or a rank-up
	-- that landed while gear was still loading).
	task.spawn(function()
		local deadline = os.clock() + 60
		while player.Parent ~= nil and GearService.get(player) == nil and os.clock() < deadline do
			task.wait(1)
		end
		for id in Defs do
			giveGifts(player, id)
		end
	end)
end

function SideBondService.start(remotes: Folder)
	local talk = Instance.new("RemoteEvent")
	talk.Name = "SideTalk"
	talk.Parent = remotes
	talk.OnServerEvent:Connect(onTalk)

	-- Mrs. Lim's daily snack: a free Juice Box each time a new day's Morning starts (not on rejoin).
	local lastBlock: { [Player]: string } = {}
	CalendarService.onChanged(function(player: Player, state: Calendar.State)
		local before = lastBlock[player]
		lastBlock[player] = state.block
		if
			before ~= nil
			and before ~= "Morning"
			and state.block == "Morning"
			and SideBondService.hasPerk(player, "dailySnack")
			and InventoryService.isLoaded(player)
		then
			local bag = Inventory.add(InventoryService.get(player), Items, "JuiceBox", 1)
			InventoryService.set(player, bag)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastBlock[player] = nil
	end)

	-- Stat bonus perks (Rosa's Fresh Eyes and friends): every gain of that stat gets a little extra.
	StatsService.addGainModifier(function(player: Player, stat: Stats.StatName, points: number): number
		return points + SideBondService.perkTotal(player, "statBonus", stat)
	end)

	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(watchPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		lastTalk[player] = nil
	end)
end

return SideBondService
