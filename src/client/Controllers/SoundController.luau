--!strict
-- Plays the game's sound effects (Data/Sounds) on the "Effects" SoundGroup, so the volume setting works.
-- Other screens call SoundController.play("hit"). Every button tap makes a sound by itself: this watches
-- the player's screens and picks tap, confirm or back (Logic/SoundCues). A button can choose its own
-- sound with a "Sound" attribute, or none with Sound = "none".
-- Sounds without a Roblox id yet (Data/SoundIds, filled by the upload job) just stay quiet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sounds = require(ReplicatedStorage.Shared.Data.Sounds)
local SoundIds = require(ReplicatedStorage.Shared.Data.SoundIds)
local SoundCues = require(ReplicatedStorage.Shared.Logic.SoundCues)

local SoundController = {}

local templates: { [string]: Sound } = {}
local lastPlayed: { [string]: number } = {}
local MIN_GAP = 0.04 -- the same sound twice this close together plays once (fast taps, multi-hits)

-- A ready-to-clone Sound for a name, or nil if it has no id yet.
function SoundController.template(name: string): Sound?
	local existing = templates[name]
	if existing then
		return existing
	end
	local def = Sounds[name]
	local id = SoundIds[name]
	if def == nil or id == nil then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = "rbxassetid://" .. id
	sound.Volume = def.volume
	sound.Looped = def.looped == true
	-- SettingsService makes the groups on the server; give them a moment to arrive.
	local group = SoundService:WaitForChild(def.group, 5)
	if group and group:IsA("SoundGroup") then
		sound.SoundGroup = group
	end
	templates[name] = sound
	return sound
end

function SoundController.play(name: string?)
	if name == nil or name == "none" then
		return
	end
	local now = os.clock()
	if lastPlayed[name] and now - lastPlayed[name] < MIN_GAP then
		return
	end
	lastPlayed[name] = now
	local template = SoundController.template(name)
	if template == nil then
		return
	end
	local sound = template:Clone()
	sound.Parent = SoundService
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	task.delay(10, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

local function hookButton(button: GuiButton)
	button.Activated:Connect(function()
		local text = if button:IsA("TextButton") then button.Text else ""
		local override = button:GetAttribute("Sound")
		SoundController.play(
			SoundCues.forButton(button.Name, text, if type(override) == "string" then override else nil)
		)
	end)
end

function SoundController.start()
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiButton") then
			hookButton(d)
		end
	end
	gui.DescendantAdded:Connect(function(d)
		if d:IsA("GuiButton") then
			hookButton(d)
		end
	end)
	-- Load the effects ahead of time so the first tap isn't late.
	for name in Sounds do
		SoundController.template(name)
	end
end

return SoundController
