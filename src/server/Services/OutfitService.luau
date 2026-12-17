--!strict
-- Outfits (Logic/Wardrobe, Data/Outfits). Saved as the "outfit" section (the id you chose).
-- Unlocks come from side Bond ranks, checked every time, so the saved choice is kept as-is and only
-- worn while it's unlocked (Bond points may load after this does).
-- Placeholder look: a scarf in the outfit's colors welded to your torso, seen by everyone. Isaac's art
-- replaces wearOn() later.
-- Player attributes: "Outfit" (what you're wearing) and "OutfitsUnlocked" ("A,B").
--
-- Remotes:
--   OutfitTap (client -> server, RemoteEvent): (outfitId). Wears an unlocked outfit, or takes it off.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wardrobe = require(ReplicatedStorage.Shared.Logic.Wardrobe)
local Outfits = require(ReplicatedStorage.Shared.Data.Outfits)
local SideBondDefs = require(ReplicatedStorage.Shared.Data.SideBonds)
local SaveService = require(script.Parent.SaveService)
local SideBondService = require(script.Parent.SideBondService)

local OutfitService = {}

local chosen: { [Player]: string? } = {}
local loaded: { [Player]: boolean } = {}

local PIECE = "OutfitScarf"

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function weldPart(
	parent: Model,
	torso: BasePart,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3
)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.Fabric
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CFrame = torso.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = torso
	weld.Part1 = part
	weld.Parent = part
	part.Parent = parent
end

-- Puts the outfit's scarf on a character (or takes it off when `outfit` is nil).
local function wearOn(character: Model, outfit: any?)
	local old = character:FindFirstChild(PIECE)
	if old then
		old:Destroy()
	end
	if outfit == nil then
		return
	end
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if torso == nil or not torso:IsA("BasePart") then
		return
	end
	local holder = Instance.new("Model")
	holder.Name = PIECE
	local size = torso.Size
	-- A band around the neck, and a tail hanging down the front.
	weldPart(
		holder,
		torso,
		"Band",
		Vector3.new(size.X * 0.7, 0.35, size.Z + 0.15),
		CFrame.new(0, size.Y / 2 - 0.1, 0),
		rgb(outfit.color)
	)
	weldPart(
		holder,
		torso,
		"Tail",
		Vector3.new(0.35, size.Y * 0.55, 0.12),
		CFrame.new(-size.X * 0.2, size.Y * 0.15, -size.Z / 2 - 0.08),
		rgb(outfit.trim)
	)
	holder.Parent = character
end

local function refresh(player: Player)
	if not loaded[player] then
		return
	end
	local ranks = SideBondService.ranks(player)
	local unlocked = Wardrobe.unlocked(Outfits, ranks)
	local worn = Wardrobe.worn(Outfits, ranks, chosen[player])
	player:SetAttribute("OutfitsUnlocked", table.concat(unlocked, ","))
	player:SetAttribute("Outfit", worn)
	if player.Character then
		wearOn(player.Character, Wardrobe.find(Outfits, worn))
	end
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	chosen[player] = if type(saved.outfit) == "string" then saved.outfit else nil
	loaded[player] = true
	player.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("UpperTorso", 5)
		refresh(player)
	end)
	for id in SideBondDefs do
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(function()
			refresh(player)
		end)
	end
	refresh(player)
end

function OutfitService.start(remotes: Folder)
	local tapRemote = Instance.new("RemoteEvent")
	tapRemote.Name = "OutfitTap"
	tapRemote.Parent = remotes
	tapRemote.OnServerEvent:Connect(function(player: Player, id: any)
		if not loaded[player] then
			return
		end
		local ranks = SideBondService.ranks(player)
		local current = Wardrobe.worn(Outfits, ranks, chosen[player])
		local ok, after = Wardrobe.tap(Outfits, ranks, current, id)
		if ok then
			chosen[player] = after
			refresh(player)
		end
	end)

	SaveService.register("outfit", {
		get = function(player: Player)
			return if loaded[player] then chosen[player] or "" else nil
		end,
		clear = function(player: Player)
			chosen[player] = nil
			loaded[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return OutfitService
