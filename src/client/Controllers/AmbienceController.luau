--!strict
-- Quiet looping sounds around the hub (Data/Ambience): birds, the arcade, wind on the roof. Each one
-- fades with distance and plays on the "Effects" group. Sounds without an id yet stay quiet.
-- Spots with `quietAfter` go silent once that story beat has happened for you (the arcade in Act 2), and
-- play again once their `lightWorld` boss is beaten (Logic/Story.quiet).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Story = require(ReplicatedStorage.Shared.Logic.Story)
local Ambience = require(ReplicatedStorage.Shared.Data.Ambience)
local SoundController = require(script.Parent.SoundController)

local AmbienceController = {}

function AmbienceController.start()
	local player = Players.LocalPlayer
	local storyQuiet: { { sound: Sound, spot: Ambience.Spot } } = {}
	local function refreshQuiet()
		local seen = Story.decodeSeen(player:GetAttribute("StorySeen"))
		local cleared = Story.decodeCleared(player:GetAttribute("BossesCleared"))
		for _, entry in storyQuiet do
			local quiet = Story.quiet(entry.spot, seen, cleared)
			if quiet and entry.sound.IsPlaying then
				entry.sound:Stop()
			elseif not quiet and not entry.sound.IsPlaying then
				entry.sound:Play()
			end
		end
	end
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
			if spot.quietAfter then
				table.insert(storyQuiet, { sound = sound, spot = spot })
			end
		end
	end
	player:GetAttributeChangedSignal("StorySeen"):Connect(refreshQuiet)
	player:GetAttributeChangedSignal("BossesCleared"):Connect(refreshQuiet)
	refreshQuiet()
end

return AmbienceController
