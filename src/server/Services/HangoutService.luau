--!strict
-- After school hangouts. Classmates are drawn by each player's own client (NpcController) at the spot
-- for that player's day, since every player has their own calendar. Tapping "Talk" asks the server here.
-- The server checks the player is really near that classmate's spot today, then plays the right talk:
--   After school (once met): a hangout scene. Bond points come from the scene (Heart bonus applies
--   in BondsService). Finishing it marks the scene seen and moves time on to Evening.
--   Any other time: their short chat, which never uses up time.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local CalendarService = require(script.Parent.CalendarService)
local DialogueService = require(script.Parent.DialogueService)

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

local function finishHangout(player: Player, scene: string)
	DialogueService.setFlag(player, Hangouts.seenFlag(scene))
	local calendar = CalendarService.get(player)
	if calendar and calendar.block == Hangouts.HANGOUT_BLOCK then
		CalendarService.set(player, Calendar.advance(calendar))
	end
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

	local pick = Hangouts.pick(plan, calendar.block, DialogueService.getFlags(player))
	if pick.isHangout then
		local scene = pick.dialogue
		DialogueService.begin(player, scene, function(p: Player)
			finishHangout(p, scene)
		end)
	else
		DialogueService.begin(player, pick.dialogue)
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
