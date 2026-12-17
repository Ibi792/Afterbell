--!strict
-- Owns each player's Bond points with classmates and side Bonds (Data/SideBonds) on the server.
-- Saved as the "bonds" section.
-- Dialogue (and later hangouts) call BondsService.gain. Heart rank boosts every gain.
-- Current points are mirrored to player attributes ("Bond_Juno") so UI can read them later.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bonds = require(ReplicatedStorage.Shared.Logic.Bonds)
local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local SideBondDefs = require(ReplicatedStorage.Shared.Data.SideBonds)
local SaveService = require(script.Parent.SaveService)
local StatsService = require(script.Parent.StatsService)

local BondsService = {}

export type GainResult = {
	classmate: string,
	gained: number,
	points: number,
	rank: number,
	rankedUp: boolean,
}

local states: { [Player]: { [string]: number } } = {}

-- Classmates and side Bonds both have Bond points.
local function isBondId(id: any): boolean
	return type(id) == "string" and (Classmates[id] ~= nil or SideBondDefs[id] ~= nil)
end

local function mirror(player: Player, id: string, points: number)
	player:SetAttribute("Bond_" .. id, points)
end

function BondsService.get(player: Player, id: string): number
	local state = states[player]
	return if state then state[id] or 0 else 0
end

-- Adds Bond points with a classmate. Returns nil if the player isn't loaded or the id is unknown.
function BondsService.gain(player: Player, id: string, basePoints: number): GainResult?
	local state = states[player]
	if state == nil or not isBondId(id) then
		return nil
	end
	local stats = StatsService.get(player)
	local heart = if stats then Stats.rankOf(stats, "Heart") else 0
	local before = state[id] or 0
	local after, rankedUp = Bonds.add(before, basePoints, heart)
	state[id] = after
	mirror(player, id, after)
	return {
		classmate = id,
		gained = after - before,
		points = after,
		rank = Bonds.rankFor(after, Bonds.SLICE_MAX_RANK),
		rankedUp = rankedUp,
	}
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	local state = {}
	if type(saved.bonds) == "table" then
		for id, points in saved.bonds do
			if isBondId(id) and type(points) == "number" then
				state[id] = points
			end
		end
	end
	states[player] = state
	for id, points in state do
		mirror(player, id, points)
	end
end

function BondsService.start()
	SaveService.register("bonds", {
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

return BondsService
