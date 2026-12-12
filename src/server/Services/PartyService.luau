--!strict
-- Owns each player's night party (classmates who've joined for the Underside). Saved as the "party" section.
-- Mirrored to the "Party" player attribute ("Juno,Theo") so the HUD can show the list.
-- HangoutService adds someone when their recruit scene ends.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = require(ReplicatedStorage.Shared.Logic.Party)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local SaveService = require(script.Parent.SaveService)

local PartyService = {}

local states: { [Player]: Party.State } = {}

local function mirror(player: Player)
	local state = states[player]
	if state then
		player:SetAttribute("Party", Party.toAttribute(state))
	end
end

-- The player's party (empty if not loaded yet).
function PartyService.get(player: Player): Party.State
	return states[player] or Party.new()
end

function PartyService.isLoaded(player: Player): boolean
	return states[player] ~= nil
end

-- Adds a classmate to the party. Returns true if they joined.
function PartyService.add(player: Player, id: string): boolean
	local state = states[player]
	if state == nil or Classmates[id] == nil then
		return false
	end
	local nextState = Party.add(state, id)
	if #nextState == #state then
		return false
	end
	states[player] = nextState
	mirror(player)
	return true
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	states[player] = Party.fromSave(saved.party, Classmates)
	mirror(player)
end

function PartyService.start()
	SaveService.register("party", {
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

return PartyService
