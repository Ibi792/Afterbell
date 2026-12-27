--!strict
-- The hub changes with your story, for you only (Logic/Story.hubLook). Decor parts tagged by the server:
--   ShowAfter = a beat id: hidden until that beat has happened (Stillwater's SOLD banner on the arcade).
--   DarkAfter = a beat id: lights off once it has (the arcade's sign, bulbs and window in Act 2).
--   LightWorld = a world id: once its boss is beaten both are undone (the arcade after Closing Time).
-- Reads the "StorySeen" and "BossesCleared" player attributes. Changes made here stay on this client, so friends further back
-- or ahead in the story keep their own view of town.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Story = require(ReplicatedStorage.Shared.Logic.Story)

local StoryHubController = {}

type Original = {
	color: Color3,
	material: Enum.Material,
	texts: { [TextLabel]: Color3 },
}

local function toRgb(c: Color3): { number }
	return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function fromRgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function StoryHubController.start()
	local player = Players.LocalPlayer
	local hub = workspace:WaitForChild("Hub", 30)
	if hub == nil then
		return -- Isaac's Studio map
	end

	local tagged: { BasePart } = {}
	local originals: { [BasePart]: Original } = {}

	local function setLights(part: BasePart, on: boolean)
		for _, child in part:GetChildren() do
			if child:IsA("SurfaceGui") or child:IsA("Light") then
				child.Enabled = on
			end
		end
	end

	local function apply(part: BasePart, seen: { [string]: boolean }, cleared: { [number]: boolean })
		local show = part:GetAttribute("ShowAfter")
		local dark = part:GetAttribute("DarkAfter")
		local light = part:GetAttribute("LightWorld")
		local look = Story.hubLook({
			showAfter = if type(show) == "string" then show else nil,
			darkAfter = if type(dark) == "string" then dark else nil,
			lightWorld = if type(light) == "number" then light else nil,
		}, seen, cleared)

		if show ~= nil then
			local base = part:GetAttribute("BaseTransparency")
			local collide = part:GetAttribute("BaseCollide")
			part.Transparency = if look.visible then (if type(base) == "number" then base else 0) else 1
			part.CanCollide = look.visible and collide == true
			setLights(part, look.visible)
		end

		if dark ~= nil then
			local original = originals[part]
			if original == nil then
				local texts = {}
				for _, label in part:GetDescendants() do
					if label:IsA("TextLabel") then
						texts[label] = label.TextColor3
					end
				end
				original = { color = part.Color, material = part.Material, texts = texts }
				originals[part] = original
			end
			local o = original :: Original
			if look.dark then
				part.Color = fromRgb(Story.dim(toRgb(o.color)))
				if o.material == Enum.Material.Neon or o.material == Enum.Material.Glass then
					part.Material = Enum.Material.SmoothPlastic
				end
				for label, color in o.texts do
					label.TextColor3 = fromRgb(Story.dim(toRgb(color)))
				end
				for _, child in part:GetChildren() do
					if child:IsA("Light") then
						child.Enabled = false
					end
				end
			else
				part.Color = o.color
				part.Material = o.material
				for label, color in o.texts do
					label.TextColor3 = color
				end
				for _, child in part:GetChildren() do
					if child:IsA("Light") then
						child.Enabled = true
					end
				end
			end
		end
	end

	local function seenNow(): { [string]: boolean }
		return Story.decodeSeen(player:GetAttribute("StorySeen"))
	end

	local function clearedNow(): { [number]: boolean }
		return Story.decodeCleared(player:GetAttribute("BossesCleared"))
	end

	local function track(thing: Instance)
		if
			thing:IsA("BasePart")
			and (thing:GetAttribute("ShowAfter") ~= nil or thing:GetAttribute("DarkAfter") ~= nil)
		then
			table.insert(tagged, thing)
			apply(thing, seenNow(), clearedNow())
		end
	end

	for _, thing in hub:GetDescendants() do
		track(thing)
	end
	hub.DescendantAdded:Connect(track) -- parts that stream in later

	local function refresh()
		local seen, cleared = seenNow(), clearedNow()
		for _, part in tagged do
			if part.Parent ~= nil then
				apply(part, seen, cleared)
			end
		end
	end
	player:GetAttributeChangedSignal("StorySeen"):Connect(refresh)
	player:GetAttributeChangedSignal("BossesCleared"):Connect(refresh)
end

return StoryHubController
