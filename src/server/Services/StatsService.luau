--!strict
-- Owns each player's social stats on the server. Other services (quiz, hangouts) call StatsService.gain.
-- Saved in the same blob as the calendar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local SaveService = require(script.Parent.SaveService)

local StatsService = {}

local states: { [Player]: Stats.State } = {}
local statsChanged: RemoteEvent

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

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return -- left while loading
	end
	states[player] = Stats.fromSave(saved.stats)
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

	SaveService.register("stats", {
		get = function(player: Player)
			return states[player]
		end,
		clear = function(player: Player)
			states[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return StatsService
