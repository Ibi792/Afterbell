--!strict
-- Turns a box spec from the pure builders (HubBuilder, UndersideBuilder, Decor, BattleStage) into a real
-- anchored part. Shared so the server (WorldBuilder) and the client (the battle stage) build parts the
-- same way. Roblox only: Lune tests never load this.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Decor = require(ReplicatedStorage.Shared.Logic.Decor)

local PartMaker = {}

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

function PartMaker.make(spec: BoxSpec, parent: Instance): BasePart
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

PartMaker.rgb = rgb

return PartMaker
