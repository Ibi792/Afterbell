--!strict
-- Draws a portrait (Data/Portraits through Logic/Portrait) with plain UI frames: boxes, rounded shapes
-- and rings on a 300 x 330 canvas. Callers size it with a UIScale, so corners and outlines scale too.
-- Nothing here is an uploaded image, so the art lives in code (Isaac: "the art needs to come from you").

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Portrait = require(ReplicatedStorage.Shared.Logic.Portrait)
local PortraitIds = require(ReplicatedStorage.Shared.Data.PortraitIds)

local PortraitView = {}

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Fills `canvas` (a Frame sized 300 x 330 in offset) with the portrait in `mood`.
-- Clears whatever was there before, so call it again to change the mood.
function PortraitView.draw(canvas: Frame, def: any, mood: string?)
	for _, child in canvas:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for i, s in Portrait.build(def, mood) do
		local f = Instance.new("Frame")
		f.Name = "Shape" .. i
		f.BorderSizePixel = 0
		f.Position = UDim2.fromOffset(s.x, s.y)
		f.Size = UDim2.fromOffset(s.w, s.h)
		f.Rotation = s.rot or 0
		f.ZIndex = canvas.ZIndex + i
		if s.ring then
			f.BackgroundTransparency = 1
			local stroke = Instance.new("UIStroke")
			stroke.Color = rgb(s.color)
			stroke.Thickness = s.ring
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = f
		else
			f.BackgroundColor3 = rgb(s.color)
			f.BackgroundTransparency = s.alpha or 0
		end
		if s.round then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = f
		elseif s.corner then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, s.corner)
			c.Parent = f
		end
		if s.edge then
			local stroke = Instance.new("UIStroke")
			stroke.Color = if s.ring then rgb(s.color) else rgb(Portrait.PAPER)
			stroke.Thickness = s.edge
			stroke.Parent = f
		end
		f.Parent = canvas
	end
end

-- The drawn art for `who` in `mood` (tools/portraits, uploaded by the Upload portraits job) when Roblox
-- has it, else the frame version above. Falls back to the normal face if that mood isn't uploaded yet.
function PortraitView.drawFor(canvas: Frame, who: string, def: any, mood: string?)
	local ids = PortraitIds[who]
	local id = if ids then (ids[mood or "normal"] or ids.normal) else nil
	if id == nil then
		PortraitView.draw(canvas, def, mood)
		return
	end
	for _, child in canvas:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local image = Instance.new("ImageLabel")
	image.Name = "Art"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	image.Image = "rbxassetid://" .. tostring(id)
	image.ZIndex = canvas.ZIndex + 1
	image.Parent = canvas
end

-- A new transparent 300 x 330 canvas holding the portrait.
function PortraitView.new(parent: Instance, def: any, mood: string?): Frame
	local canvas = Instance.new("Frame")
	canvas.Name = "Portrait"
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromOffset(Portrait.WIDTH, Portrait.HEIGHT)
	canvas.Parent = parent
	PortraitView.draw(canvas, def, mood)
	return canvas
end

return PortraitView
