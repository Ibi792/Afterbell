--!strict
-- After school hangouts. Classmates are drawn by each player's own client (NpcController) at the spot
-- for that player's day, since every player has their own calendar. Tapping "Talk" asks the server here.
-- The server checks the player is really near that classmate's spot today, then plays the right talk:
--   After school (once met): a hangout scene. Bond points come from the scene (Heart bonus applies
--   in BondsService). Finishing it marks the scene seen and moves time on to Evening.
--   Later scenes ("joinedScenes") only play once they've joined your night party.
--   Any other time: their short chat, which never uses up time.
-- After any talk, if Bond has reached the recruit rank and they haven't joined yet, their recruit scene
-- plays (their Echo wakes up). When it ends, they join the night party.
-- Once they've joined and Bond reaches rank 5, their breakthrough scene plays after any talk instead, and
-- when it ends their Echo evolves (Logic/Evolution). The "Evolved" player attribute lists who has.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local Party = require(ReplicatedStorage.Shared.Logic.Party)
local Evolution = require(ReplicatedStorage.Shared.Logic.Evolution)
local Dialogue = require(ReplicatedStorage.Shared.Logic.Dialogue)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local CalendarService = require(script.Parent.CalendarService)
local DialogueService = require(script.Parent.DialogueService)
local LevelService = require(script.Parent.LevelService)
local OwnedEchoes = require(ReplicatedStorage.Shared.Logic.OwnedEchoes)
local SaveService = require(script.Parent.SaveService)
local BondsService = require(script.Parent.BondsService)
local PartyService = require(script.Parent.PartyService)

local HangoutService = {}

local TALK_COOLDOWN = 0.5
local lastTalk: { [Player]: number } = {}

-- Where this classmate stands for this player today, or nil.
local function spotFor(player: Player, classmateId: string): Vector3?
	local mate = Classmates[classmateId]
	local calendar = CalendarService.get(player)
	if mate == nil or calendar == nil then
		return nil
	end
	local spotId = HubSpots.idFor(Hangouts.spotFor(mate.hangouts, calendar.day))
	return if spotId then HubSpots.position(spotId) else nil
end

local function isNear(player: Player, spot: Vector3): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local offset = root.Position - spot
	-- Ignore height a little: the root sits about 3 studs above the floor.
	return Hangouts.inRange(offset.X, math.max(0, math.abs(offset.Y) - 4), offset.Z)
end

local function bossCleared(player: Player): (number) -> boolean
	return function(world: number): boolean
		local owned = LevelService.owned(player)
		return owned ~= nil and OwnedEchoes.hasClearedBoss(owned, world)
	end
end

-- Plays the recruit scene if they're ready to join. They join when it's played to the end.
local function maybeRecruit(player: Player, classmateId: string)
	local plan = HangoutData[classmateId]
	if plan == nil or not PartyService.isLoaded(player) then
		return
	end
	local points = BondsService.get(player, classmateId)
	if Party.canRecruit(PartyService.get(player), classmateId, points) then
		if not Party.unlocked(Classmates[classmateId], bossCleared(player)) then
			return -- safety net: a locked classmate never gets Bond, but don't recruit early either
		end
		DialogueService.begin(player, plan.recruit, function(p: Player)
			PartyService.add(p, classmateId)
		end)
	end
end

-- Plays the breakthrough scene if they're ready to evolve. Their Echo evolves when it's played to the end.
local function maybeEvolve(player: Player, classmateId: string)
	local plan = HangoutData[classmateId]
	local mate = Classmates[classmateId]
	if plan == nil or plan.breakthrough == nil or not PartyService.isLoaded(player) then
		return
	end
	local joined = Party.has(PartyService.get(player), classmateId)
	local points = BondsService.get(player, classmateId)
	if Evolution.ready(mate, joined, points, DialogueService.getFlags(player)) then
		DialogueService.begin(player, plan.breakthrough, function(p: Player)
			DialogueService.setFlag(p, Evolution.flag(classmateId))
			p:SetAttribute("Evolved", Evolution.encode(Classmates, DialogueService.getFlags(p)))
		end)
	end
end

-- After any talk: recruit them, or evolve their Echo, whichever they're ready for.
local function afterTalk(player: Player, classmateId: string)
	maybeRecruit(player, classmateId)
	maybeEvolve(player, classmateId)
end

local function finishHangout(player: Player, classmateId: string, scene: string)
	DialogueService.setFlag(player, Hangouts.seenFlag(scene))
	local calendar = CalendarService.get(player)
	if calendar and calendar.block == Hangouts.HANGOUT_BLOCK then
		CalendarService.set(player, Calendar.advance(calendar))
	end
	afterTalk(player, classmateId)
end

local function onTalk(player: Player, classmateId: any)
	if type(classmateId) ~= "string" then
		return
	end
	local plan = HangoutData[classmateId]
	if plan == nil then
		return
	end
	local now = os.clock()
	if lastTalk[player] and now - lastTalk[player] < TALK_COOLDOWN then
		return
	end
	lastTalk[player] = now

	local calendar = CalendarService.get(player)
	local spot = spotFor(player, classmateId)
	if calendar == nil or spot == nil or not isNear(player, spot) then
		return
	end
	if player:GetAttribute("InQuiz") == true or DialogueService.isTalking(player) then
		return
	end

	local joined = PartyService.isLoaded(player) and Party.has(PartyService.get(player), classmateId)
	-- Busy until a world boss is beaten (Priya). Anyone who already joined stays available.
	local locked = not joined and not Party.unlocked(Classmates[classmateId], bossCleared(player))
	local pick = Hangouts.pick(plan, calendar.block, DialogueService.getFlags(player), joined, locked)
	if locked then
		DialogueService.begin(player, pick.dialogue)
		return
	end
	if pick.isHangout then
		local scene = pick.dialogue
		DialogueService.begin(player, scene, function(p: Player)
			finishHangout(p, classmateId, scene)
		end)
	else
		DialogueService.begin(player, pick.dialogue, function(p: Player)
			afterTalk(p, classmateId)
		end)
	end
end

function HangoutService.start(remotes: Folder)
	local talkTo = Instance.new("RemoteEvent")
	talkTo.Name = "TalkTo"
	talkTo.Parent = remotes
	talkTo.OnServerEvent:Connect(onTalk)

	-- No moving time on mid-conversation (the talk uses up the block itself when it ends).
	CalendarService.addAdvanceGuard(DialogueService.isTalking)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastTalk[player] = nil
	end)

	-- Who has evolved, for the party panel. Read straight from the save's dialogue flags.
	local function onPlayerAdded(player: Player)
		local saved = SaveService.load(player)
		if player.Parent ~= nil then
			player:SetAttribute("Evolved", Evolution.encode(Classmates, Dialogue.flagsFromSave(saved.flags)))
		end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return HangoutService
