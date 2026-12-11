--!strict
-- Owns each player's social stats on the server. Other services (quiz, hangouts) call StatsService.gain.
-- Saved in the same blob as the calendar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local SaveService = require(script.Parent.SaveService)

local StatsService = {}

local states: { [Player]: Stats.State } = {}
local statsChanged: RemoteEvent

-- Dev tools: in Studio, or for the experience owner on the test place, tapping a stat adds a point.
-- Lets Isaac try rank-ups before the Morning quiz exists. Remove once the quiz gives points.
local DEV_COOLDOWN = 0.25
local lastDevGain: { [Player]: number } = {}

local function publish(player: Player, rankedUp: Stats.StatName?)
	local state = states[player]
	if state then
		statsChanged:FireClient(player, state, rankedUp)
	end
end

function StatsService.get(player: Player): Stats.State?
	return states[player]
end

-- Adds points to a stat. Returns the gain result, or nil if the player isn't loaded.
function StatsService.gain(player: Player, stat: Stats.StatName, points: number): Stats.GainResult?
	local state = states[player]
	if state == nil then
		return nil
	end
	local result = Stats.gain(state, stat, points)
	states[player] = result.state
	publish(player, if result.rankedUp then stat else nil)
	return result
end

local function canUseDevTools(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end

local function onDevGain(player: Player, stat: any)
	if not canUseDevTools(player) or not Stats.isValid(stat) then
		return
	end
	local now = os.clock()
	if lastDevGain[player] and now - lastDevGain[player] < DEV_COOLDOWN then
		return
	end
	lastDevGain[player] = now
	StatsService.gain(player, stat, 1)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return -- left while loading
	end
	states[player] = Stats.fromSave(saved.stats)
	player:SetAttribute("DevTools", canUseDevTools(player))
	publish(player)
end

function StatsService.start(remotes: Folder)
	statsChanged = Instance.new("RemoteEvent")
	statsChanged.Name = "StatsChanged"
	statsChanged.Parent = remotes

	local requestStats = Instance.new("RemoteEvent")
	requestStats.Name = "RequestStats"
	requestStats.Parent = remotes
	requestStats.OnServerEvent:Connect(function(player: Player)
		publish(player)
	end)

	local devGain = Instance.new("RemoteEvent")
	devGain.Name = "DevStatGain"
	devGain.Parent = remotes
	devGain.OnServerEvent:Connect(onDevGain)

	SaveService.register("stats", {
		get = function(player: Player)
			return states[player]
		end,
		clear = function(player: Player)
			states[player] = nil
			lastDevGain[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return StatsService
