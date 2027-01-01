--!strict
-- Plays the main story's beats (Logic/Story.BEATS) once per save, when their moment comes.
-- Juno's "You heard it too" scene as soon as the player has an Echo, Juno after the Lonely Jukebox, Priya
-- with Ms. Hale's Focus Plan after The Final Exam, and the Act 1 ending once The Critic is beaten and
-- you're back in the hub. Saves from before a beat existed get it on their next join. A beat counts as seen once its dialogue sets its flag (the
-- last node does), so leaving halfway plays it again next time.
-- Waits politely: never during a talk, a quiz, or a fight.
-- Also mirrors which beats have happened to the "StorySeen" player attribute (Story.encodeSeen), so the
-- client can grey out townspeople (NpcController) and change the hub (StoryHubController).
-- Keeps the day each beat happened on (the "story" save section), for beats that wait a day: the Act 2
-- opener plays on any day after the Act 1 ending.
-- Act 3's rally scenes (one a day, side Bond friends at rank 3 or higher) read the side Bond ranks.
-- Saturday night only starts from its button: the "SaturdayReady" attribute (how many friends said yes,
-- or nil) tells the calendar HUD to show I'M READY, and the StartSaturday remote asks to begin. The
-- server checks it's really open, sets the shout and crowd flags, plays the scene, then ends the Evening.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Story = require(ReplicatedStorage.Shared.Logic.Story)
local DialogueService = require(script.Parent.DialogueService)
local EchoService = require(script.Parent.EchoService)
local CalendarService = require(script.Parent.CalendarService)
local SaveService = require(script.Parent.SaveService)
local SideBondService = require(script.Parent.SideBondService)

local StoryService = {}

local RETRY = 1.5 -- seconds between checks while a beat waits for its moment
local watching: { [Player]: boolean } = {}
local seenOn: { [Player]: { [string]: number } } = {}

local function busy(player: Player): boolean
	return DialogueService.isTalking(player)
		or player:GetAttribute("InQuiz") == true
		or player:GetAttribute("Battle") ~= nil
		or player:GetAttribute("InUnderside") == true
end

local function cleared(player: Player): { [number]: boolean }
	return Story.decodeCleared(player:GetAttribute("BossesCleared"))
end

-- Today and the days beats happened on, after noting today for any beat that just happened.
-- nil until the save and the calendar have loaded.
local function clock(player: Player, flags: { [string]: boolean }): Story.Clock?
	local calendar = CalendarService.get(player)
	local days = seenOn[player]
	if calendar == nil or days == nil or player.Parent == nil then
		return nil
	end
	local stamped = Story.stamp(flags, days, calendar.day)
	seenOn[player] = stamped
	return { day = calendar.day, seenOn = stamped }
end

-- Whether Saturday night can start right now, with today's clock. Also keeps the attribute in step.
local function saturdayOpen(player: Player, flags: { [string]: boolean }, now: Story.Clock?): boolean
	local calendar = CalendarService.get(player)
	local open = Story.saturdayOpen(flags, now, if calendar then calendar.block else nil)
	local count = if open then #Story.rallied(flags, SideBondService.ranks(player)) else nil
	player:SetAttribute("SaturdayReady", count)
	return open
end

-- The I'M READY button. Plays the scene once; finishing it ends the Evening (straight to tomorrow).
local function startSaturday(player: Player)
	if busy(player) then
		return
	end
	local flags = DialogueService.getFlags(player)
	if not saturdayOpen(player, flags, clock(player, flags)) then
		return
	end
	local rallied = Story.rallied(flags, SideBondService.ranks(player))
	for _, flag in Story.shoutFlags(flags, SideBondService.ranks(player)) do
		DialogueService.setFlag(player, flag)
	end
	for _, flag in Story.crowdFlags(#rallied) do
		DialogueService.setFlag(player, flag)
	end
	DialogueService.begin(player, "SaturdayNight", function(who: Player)
		who:SetAttribute("SaturdayReady", nil)
		local state = CalendarService.get(who)
		if state and state.block == "Evening" then
			CalendarService.set(who, Calendar.advance(state))
		end
	end)
end

local function watch(player: Player)
	if watching[player] then
		return
	end
	watching[player] = true
	local saved = SaveService.load(player)
	if player.Parent == nil then
		watching[player] = nil
		return -- left while loading
	end
	seenOn[player] = Story.fromSave(saved.story).seenOn
	while player.Parent ~= nil do
		local flags = DialogueService.getFlags(player)
		player:SetAttribute("StorySeen", Story.encodeSeen(flags))
		local now = clock(player, flags)
		saturdayOpen(player, flags, now)
		if not Story.anyLeft(flags) then
			break -- every beat has played
		end
		local beat = Story.nextBeat(
			flags,
			EchoService.get(player) ~= nil,
			cleared(player),
			now,
			SideBondService.ranks(player)
		)
		if beat and not busy(player) then
			-- begin() says no until the flags have loaded, so this also waits for the save.
			DialogueService.begin(player, beat.dialogue)
		end
		task.wait(RETRY)
	end
	watching[player] = nil
end

function StoryService.start(remotes: Folder)
	local startRemote = Instance.new("RemoteEvent")
	startRemote.Name = "StartSaturday"
	startRemote.Parent = remotes
	startRemote.OnServerEvent:Connect(startSaturday)
	-- Right after the day 1 pick: start the scene at once, so it comes before the Morning quiz.
	EchoService.onPicked(function(player: Player)
		local flags = DialogueService.getFlags(player)
		local beat = Story.nextBeat(flags, true, cleared(player), clock(player, flags))
		if beat and not busy(player) then
			DialogueService.begin(player, beat.dialogue)
		end
	end)
	SaveService.register("story", {
		get = function(player: Player)
			local days = seenOn[player]
			return if days then { seenOn = days } else nil
		end,
		clear = function(player: Player)
			seenOn[player] = nil
		end,
	})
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
