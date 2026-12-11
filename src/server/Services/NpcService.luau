--!strict
-- Placeholder classmate NPCs: a simple block figure with a name tag and a "Talk" prompt.
-- For now Juno stands on the rooftop so the dialogue system can be tested any time of day.
-- The After school hangouts item will move this to the calendar (block use, rotating spots).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HubBuilder = require(ReplicatedStorage.Shared.Logic.HubBuilder)
local HubLayout = require(ReplicatedStorage.Shared.Data.HubLayout)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local DialogueService = require(script.Parent.DialogueService)

local NpcService = {}

type NpcDef = {
	classmate: string,
	spot: string,
	dialogue: string,
	color: Color3,
}

local NPCS: { NpcDef } = {
	{ classmate = "Juno", spot = "Rooftop", dialogue = "JunoIntro", color = Color3.fromRGB(255, 200, 90) },
}

-- Where a spot's floor is. Uses Isaac's Studio map marker if there is one, else the greybox layout.
local function spotPosition(spotId: string): Vector3?
	local hub = workspace:FindFirstChild("Hub")
	local spots = hub and hub:FindFirstChild("Spots")
	local marker = spots and spots:FindFirstChild(spotId)
	if marker and marker:IsA("BasePart") then
		return marker.Position - Vector3.new(0, marker.Size.Y / 2, 0)
	end
	for _, spot in HubLayout.spots do
		if spot.id == spotId then
			local zone = HubBuilder.findZone(HubLayout, spot.zone)
			local floor = if zone then HubBuilder.heightAt(zone, spot.x, spot.z) else 0
			return Vector3.new(spot.x, floor, spot.z)
		end
	end
	return nil
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	shape: Enum.PartType?
)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

local function build(npc: NpcDef, folder: Folder)
	local mate = Classmates[npc.classmate]
	local floor = spotPosition(npc.spot)
	if mate == nil or floor == nil then
		warn("[NpcService] Can't place", npc.classmate, "at", npc.spot)
		return
	end

	local model = Instance.new("Model")
	model.Name = npc.classmate
	-- Stand a little off the spot label, facing the middle of the map.
	local base = CFrame.lookAt(floor + Vector3.new(0, 0, -3), Vector3.new(0, floor.Y, 0))
	local body = part(model, "Body", Vector3.new(2, 3, 1), base * CFrame.new(0, 2.5, 0), npc.color)
	part(model, "Legs", Vector3.new(2, 1.6, 1), base * CFrame.new(0, 0.8, 0), Color3.fromRGB(60, 60, 80))
	part(
		model,
		"Head",
		Vector3.new(1.6, 1.6, 1.6),
		base * CFrame.new(0, 4.8, 0),
		Color3.fromRGB(240, 220, 200),
		Enum.PartType.Ball
	)
	model.PrimaryPart = body

	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.new(0, 160, 0, 36)
	tag.StudsOffset = Vector3.new(0, 4, 0)
	tag.MaxDistance = 80
	tag.LightInfluence = 0
	tag.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.3
	label.Text = mate.name
	label.Parent = tag

	-- ProximityPrompt shows a big tap button on phones.
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = mate.name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	prompt.Triggered:Connect(function(player: Player)
		DialogueService.begin(player, npc.dialogue)
	end)

	model.Parent = folder
end

function NpcService.start()
	local folder = Instance.new("Folder")
	folder.Name = "Npcs"
	folder.Parent = workspace
	for _, npc in NPCS do
		build(npc, folder)
	end
end

return NpcService
