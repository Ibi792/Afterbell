--!strict
-- Builds the greybox hub out of Parts from Data/HubLayout, adds zone signs, and keeps each
-- player's current zone in a "Zone" attribute (hangouts will check it later).
-- If Workspace already has a model or folder named "Hub" (Isaac's Studio map), building is skipped
-- but zone tracking still runs off the layout data.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HubBuilder = require(ReplicatedStorage.Shared.Logic.HubBuilder)
local HubLayout = require(ReplicatedStorage.Shared.Data.HubLayout)
local Decor = require(ReplicatedStorage.Shared.Logic.Decor)
local DecorData = require(ReplicatedStorage.Shared.Data.Decor)
local Kits = require(ReplicatedStorage.Shared.Data.Kits)
local Mood = require(ReplicatedStorage.Shared.Data.Mood)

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

local function enumItem(enum: any, name: string?, fallback: any): any
	if name == nil then
		return fallback
	end
	local ok, value = pcall(function()
		return enum[name]
	end)
	return if ok and value then value else fallback
end

-- Any box spec from the pure builders (HubBuilder, UndersideBuilder, Decor). Only the first five fields
-- are required; the rest come from Decor.
export type BoxSpec = {
	name: string,
	pos: { number },
	size: { number },
	color: { number },
	material: string,
	shape: string?,
	rot: { number }?,
	collide: boolean?,
	transparency: number?,
	reflectance: number?,
	light: Decor.LightSpec?,
	text: Decor.TextSpec?,
}

-- Words on one face of a part (posters, plaques, the chalkboard).
local function addText(part: BasePart, text: Decor.TextSpec)
	local gui = Instance.new("SurfaceGui")
	gui.Face = enumItem(Enum.NormalId, text.face or "Back", Enum.NormalId.Back)
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.3
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = enumItem(Enum.Font, text.font, Enum.Font.GothamBlack)
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = rgb(text.color or { 30, 30, 40 })
	label.Text = text.text
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.1, 0)
	pad.PaddingBottom = UDim.new(0.1, 0)
	pad.PaddingLeft = UDim.new(0.08, 0)
	pad.PaddingRight = UDim.new(0.08, 0)
	pad.Parent = label
end

local function addLight(part: BasePart, light: Decor.LightSpec)
	local l: Light
	if light.kind == "Surface" then
		local surface = Instance.new("SurfaceLight")
		surface.Face = enumItem(Enum.NormalId, light.face or "Back", Enum.NormalId.Back)
		surface.Angle = 120
		l = surface
	else
		l = Instance.new("PointLight")
	end
	l.Range = light.range
	l.Brightness = light.brightness
	l.Color = rgb(light.color)
	l.Shadows = false
	l.Parent = part
end

function WorldBuilder.makePart(spec: BoxSpec, parent: Instance): BasePart
	local part: BasePart
	if spec.shape == "Wedge" then
		part = Instance.new("WedgePart")
	else
		local p = Instance.new("Part")
		p.Shape = enumItem(Enum.PartType, spec.shape, Enum.PartType.Block)
		part = p
	end
	part.Name = spec.name
	part.Anchored = true
	part.Locked = true
	part.Size = Vector3.new(spec.size[1], spec.size[2], spec.size[3])
	local cf = CFrame.new(spec.pos[1], spec.pos[2], spec.pos[3])
	local rot = spec.rot
	if rot then
		cf *= CFrame.fromEulerAnglesYXZ(math.rad(rot[1]), math.rad(rot[2]), math.rad(rot[3]))
	end
	part.CFrame = cf
	part.Color = rgb(spec.color)
	part.Material = material(spec.material)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if spec.collide == false then
		-- Small details: no bumping, no touch events, no shadows from tiny bits.
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = part.Size.Magnitude > 3
	end
	part.Transparency = spec.transparency or 0
	part.Reflectance = spec.reflectance or 0
	if spec.light then
		addLight(part, spec.light)
	end
	if spec.text then
		addText(part, spec.text)
	end
	part.Parent = parent
	return part
end

local function setProps(instance: Instance, props: { [string]: any })
	for key, value in props do
		local v = if type(value) == "table" then rgb(value) else value
		local ok, err = pcall(function()
			(instance :: any)[key] = v
		end)
		if not ok then
			warn("[Afterbell] Mood setting", key, "didn't apply:", err)
		end
	end
end

-- Warm afternoon light (Data/Mood). Replaces any effects of the same kind already there.
local function setMood()
	setProps(Lighting, Mood.lighting)
	for className, props in
		{
			Atmosphere = Mood.atmosphere,
			BloomEffect = Mood.bloom,
			ColorCorrectionEffect = Mood.color,
			SunRaysEffect = Mood.sunRays,
		}
	do
		local old = Lighting:FindFirstChildOfClass(className)
		if old then
			old:Destroy()
		end
		local effect = Instance.new(className)
		setProps(effect, props)
		effect.Parent = Lighting
	end
end

-- Furniture and details (Data/Decor), in a Decor folder inside each zone's folder.
local function buildDecor(zoneFolders: { [string]: Folder }, hub: Instance)
	local folders: { [string]: Folder } = {}
	local function folderFor(zone: string): Folder
		local f = folders[zone]
		if f == nil then
			local made = Instance.new("Folder")
			made.Name = "Decor"
			made.Parent = zoneFolders[zone] or hub
			folders[zone] = made
			f = made
		end
		return f :: Folder
	end
	for zoneId, w in DecorData.wainscot do
		for _, spec in Decor.wainscot(HubLayout, zoneId, w.height, w.panel, w.rail) do
			WorldBuilder.makePart(spec, folderFor(zoneId))
		end
	end
	for zoneId, tile in DecorData.tiles do
		for _, spec in Decor.tiles(HubLayout, zoneId, tile.size, tile.color, tile.border) do
			WorldBuilder.makePart(spec, folderFor(zoneId))
		end
	end
	for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
		WorldBuilder.makePart(spec, folderFor(spec.zone))
	end
	local c = DecorData.cladding
	for _, spec in Decor.cladding(HubLayout, c.zones, c.color, c.material) do
		WorldBuilder.makePart(spec, folderFor(spec.zone))
	end
	-- Roofs live in their own folder so the client can hide them while you're inside (RoofController).
	local roofFolder = Instance.new("Folder")
	roofFolder.Name = "Roof"
	roofFolder.Parent = hub
	for _, spec in Decor.roofs(HubLayout, DecorData.roofs) do
		WorldBuilder.makePart(spec, roofFolder)
	end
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
	buildDecor(zoneFolders, hub)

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
	setMood()
	if workspace:FindFirstChild("Hub") then
		print("[Afterbell] Found a Studio Hub map, skipping greybox build")
	else
		build()
	end
	task.spawn(trackZones)
end

return WorldBuilder
