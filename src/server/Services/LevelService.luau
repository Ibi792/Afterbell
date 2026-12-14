--!strict
-- The player's Echo level (see Logic/Levels). Saved as the "level" section.
-- CombatService reads the level when a fight starts and calls award() when the party wins.
--
-- The HUD reads these player attributes, so there's no remote:
--   Level (number), LevelXp (XP into this level), LevelNext (XP this level needs, 0 at the cap)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Levels = require(ReplicatedStorage.Shared.Logic.Levels)
local SaveService = require(script.Parent.SaveService)

local LevelService = {}

local states: { [Player]: Levels.State } = {}

local function publish(player: Player, state: Levels.State)
	local into, needed = Levels.progress(state)
	player:SetAttribute("Level", state.level)
	player:SetAttribute("LevelXp", into)
	player:SetAttribute("LevelNext", needed)
end

-- The player's level (1 if their save hasn't loaded yet).
function LevelService.level(player: Player): number
	local state = states[player]
	return if state then state.level else 1
end

-- Gives XP and levels up. Returns what happened, or nil if the player's save isn't loaded.
function LevelService.award(player: Player, xp: number): Levels.Gain?
	local state = states[player]
	if state == nil then
		return nil
	end
	local nextState, gain = Levels.add(state, xp)
	states[player] = nextState
	publish(player, nextState)
	return gain
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	local state = Levels.fromSave(saved.level)
	states[player] = state
	publish(player, state)
end

function LevelService.start()
	SaveService.register("level", {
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

return LevelService
