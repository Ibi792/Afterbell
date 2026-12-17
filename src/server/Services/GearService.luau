--!strict
-- The player's gear (see Logic/Gear). Saved as the "gear" section.
-- Later steps hook in here: CombatService reads GearService.totals, drops, the gear stand
-- and side Bond gifts call GearService.give, and the equip screen calls GearService.equip.
-- The HUD reads player attributes: "GearOwned" (Gear.encode), "Weapon" and "Charm".
--
-- Remotes:
--   GearTap (client -> server, RemoteEvent): (gearId). Equips an owned piece, or takes it off if it's on.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Logic.Gear)
local GearData = require(ReplicatedStorage.Shared.Data.Gear)
local SaveService = require(script.Parent.SaveService)

local GearService = {}

local states: { [Player]: Gear.State } = {}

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
