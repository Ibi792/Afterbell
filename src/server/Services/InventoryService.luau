--!strict
-- The player's item bag (see Logic/Inventory). Saved as the "items" section.
-- CombatService hands a copy to each battle and writes back what's left after every round.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Inventory = require(ReplicatedStorage.Shared.Logic.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local SaveService = require(script.Parent.SaveService)

local InventoryService = {}

local bags: { [Player]: Inventory.State } = {}

-- A copy of the player's bag (empty if not loaded yet).
function InventoryService.get(player: Player): Inventory.State
	return table.clone(bags[player] or {})
end

function InventoryService.isLoaded(player: Player): boolean
	return bags[player] ~= nil
end

-- Replaces the bag (cleaned, so a bad table can't sneak in).
function InventoryService.set(player: Player, bag: Inventory.State)
	if bags[player] ~= nil then
		bags[player] = Inventory.fromSave(bag, Items)
	end
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	bags[player] = Inventory.fromSave(saved.items, Items)
end

function InventoryService.start()
	SaveService.register("items", {
		get = function(player: Player)
			return bags[player]
		end,
		clear = function(player: Player)
			bags[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return InventoryService
