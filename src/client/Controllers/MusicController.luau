--!strict
-- Background music on the "Music" SoundGroup, so the Music volume setting works. Picks a loop from the
-- player's "Battle" and "InUnderside" attributes (Logic/SoundCues.music): day, Underside, battle, boss.
-- Fades between loops. After a battle it waits a moment so the win or lose jingle can play.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = require(ReplicatedStorage.Shared.Data.Sounds)
local SoundCues = require(ReplicatedStorage.Shared.Logic.SoundCues)
local SoundController = require(script.Parent.SoundController)

local MusicController = {}

local FADE = 0.8 -- seconds
local AFTER_BATTLE = 2.6 -- seconds of quiet for the jingle

function MusicController.start()
	local player = Players.LocalPlayer
	local playing: Sound? = nil
	local current = ""
	local token = 0

	local function fadeOut(sound: Sound)
		local tween = TweenService:Create(sound, TweenInfo.new(FADE), { Volume = 0 })
		tween.Completed:Once(function()
			sound:Destroy()
		end)
		tween:Play()
	end

	local function refresh()
		local battle = player:GetAttribute("Battle")
		local override = player:GetAttribute("IntroMusic") -- set locally by IntroController
		local name = SoundCues.music(
			if type(battle) == "string" then battle else nil,
			player:GetAttribute("InUnderside") == true,
			if type(override) == "string" then override else nil
		)
		if name == current then
			return
		end
		local wasBattle = current == "music_battle" or current == "music_boss"
		current = name
		token += 1
		local mine = token
		if playing then
			fadeOut(playing)
			playing = nil
		end
		local template = SoundController.template(name)
		if template == nil then
			return -- not uploaded yet
		end
		task.delay(if wasBattle then AFTER_BATTLE else 0, function()
			if mine ~= token then
				return
			end
			local sound = template:Clone()
			sound.Looped = true
			sound.Volume = 0
			sound.Parent = SoundService
			sound:Play()
			TweenService:Create(sound, TweenInfo.new(FADE), { Volume = Sounds[name].volume }):Play()
			playing = sound
		end)
	end

	player:GetAttributeChangedSignal("Battle"):Connect(refresh)
	player:GetAttributeChangedSignal("InUnderside"):Connect(refresh)
	player:GetAttributeChangedSignal("IntroMusic"):Connect(refresh)
	refresh()
end

return MusicController
