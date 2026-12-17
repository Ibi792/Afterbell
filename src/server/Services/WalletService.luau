--!strict
-- The player's Marks (see Logic/Wallet). Saved as the "marks" section.
-- CombatService adds Marks after a won fight; ShopService spends them at the snack machine.
-- The HUD reads the "Marks" player attribute, so there's no remote.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wallet = require(ReplicatedStorage.Shared.Logic.Wallet)
local SaveService = require(script.Parent.SaveService)

local WalletService = {}

local balances: { [Player]: number } = {}

local function publish(player: Player, balance: number)
	balances[player] = balance
	player:SetAttribute("Marks", balance)
end

-- The player's Marks, or nil before their save loads.
function WalletService.get(player: Player): number?
	return balances[player]
end

-- Adds Marks (capped). Does nothing before the save loads.
function WalletService.add(player: Player, amount: number)
	local now = balances[player]
	if now ~= nil then
		publish(player, Wallet.add(now, amount))
	end
end

-- Sets the balance after a purchase (cleaned). Does nothing before the save loads.
function WalletService.set(player: Player, balance: number)
	if balances[player] ~= nil then
		publish(player, Wallet.fromSave(balance))
	end
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	publish(player, Wallet.fromSave(saved.marks))
end

function WalletService.start()
	SaveService.register("marks", {
		get = function(player: Player)
			return balances[player]
		end,
		clear = function(player: Player)
			balances[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return WalletService
