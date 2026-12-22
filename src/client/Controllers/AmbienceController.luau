--!strict
-- Quiet looping sounds around the hub (Data/Ambience): birds, the arcade, wind on the roof. Each one
-- fades with distance and plays on the "Effects" group. Sounds without an id yet stay quiet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ambience = require(ReplicatedStorage.Shared.Data.Ambience)
local SoundController = require(script.Parent.SoundController)

local AmbienceController = {}

function AmbienceController.start()
	for i, spot in Ambience do
		local template = SoundController.template(spot.sound)
		if template then
			local holder = Instance.new("Attachment")
			holder.Name = "Ambience" .. i
			holder.Position = Vector3.new(spot.pos[1], spot.pos[2], spot.pos[3]) -- Terrain sits at the origin
			holder.Parent = workspace.Terrain
			local sound = template:Clone()
			sound.Looped = true
			sound.RollOffMode = Enum.RollOffMode.InverseTapered
			sound.RollOffMinDistance = 8
			sound.RollOffMaxDistance = spot.range
			sound.Parent = holder
			-- Start at different points so the birds don't all sing in step.
			sound.TimePosition = (i * 2.7) % 6
			sound:Play()
		end
	end
end

return AmbienceController
