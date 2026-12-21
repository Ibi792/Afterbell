--!strict
-- Runs conversations on the server. The client only shows what it's sent and says which option was tapped.
-- Other services start a talk with DialogueService.begin(player, "JunoIntro").
-- Dialogue flags (like "metJuno") are saved as the "flags" section.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dialogue = require(ReplicatedStorage.Shared.Logic.Dialogue)
local Names = require(ReplicatedStorage.Shared.Logic.Names)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local SideBonds = require(ReplicatedStorage.Shared.Data.SideBonds)
local SaveService = require(script.Parent.SaveService)
local StatsService = require(script.Parent.StatsService)
local BondsService = require(script.Parent.BondsService)

local DialogueService = {}

local CHOOSE_COOLDOWN = 0.15 -- seconds, stops double taps skipping a node

local defs: { [string]: Dialogue.Def } = {}
local flags: { [Player]: Dialogue.Flags } = {}
local sessions: { [Player]: Dialogue.Session } = {}
local lastChoice: { [Player]: number } = {}
local onDone: { [Player]: ((Player) -> ())? } = {} -- called when a conversation is played to the end
local dialogueShow: RemoteEvent

local function loadDefs()
	local folder = ReplicatedStorage.Shared.Data:FindFirstChild("Dialogue")
	if folder == nil then
		return
	end
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			local ok, def = pcall(require, child)
			if ok and type(def) == "table" and type(def.id) == "string" then
				defs[def.id] = def
			else
				warn("[DialogueService] Could not load dialogue", child.Name, def)
			end
		end
	end
end

-- Applies a step's gains and returns short notes for the client ("Heart +1", "Juno Bond +3").
local function apply(player: Player, step: Dialogue.Step): { string }
	flags[player] = step.flags
	local notes = {}
	for stat, points in step.stats do
		local result, gained = StatsService.gain(player, stat :: any, points)
		if result and gained > 0 then
			table.insert(notes, string.format("%s +%d", stat, gained))
		end
	end
	for who, points in step.bond do
		local result = BondsService.gain(player, who, points)
		if result and result.gained > 0 then
			local note = string.format("%s Bond +%d", Names.short(who, Classmates, SideBonds), result.gained)
			if result.rankedUp then
				note ..= string.format(" (Rank %d!)", result.rank)
			end
			table.insert(notes, note)
		end
	end
	return notes
end

local function show(player: Player, step: Dialogue.Step, notes: { string })
	local session = step.session
	if session.done then
		sessions[player] = nil
		local done = onDone[player]
		onDone[player] = nil
		dialogueShow:FireClient(player, nil, notes)
		if done then
			task.spawn(done, player)
		end
		return
	end
	sessions[player] = session
	local def = defs[session.dialogueId]
	dialogueShow:FireClient(player, Dialogue.view(def, session, step.flags), notes)
end

function DialogueService.isTalking(player: Player): boolean
	return sessions[player] ~= nil
end

function DialogueService.hasFlag(player: Player, flag: string): boolean
	local playerFlags = flags[player]
	return playerFlags ~= nil and playerFlags[flag] == true
end

-- Copy of the player's flags (empty if not loaded).
function DialogueService.getFlags(player: Player): Dialogue.Flags
	local playerFlags = flags[player]
	return if playerFlags then table.clone(playerFlags) else {}
end

function DialogueService.setFlag(player: Player, flag: string)
	local playerFlags = flags[player]
	if playerFlags then
		local nextFlags = table.clone(playerFlags)
		nextFlags[flag] = true
		flags[player] = nextFlags
	end
end

-- Starts a conversation. Returns false if the player is busy, not loaded, or the id is unknown.
-- `whenDone` runs only if the player plays it to the end (not if they leave halfway).
function DialogueService.begin(player: Player, dialogueId: string, whenDone: ((Player) -> ())?): boolean
	local def = defs[dialogueId]
	local playerFlags = flags[player]
	if
		def == nil
		or playerFlags == nil
		or sessions[player] ~= nil
		or player:GetAttribute("InQuiz") == true
	then
		return false
	end
	onDone[player] = whenDone
	local step = Dialogue.begin(def, playerFlags)
	show(player, step, apply(player, step))
	return true
end

-- Sends the current node again. The client waits for an answer after every tap, so a tap we don't use
-- still needs a reply or the talk would freeze.
local function resend(player: Player, session: Dialogue.Session)
	dialogueShow:FireClient(player, Dialogue.view(defs[session.dialogueId], session, flags[player]), {})
end

local function onChoose(player: Player, index: any)
	local session = sessions[player]
	if session == nil then
		return
	end
	local now = os.clock()
	if lastChoice[player] and now - lastChoice[player] < CHOOSE_COOLDOWN then
		resend(player, session)
		return
	end
	lastChoice[player] = now

	local def = defs[session.dialogueId]
	local step: Dialogue.Step?
	if index == 0 then
		step = Dialogue.continue(def, session, flags[player])
	else
		step = Dialogue.choose(def, session, flags[player], index)
	end
	if step then
		show(player, step, apply(player, step))
	else
		resend(player, session)
	end
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	flags[player] = Dialogue.flagsFromSave(saved.flags)
end

function DialogueService.start(remotes: Folder)
	loadDefs()

	dialogueShow = Instance.new("RemoteEvent")
	dialogueShow.Name = "DialogueShow"
	dialogueShow.Parent = remotes

	local dialogueChoose = Instance.new("RemoteEvent")
	dialogueChoose.Name = "DialogueChoose"
	dialogueChoose.Parent = remotes
	dialogueChoose.OnServerEvent:Connect(onChoose)

	SaveService.register("flags", {
		get = function(player: Player)
			return flags[player]
		end,
		clear = function(player: Player)
			flags[player] = nil
			sessions[player] = nil
			lastChoice[player] = nil
			onDone[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return DialogueService
