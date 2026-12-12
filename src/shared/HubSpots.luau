--!strict
-- Finds hangout spots in the world. Used by the server (range checks) and the client (placing classmates).
-- Uses Isaac's Studio map marker (Workspace.Hub.Spots.<id>) if there is one, else the greybox layout.

local HubBuilder = require(script.Parent.Logic.HubBuilder)
local HubLayout = require(script.Parent.Data.HubLayout)

local HubSpots = {}

-- Spot id for a label like "Skate spot" (Data/Classmates uses labels). Ids pass through unchanged.
function HubSpots.idFor(labelOrId: string): string?
	for _, spot in HubLayout.spots do
		if spot.label == labelOrId or spot.id == labelOrId then
			return spot.id
		end
	end
	return nil
end

-- Floor position of a spot, or nil if it doesn't exist.
function HubSpots.position(spotId: string): Vector3?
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

return HubSpots
