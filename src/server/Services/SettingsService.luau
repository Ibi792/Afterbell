--!strict
-- Player settings (see Logic/Settings). Saved as the "settings" section.
-- Makes the "Music" and "Effects" SoundGroups in SoundService. There are no sounds yet: when Isaac adds
-- music or sound effects, set each Sound's SoundGroup to one of these and the volume settings just work.
-- The client reads the "MusicVolume", "EffectsVolume" and "TutorialSeen" player attributes.
--
-- Remotes:
--   SettingsSet (client -> server, RemoteEvent): ("music" | "effects", level) or ("tutorialSeen").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Settings = require(ReplicatedStorage.Shared.Logic.Settings)
local EchoPick = require(ReplicatedStorage.Shared.Logic.EchoPick)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local SaveService = require(script.Parent.SaveService)

local SettingsService = {}

local states: { [Player]: Settings.State } = {}

local function publish(player: Player, state: Settings.State)
	states[player] = state
	player:SetAttribute("MusicVolume", state.music)
	player:SetAttribute("EffectsVolume", state.effects)
	player:SetAttribute("TutorialSeen", state.tutorialSeen)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	local isNewPlayer = EchoPick.fromSave(saved.echo, Echoes) == nil
	publish(player, Settings.fromSave(saved.settings, isNewPlayer))
end

function SettingsService.start(remotes: Folder)
	for _, name in { "Music", "Effects" } do
		if SoundService:FindFirstChild(name) == nil then
			local group = Instance.new("SoundGroup")
			group.Name = name
			group.Volume = Settings.scale(Settings.DEFAULT_VOLUME)
			group.Parent = SoundService
		end
	end

	local setRemote = Instance.new("RemoteEvent")
	setRemote.Name = "SettingsSet"
	setRemote.Parent = remotes
	setRemote.OnServerEvent:Connect(function(player: Player, kind: any, level: any)
		local now = states[player]
		if now == nil then
			return
		end
		if kind == "tutorialSeen" then
			publish(player, Settings.markSeen(now))
			return
		end
		local after = Settings.setVolume(now, kind, level)
		if after then
			publish(player, after)
		end
	end)

	SaveService.register("settings", {
		get = function(player: Player)
			local state = states[player]
			return if state then Settings.toSave(state) else nil
		end,
		clear = function(player: Player)
			states[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return SettingsService
