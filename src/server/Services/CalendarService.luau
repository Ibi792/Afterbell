--!strict
-- Owns each player's calendar on the server. Clients ask to advance; the server decides.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local SaveService = require(script.Parent.SaveService)

local CalendarService = {}

local states: { [Player]: Calendar.State } = {}
local remotes: Folder
local calendarChanged: RemoteEvent
local requestAdvance: RemoteEvent

local ADVANCE_COOLDOWN = 1 -- seconds, stops button spam
local lastAdvance: { [Player]: number } = {}

-- Other services can listen for calendar changes and hold time still (e.g. during the Morning quiz).
local listeners: { (Player, Calendar.State) -> () } = {}
local advanceGuards: { (Player) -> boolean } = {}

local function publish(player: Player)
	local state = states[player]
	if state then
		calendarChanged:FireClient(player, state, Calendar.label(state), Calendar.canEnterUnderside(state))
		for _, listener in listeners do
			task.spawn(listener, player, state)
		end
	end
end

-- Called with (player, state) whenever a player's calendar is sent to them (join, change, refresh).
function CalendarService.onChanged(listener: (Player, Calendar.State) -> ())
	table.insert(listeners, listener)
end

-- A guard returns true to stop the player moving time forward right now.
function CalendarService.addAdvanceGuard(guard: (Player) -> boolean)
	table.insert(advanceGuards, guard)
end

function CalendarService.get(player: Player): Calendar.State?
	return states[player]
end

function CalendarService.set(player: Player, state: Calendar.State)
	states[player] = state
	publish(player)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return -- left while loading
	end
	local state = Calendar.new()
	if type(saved.calendar) == "table" then
		state = saved.calendar
	end
	states[player] = state
	publish(player)
end

local function onRequestAdvance(player: Player)
	local now = os.clock()
	if lastAdvance[player] and now - lastAdvance[player] < ADVANCE_COOLDOWN then
		return
	end
	lastAdvance[player] = now

	local state = states[player]
	if state == nil or Calendar.isSliceOver(state) then
		return
	end
	for _, guard in advanceGuards do
		if guard(player) then
			return
		end
	end
	CalendarService.set(player, Calendar.advance(state))
end

function CalendarService.start(remoteFolder: Folder)
	remotes = remoteFolder
	calendarChanged = Instance.new("RemoteEvent")
	calendarChanged.Name = "CalendarChanged"
	calendarChanged.Parent = remotes

	requestAdvance = Instance.new("RemoteEvent")
	requestAdvance.Name = "RequestAdvance"
	requestAdvance.Parent = remotes

	-- Clients ask for the current state once their HUD is ready, avoiding a race on join.
	local requestState = Instance.new("RemoteEvent")
	requestState.Name = "RequestCalendar"
	requestState.Parent = remotes
	requestState.OnServerEvent:Connect(publish)

	SaveService.register("calendar", {
		get = function(player: Player)
			return states[player]
		end,
		clear = function(player: Player)
			states[player] = nil
			lastAdvance[player] = nil
		end,
	})

	requestAdvance.OnServerEvent:Connect(onRequestAdvance)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return CalendarService
