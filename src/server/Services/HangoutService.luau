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

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local Party = require(ReplicatedStorage.Shared.Logic.Party)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local CalendarService = require(script.Parent.CalendarService)
local DialogueService = require(script.Parent.DialogueService)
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

-- Plays the recruit scene if they're ready to join. They join when it's played to the end.
local function maybeRecruit(player: Player, classmateId: string)
	local plan = HangoutData[classmateId]
	if plan == nil or not PartyService.isLoaded(player) then
		return
	end
	local points = BondsService.get(player, classmateId)
	if Party.canRecruit(PartyService.get(player), classmateId, points) then
		DialogueService.begin(player, plan.recruit, function(p: Player)
			PartyService.add(p, classmateId)
		end)
	end
end

local function finishHangout(player: Player, classmateId: string, scene: string)
	DialogueService.setFlag(player, Hangouts.seenFlag(scene))
	local calendar = CalendarService.get(player)
	if calendar and calendar.block == Hangouts.HANGOUT_BLOCK then
		CalendarService.set(player, Calendar.advance(calendar))
	end
	maybeRecruit(player, classmateId)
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
	local pick = Hangouts.pick(plan, calendar.block, DialogueService.getFlags(player), joined)
	if pick.isHangout then
		local scene = pick.dialogue
		DialogueService.begin(player, scene, function(p: Player)
			finishHangout(p, classmateId, scene)
		end)
	else
		DialogueService.begin(player, pick.dialogue, function(p: Player)
			maybeRecruit(p, classmateId)
		end)
	end
end

function HangoutService.start(remotes: Folder)
	local talkTo = Instance.new("RemoteEvent")
	talkTo.Name = "TalkTo"
	talkTo.Parent = remotes
	talkTo.OnServerEvent:Connect(onTalk)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastTalk[player] = nil
	end)
end

return HangoutService
