--!strict
-- The player's own Echo, picked once on day 1 (see Logic/EchoPick). Saved as the "echo" section and
-- mirrored to the "Echo" player attribute, which CombatService reads.
-- Until a pick is made, the "NeedsEcho" attribute is true, the pick screen shows, time can't move on,
-- and the Morning quiz waits.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EchoPick = require(ReplicatedStorage.Shared.Logic.EchoPick)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local SaveService = require(script.Parent.SaveService)
local CalendarService = require(script.Parent.CalendarService)
local LevelService = require(script.Parent.LevelService)

local EchoService = {}

local picks: { [Player]: string } = {}
local pickedHooks: { (Player) -> () } = {}
local loaded: { [Player]: boolean } = {}
local showRemote: RemoteEvent

function EchoService.isLoaded(player: Player): boolean
	return loaded[player] == true
end

-- True while a loaded player still has to pick. False before loading finishes.
function EchoService.needsPick(player: Player): boolean
	return loaded[player] == true and picks[player] == nil
end

function EchoService.get(player: Player): string?
	return picks[player]
end

local function mirror(player: Player)
	player:SetAttribute("Echo", picks[player])
	player:SetAttribute("NeedsEcho", EchoService.needsPick(player))
end

local function show(player: Player)
	if EchoService.needsPick(player) then
		showRemote:FireClient(player, EchoPick.cards(Echoes))
	else
		showRemote:FireClient(player, nil)
	end
end

local function onPick(player: Player, id: any)
	if not EchoService.needsPick(player) or not EchoPick.isPickable(Echoes, id) then
		return
	end
	picks[player] = id
	LevelService.setStarter(player, id) -- starts the owned Echoes collection (Swap)
	-- Before mirror(): the quiz waits on NeedsEcho, and the story scene should come first.
	for _, hook in pickedHooks do
		hook(player)
	end
	mirror(player)
	show(player)
end

-- Runs `hook` right after a player makes the day 1 pick (StoryService starts its scene here).
-- Hooks must not yield.
function EchoService.onPicked(hook: (Player) -> ())
	table.insert(pickedHooks, hook)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	local pick = EchoPick.fromSave(saved.echo, Echoes)
	if pick then
		picks[player] = pick
	end
	loaded[player] = true
	mirror(player)
	show(player)
end

function EchoService.start(remotes: Folder)
	showRemote = Instance.new("RemoteEvent")
	showRemote.Name = "EchoPickShow"
	showRemote.Parent = remotes

	local pickRemote = Instance.new("RemoteEvent")
	pickRemote.Name = "EchoPick"
	pickRemote.Parent = remotes
	pickRemote.OnServerEvent:Connect(onPick)

	-- The client asks once its pick screen is ready, in case the server sent it before that.
	local request = Instance.new("RemoteEvent")
	request.Name = "RequestEchoPick"
	request.Parent = remotes
	request.OnServerEvent:Connect(function(player: Player)
		if loaded[player] then
			show(player)
		end
	end)

	CalendarService.addAdvanceGuard(EchoService.needsPick)

	SaveService.register("echo", {
		get = function(player: Player)
			return picks[player]
		end,
		clear = function(player: Player)
			picks[player] = nil
			loaded[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return EchoService
