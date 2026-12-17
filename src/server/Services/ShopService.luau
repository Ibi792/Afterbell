--!strict
-- The hub snack machine. Puts a "Buy snacks" prompt on the hub part named "SnackMachine" (the greybox
-- builds one in the hallway; Isaac's Studio map just needs a part with that name somewhere under Hub).
-- Prices are Data/Shop, the rules are Logic/Shop. Spends Marks (WalletService), fills the bag (InventoryService).
--
-- Remotes:
--   ShopOpen (server -> client): (view) when the player triggers the prompt. Opens the menu.
--   ShopBuy (client -> server, RemoteFunction): (itemId) -> (view, message?). Buys one. The server checks
--     you're standing at the machine, so a far-away client can't shop.
-- view = { marks, listings = { { item, name, blurb, price, count, max } } }

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require(ReplicatedStorage.Shared.Logic.Shop)
local ShopData = require(ReplicatedStorage.Shared.Data.Shop)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Inventory = require(ReplicatedStorage.Shared.Logic.Inventory)
local InventoryService = require(script.Parent.InventoryService)
local WalletService = require(script.Parent.WalletService)
local SideBondService = require(script.Parent.SideBondService)

local ShopService = {}

local RANGE = 14 -- studs from the machine; a bit more than the prompt so lag doesn't refuse a fair buy
local MESSAGES = {
	["not enough Marks"] = "Not enough Marks. Win some fights in the Underside!",
	["bag full"] = "Your bag can't hold any more of those.",
	["not for sale"] = "That's not in the machine.",
}

local machine: BasePart? = nil

-- This player's prices (Pip's discount perk).
local function pricesFor(player: Player): { [string]: number }
	return Shop.prices(ShopData, SideBondService.perkTotal(player, "shopDiscount"))
end

local function view(player: Player)
	local bag = InventoryService.get(player)
	local prices = pricesFor(player)
	local listings = {}
	for _, l in ShopData do
		local def = Items[l.item]
		table.insert(listings, {
			item = l.item,
			name = def.name,
			blurb = def.blurb,
			price = prices[l.item],
			count = Inventory.count(bag, l.item),
			max = def.maxStack,
		})
	end
	return { marks = WalletService.get(player) or 0, listings = listings }
end

local function atMachine(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local m = machine
	return m ~= nil
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - m.Position).Magnitude <= RANGE
end

function ShopService.start(remotes: Folder)
	local openRemote = Instance.new("RemoteEvent")
	openRemote.Name = "ShopOpen"
	openRemote.Parent = remotes
	local buyRemote = Instance.new("RemoteFunction")
	buyRemote.Name = "ShopBuy"
	buyRemote.Parent = remotes

	buyRemote.OnServerInvoke = function(player: Player, itemId: any)
		if not atMachine(player) then
			return view(player), "Walk back to the snack machine to buy."
		end
		local marks = WalletService.get(player)
		if marks == nil or not InventoryService.isLoaded(player) or type(itemId) ~= "string" then
			return view(player), "The machine is still waking up. Try again in a sec."
		end
		local ok, newMarks, newBag, reason =
			Shop.buy(marks, InventoryService.get(player), itemId, pricesFor(player), Items)
		if not ok then
			return view(player), MESSAGES[reason or ""] or "The machine says no."
		end
		WalletService.set(player, newMarks)
		InventoryService.set(player, newBag)
		return view(player), "Got a " .. Items[itemId].name .. "!"
	end

	-- WorldBuilder builds the hub before this starts. Isaac's map may stream in, so wait a little.
	local hub = workspace:WaitForChild("Hub", 10)
	local found = hub and hub:FindFirstChild("SnackMachine", true)
	if found == nil or not found:IsA("BasePart") then
		warn("[Afterbell] No SnackMachine part under Workspace.Hub, so there's no snack machine")
		return
	end
	machine = found
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buy snacks"
	prompt.ObjectText = "Snack machine"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = found
	prompt.Triggered:Connect(function(player: Player)
		openRemote:FireClient(player, view(player))
	end)
end

return ShopService
