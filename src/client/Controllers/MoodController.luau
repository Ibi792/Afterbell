--!strict
-- Switches the lighting mood on this client: the Underside world's night mood (Data/Mood.underside)
-- while you're in a run, the day mood (Data/Mood) when you're back. The server sets the "InUnderside"
-- and "UndersideWorld" player attributes. Changes here are local to this player, so crewmates in the
-- hub keep their afternoon. Fades over FADE seconds.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Mood = require(ReplicatedStorage.Shared.Data.Mood)

local MoodController = {}

local FADE = 1.2
local EFFECTS = {
	atmosphere = "Atmosphere",
	bloom = "BloomEffect",
	color = "ColorCorrectionEffect",
	sunRays = "SunRaysEffect",
}

local function value(v: any): any
	if type(v) == "table" then
		return Color3.fromRGB(v[1], v[2], v[3])
	end
	return v
end

-- Sets what can tween (numbers, colors) with a fade, the rest at once. ClockTime jumps straight
-- there so the sky doesn't spin through the day.
local function apply(instance: Instance, props: { [string]: any })
	local goals = {}
	for key, raw in props do
		local v = value(raw)
		if key == "ClockTime" or (type(v) ~= "number" and typeof(v) ~= "Color3") then
			pcall(function()
				(instance :: any)[key] = v
			end)
		else
			goals[key] = v
		end
	end
	local ok, tween = pcall(TweenService.Create, TweenService, instance, TweenInfo.new(FADE), goals)
	if ok then
		tween:Play()
	end
end

local function set(mood: any)
	apply(Lighting, mood.lighting)
	for key, className in EFFECTS do
		local effect = Lighting:FindFirstChildOfClass(className)
		if effect == nil then
			effect = Instance.new(className)
			effect.Parent = Lighting
		end
		if mood[key] then
			apply(effect :: Instance, mood[key])
		end
	end
end

function MoodController.start()
	local player = Players.LocalPlayer
	local function refresh()
		if player:GetAttribute("InUnderside") == true then
			local world = player:GetAttribute("UndersideWorld")
			set(Mood.underside[if type(world) == "number" then world else 1] or Mood.underside[1])
		else
			set(Mood)
		end
	end
	player:GetAttributeChangedSignal("InUnderside"):Connect(refresh)
	player:GetAttributeChangedSignal("UndersideWorld"):Connect(refresh)
	if player:GetAttribute("InUnderside") == true then
		refresh()
	end
end

return MoodController
