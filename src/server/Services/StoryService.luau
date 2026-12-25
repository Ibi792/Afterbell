--!strict
-- Plays the main story's beats (Logic/Story.BEATS) once per save, when their moment comes.
-- Juno's "You heard it too" scene as soon as the player has an Echo, Juno after the Lonely Jukebox, Priya
-- with Ms. Hale's Focus Plan after The Final Exam, and the Act 1 ending once The Critic is beaten and
-- you're back in the hub. Saves from before a beat existed get it on their next join. A beat counts as seen once its dialogue sets its flag (the
-- last node does), so leaving halfway plays it again next time.
-- Waits politely: never during a talk, a quiz, or a fight.
-- Also mirrors which beats have happened to the "StorySeen" player attribute (Story.encodeSeen), so the
-- client can grey out townspeople (NpcController).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Story = require(ReplicatedStorage.Shared.Logic.Story)
local DialogueService = require(script.Parent.DialogueService)
local EchoService = require(script.Parent.EchoService)

local StoryService = {}

local RETRY = 1.5 -- seconds between checks while a beat waits for its moment
local watching: { [Player]: boolean } = {}

local function busy(player: Player): boolean
	return DialogueService.isTalking(player)
		or player:GetAttribute("InQuiz") == true
		or player:GetAttribute("Battle") ~= nil
		or player:GetAttribute("InUnderside") == true
end

local function cleared(player: Player): { [number]: boolean }
	return Story.decodeCleared(player:GetAttribute("BossesCleared"))
end

local function watch(player: Player)
	if watching[player] then
		return
	end
	watching[player] = true
	while player.Parent ~= nil do
		local flags = DialogueService.getFlags(player)
		player:SetAttribute("StorySeen", Story.encodeSeen(flags))
		if not Story.anyLeft(flags) then
			break -- every beat has played
		end
		local beat = Story.nextBeat(flags, EchoService.get(player) ~= nil, cleared(player))
		if beat and not busy(player) then
			-- begin() says no until the flags have loaded, so this also waits for the save.
			DialogueService.begin(player, beat.dialogue)
		end
		task.wait(RETRY)
	end
	watching[player] = nil
end

function StoryService.start()
	-- Right after the day 1 pick: start the scene at once, so it comes before the Morning quiz.
	EchoService.onPicked(function(player: Player)
		local beat = Story.nextBeat(DialogueService.getFlags(player), true, cleared(player))
		if beat and not busy(player) then
			DialogueService.begin(player, beat.dialogue)
		end
	end)
	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(watch, player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		watching[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(watch, player)
	end
end

return StoryService
