--!strict
-- Builds the greybox hub out of Parts from Data/HubLayout, adds zone signs, and keeps each
-- player's current zone in a "Zone" attribute (hangouts will check it later).
-- If Workspace already has a model or folder named "Hub" (Isaac's Studio map), building is skipped
-- but zone tracking still runs off the layout data.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HubBuilder = require(ReplicatedStorage.Shared.Logic.HubBuilder)
local HubLayout = require(ReplicatedStorage.Shared.Data.HubLayout)

local WorldBuilder = {}

local ZONE_CHECK_INTERVAL = 0.5 -- seconds

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function material(name: string): Enum.Material
	local ok, value = pcall(function()
		return (Enum.Material :: any)[name]
	end)
	return if ok and value then value else Enum.Material.SmoothPlastic
end

-- Any box spec from the pure builders (HubBuilder, UndersideBuilder).
export type BoxSpec = { name: string, pos: { number }, size: { number }, color: { number }, material: string }

function WorldBuilder.makePart(spec: BoxSpec, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = spec.name
	part.Anchored = true
	part.Locked = true
	part.Size = Vector3.new(spec.size[1], spec.size[2], spec.size[3])
	part.Position = Vector3.new(spec.pos[1], spec.pos[2], spec.pos[3])
	part.Color = rgb(spec.color)
	part.Material = material(spec.material)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Floating text label. Placeholder look; easy to restyle or swap for real signs.
function WorldBuilder.makeSign(parent: Instance, name: string, text: string, pos: Vector3, big: boolean): Part
	local anchor = Instance.new("Part")
	anchor.Name = name
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = pos
	anchor.Parent = parent

	local gui = Instance.new("BillboardGui")
	gui.Size = if big then UDim2.new(0, 240, 0, 56) else UDim2.new(0, 170, 0, 40)
	gui.MaxDistance = if big then 220 else 90
	gui.LightInfluence = 0
	gui.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	label.BackgroundTransparency = 0.2
	label.TextColor3 = Color3.fromRGB(250, 246, 238)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = label
	return anchor
end

local function build()
	local hub = Instance.new("Folder")
	hub.Name = "Hub"

	local zoneFolders: { [string]: Folder } = {}
	for _, zone in HubLayout.zones do
		local folder = Instance.new("Folder")
		folder.Name = zone.id
		folder:SetAttribute("Label", zone.label)
		folder.Parent = hub
		zoneFolders[zone.id] = folder
	end

	for _, spec in HubBuilder.build(HubLayout) do
		WorldBuilder.makePart(spec, zoneFolders[spec.zone] or hub)
	end

	for _, zone in HubLayout.zones do
		if not zone.connector then
			local a = zone.area
			local cx, cz = (a.minX + a.maxX) / 2, (a.minZ + a.maxZ) / 2
			local y = zone.floorY + math.max(zone.wallHeight, 8) + 2
			WorldBuilder.makeSign(zoneFolders[zone.id], "Sign", zone.label, Vector3.new(cx, y, cz), true)
		end
	end

	for _, prop in HubLayout.props do
		if prop.label then
			local zone = HubBuilder.findZone(HubLayout, prop.zone)
			local floor = if zone then HubBuilder.heightAt(zone, prop.x, prop.z) else 0
			local pos = Vector3.new(prop.x, floor + (prop.lift or 0) + prop.h + 3, prop.z)
			WorldBuilder.makeSign(zoneFolders[prop.zone] or hub, prop.name .. "Sign", prop.label, pos, false)
		end
	end

	-- Hangout spots: invisible markers (NPCs will stand here) with small floor labels.
	local spots = Instance.new("Folder")
	spots.Name = "Spots"
	spots.Parent = hub
	for _, spot in HubLayout.spots do
		local zone = HubBuilder.findZone(HubLayout, spot.zone)
		local floor = if zone then HubBuilder.heightAt(zone, spot.x, spot.z) else 0
		local marker = Instance.new("Part")
		marker.Name = spot.id
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Transparency = 1
		marker.Size = Vector3.new(2, 1, 2)
		marker.Position = Vector3.new(spot.x, floor + 0.6, spot.z)
		marker:SetAttribute("Label", spot.label)
		marker:SetAttribute("Zone", spot.zone)
		marker.Parent = spots
		WorldBuilder.makeSign(
			spots,
			spot.id .. "Sign",
			spot.label,
			Vector3.new(spot.x, floor + 7, spot.z),
			false
		)
	end

	hub.Parent = workspace
end

local function trackZones()
	while true do
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local zoneId = ""
			if root and root:IsA("BasePart") then
				local zone = HubBuilder.zoneAt(HubLayout, root.Position.X, root.Position.Z)
				zoneId = if zone then zone.id else ""
			end
			if player:GetAttribute("Zone") ~= zoneId then
				player:SetAttribute("Zone", zoneId)
				local current = HubBuilder.findZone(HubLayout, zoneId)
				player:SetAttribute("ZoneLabel", if current then current.label else "")
			end
		end
		task.wait(ZONE_CHECK_INTERVAL)
	end
end

function WorldBuilder.start()
	if workspace:FindFirstChild("Hub") then
		print("[Afterbell] Found a Studio Hub map, skipping greybox build")
	else
		build()
	end
	task.spawn(trackZones)
end

return WorldBuilder
