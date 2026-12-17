--!strict
-- The player's gear (see Logic/Gear). Saved as the "gear" section.
-- Later steps hook in here: CombatService reads GearService.totals, drops, the gear stand
-- and side Bond gifts call GearService.give, and the equip screen calls GearService.equip.
-- The HUD reads player attributes: "GearOwned" (Gear.encode), "Weapon" and "Charm".
--
-- Remotes:
--   GearTap (client -> server, RemoteEvent): (gearId). Equips an owned piece, or takes it off if it's on.
--   GearStandOpen (server -> client): (view) when the player uses the hub gear stand's prompt.
--   GearStandBuy (client -> server, RemoteFunction): (gearId) -> (view, message?). Buys one piece.
--     The server checks you're standing at the stand (the part named "GearStand" under Workspace.Hub).
-- view = { marks, listings = { { id, name, blurb, slot, price, owned } } }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Logic.Gear)
local GearData = require(ReplicatedStorage.Shared.Data.Gear)
local SaveService = require(script.Parent.SaveService)
local WalletService = require(script.Parent.WalletService)

local GearService = {}

local states: { [Player]: Gear.State } = {}

local RANGE = 14 -- studs from the stand; a bit more than the prompt so lag doesn't refuse a fair buy
local MESSAGES = {
	["not enough Marks"] = "Not enough Marks. Win some fights in the Underside!",
	["owned"] = "You already have that one.",
	["not for sale"] = "That's not on the stand.",
}
local stand: BasePart? = nil

local function publish(player: Player, state: Gear.State)
	states[player] = state
	player:SetAttribute("GearOwned", Gear.encode(state))
	player:SetAttribute("Weapon", state.weapon)
	player:SetAttribute("Charm", state.charm)
end

-- The player's gear, or nil before their save loads.
function GearService.get(player: Player): Gear.State?
	return states[player]
end

-- What their equipped gear adds in a fight. All zero before the save loads.
function GearService.totals(player: Player): Gear.Totals
	return Gear.totals(states[player] or Gear.new(), GearData)
end

-- Gives a piece. Returns true if it was new to them.
function GearService.give(player: Player, id: string): boolean
	local now = states[player]
	if now == nil then
		return false
	end
	local after, isNew = Gear.give(now, GearData, id)
	if isNew then
		publish(player, after)
	end
	return isNew
end

-- Equips an owned piece. Returns false if they don't own it.
function GearService.equip(player: Player, id: string): boolean
	local now = states[player]
	local after = if now then Gear.equip(now, GearData, id) else nil
	if after == nil then
		return false
	end
	publish(player, after)
	return true
end

function GearService.unequip(player: Player, slot: string)
	local now = states[player]
	if now then
		publish(player, Gear.unequip(now, slot))
	end
end

local function standView(player: Player)
	local state = states[player] or Gear.new()
	local listings = {}
	for _, def in Gear.forSale(GearData) do
		table.insert(listings, {
			id = def.id,
			name = def.name,
			blurb = def.blurb,
			slot = def.slot,
			price = def.price,
			owned = Gear.owns(state, def.id),
		})
	end
	return { marks = WalletService.get(player) or 0, listings = listings }
end

local function atStand(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local s = stand
	return s ~= nil
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - s.Position).Magnitude <= RANGE
end

-- Puts a "Buy gear" prompt on the hub's GearStand part. Waits a little in case the map streams in.
local function setUpStand(openRemote: RemoteEvent)
	local hub = workspace:WaitForChild("Hub", 10)
	local found = hub and hub:FindFirstChild("GearStand", true)
	if found == nil or not found:IsA("BasePart") then
		warn("[Afterbell] No GearStand part under Workspace.Hub, so there's no gear stand")
		return
	end
	stand = found
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buy gear"
	prompt.ObjectText = "Gear stand"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = found
	prompt.Triggered:Connect(function(player: Player)
		openRemote:FireClient(player, standView(player))
	end)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	publish(player, Gear.fromSave(saved.gear, GearData))
end

function GearService.start(remotes: Folder)
	local tapRemote = Instance.new("RemoteEvent")
	tapRemote.Name = "GearTap"
	tapRemote.Parent = remotes
	tapRemote.OnServerEvent:Connect(function(player: Player, id: any)
		local now = states[player]
		if now == nil or type(id) ~= "string" then
			return
		end
		local after = Gear.toggle(now, GearData, id)
		if after then
			publish(player, after)
		end
	end)

	local openRemote = Instance.new("RemoteEvent")
	openRemote.Name = "GearStandOpen"
	openRemote.Parent = remotes
	local buyRemote = Instance.new("RemoteFunction")
	buyRemote.Name = "GearStandBuy"
	buyRemote.Parent = remotes
	buyRemote.OnServerInvoke = function(player: Player, id: any)
		if not atStand(player) then
			return standView(player), "Walk back to the gear stand to buy."
		end
		local marks = WalletService.get(player)
		local state = states[player]
		if marks == nil or state == nil or type(id) ~= "string" then
			return standView(player), "The stand is still setting up. Try again in a sec."
		end
		local ok, newMarks, newState, reason = Gear.buy(marks, state, GearData, id)
		if not ok then
			return standView(player), MESSAGES[reason or ""] or "The stand says no."
		end
		WalletService.set(player, newMarks)
		publish(player, newState)
		return standView(player), "Got the " .. GearData[id].name .. "! Equip it from the Gear button."
	end
	task.spawn(setUpStand, openRemote)

	SaveService.register("gear", {
		get = function(player: Player)
			local state = states[player]
			return if state then Gear.toSave(state) else nil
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

return GearService
