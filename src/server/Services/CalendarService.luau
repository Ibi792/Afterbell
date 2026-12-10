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

local function publish(player: Player)
	local state = states[player]
	if state then
		calendarChanged:FireClient(player, state, Calendar.label(state), Calendar.canEnterUnderside(state))
	end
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
	local state = Calendar.new()
	if saved and saved.calendar then
		state = saved.calendar
	end
	states[player] = state
	publish(player)
end

local function onPlayerRemoving(player: Player)
	local state = states[player]
	if state then
		SaveService.save(player, { calendar = state })
	end
	states[player] = nil
	lastAdvance[player] = nil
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

	requestAdvance.OnServerEvent:Connect(onRequestAdvance)
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	game:BindToClose(function()
		for player, state in states do
			SaveService.save(player, { calendar = state })
		end
	end)
end

return CalendarService
