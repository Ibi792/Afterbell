--!strict
-- Hides the school's roofs (Workspace.Hub.Roof) while you're inside a roofed zone, so the camera can see
-- you from above, and shows them again when you step outside. The server sets the player's Zone attribute.
-- Only changes what this player sees (LocalTransparencyModifier).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Decor = require(ReplicatedStorage.Shared.Logic.Decor)
local DecorData = require(ReplicatedStorage.Shared.Data.Decor)

local RoofController = {}

function RoofController.start()
	local player = Players.LocalPlayer
	local hub = workspace:WaitForChild("Hub", 30)
	local roof = hub and hub:WaitForChild("Roof", 30)
	if roof == nil then
		return -- Isaac's Studio map, or no roofs
	end
	local function refresh()
		local zone = player:GetAttribute("Zone")
		local hidden = Decor.roofHidden(DecorData.roofs, if type(zone) == "string" then zone else nil)
		for _, part in roof:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if hidden then 1 else 0
			end
		end
	end
	player:GetAttributeChangedSignal("Zone"):Connect(refresh)
	refresh()
end

return RoofController
