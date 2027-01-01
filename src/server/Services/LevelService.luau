--!strict
-- The Echoes the player owns and each one's level (see Logic/OwnedEchoes and Logic/Levels).
-- Saved as the "echoes" section. Old saves only had one "level" section; OwnedEchoes.fromSave carries it
-- over to the day 1 pick, and the old field is left in the save untouched.
-- CombatService reads the active Echo's level when a fight starts and calls award() when the party wins.
-- Until the day 1 pick is made there's nothing to own yet: level() is 1 and award() does nothing.
--
-- The HUD reads these player attributes, so there's no remote:
--   ActiveEcho (Echo id), Level (number), LevelXp (XP into this level), LevelNext (XP this level needs, 0 at the cap)
--   EchoBook (every owned Echo and its level, "Reverb:3,Fanfare:2", see Logic/EchoBook)
--   BossesCleared (world ids whose boss is beaten, "1,2", see Logic/Story)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Levels = require(ReplicatedStorage.Shared.Logic.Levels)
local OwnedEchoes = require(ReplicatedStorage.Shared.Logic.OwnedEchoes)
local EchoPick = require(ReplicatedStorage.Shared.Logic.EchoPick)
local EchoBook = require(ReplicatedStorage.Shared.Logic.EchoBook)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Worlds = require(ReplicatedStorage.Shared.Data.Worlds)
local Underside = require(ReplicatedStorage.Shared.Logic.Underside)
local Story = require(ReplicatedStorage.Shared.Logic.Story)
local SaveService = require(script.Parent.SaveService)

local LevelService = {}

local states: { [Player]: OwnedEchoes.State } = {}

local function publish(player: Player, state: OwnedEchoes.State)
	local active = OwnedEchoes.activeLevel(state)
	local into, needed = Levels.progress(active)
	player:SetAttribute("ActiveEcho", state.active)
	player:SetAttribute("Level", active.level)
	player:SetAttribute("LevelXp", into)
	player:SetAttribute("LevelNext", needed)
	local levels = {}
	for id, lv in state.levels do
		levels[id] = lv.level
	end
	player:SetAttribute("EchoBook", EchoBook.encode(state.order, levels))
	-- How many Underside worlds are open (the Evening button shows a world picker past 1).
	-- StoryService keeps "StorySeen" up to date; a change there publishes again (see onPlayerAdded).
	local seen = Story.decodeSeen(player:GetAttribute("StorySeen"))
	player:SetAttribute("WorldsOpen", #Underside.openWorlds(Worlds, function(world: number): boolean
		return OwnedEchoes.hasClearedBoss(state, world)
	end, function(beat: string): boolean
		return seen[beat] == true
	end))
	-- Which worlds' bosses are beaten ("1,2"). The client greys out crewmates whose Hollow is still up.
	local cleared = {}
	for _, w in Worlds do
		cleared[w.id] = OwnedEchoes.hasClearedBoss(state, w.id)
	end
	player:SetAttribute("BossesCleared", Story.encodeCleared(cleared))
end

-- The player's owned Echoes, or nil before the day 1 pick (or before the save loads).
function LevelService.owned(player: Player): OwnedEchoes.State?
	return states[player]
end

-- The active Echo's level (1 if there's nothing owned yet).
function LevelService.level(player: Player): number
	local state = states[player]
	return if state then OwnedEchoes.activeLevel(state).level else 1
end

-- EchoService calls this when the day 1 pick is made. Builds the collection from the save, so an old
-- single "level" still carries over.
function LevelService.setStarter(player: Player, starter: string)
	if states[player] ~= nil then
		return
	end
	local saved = SaveService.load(player)
	local state = OwnedEchoes.fromSave(saved.echoes, Echoes, starter, saved.level)
	if state and player.Parent ~= nil then
		states[player] = state
		publish(player, state)
	end
end

-- Gives XP after a won fight: the active Echo gets it all, the bench gets OwnedEchoes.BENCH_SHARE.
-- Also records boss clears. Returns the active Echo's gain (nil if nothing is owned yet), whether
-- this was the first clear of a boss (for Loot.gear), and whether a boss owes its sure ask (for EchoJoin.roll).
function LevelService.award(
	player: Player,
	xp: number,
	defeated: { string }
): (Levels.Gain?, boolean, boolean)
	local state = states[player]
	if state == nil then
		return nil, false, false
	end
	local active = state.active
	local afterXp, gains = OwnedEchoes.addXp(state, xp)
	local afterWin, firstBossClear, bossAsk = OwnedEchoes.recordWin(afterXp, defeated, Enemies)
	states[player] = afterWin
	publish(player, afterWin)
	return gains[active], firstBossClear, bossAsk
end

-- A won Echo joins (the player said yes on the Victory screen). It goes on the bench at `level`; the
-- active Echo doesn't change. Saves right away so a new Echo is never lost. False if already owned.
function LevelService.addEcho(player: Player, id: string, level: number): boolean
	local state = states[player]
	if state == nil then
		return false
	end
	local new, added = OwnedEchoes.add(state, Echoes, id, level)
	if not added then
		return false
	end
	states[player] = new
	publish(player, new)
	task.spawn(SaveService.save, player, false)
	return true
end

-- Switches the Echo in use (Swap in battle). It stays active after the fight, so the next XP goes to it.
function LevelService.setActive(player: Player, id: string): boolean
	local state = states[player]
	if state == nil then
		return false
	end
	local new, ok = OwnedEchoes.setActive(state, id)
	if ok then
		states[player] = new
		publish(player, new)
	end
	return ok
end

local function onPlayerAdded(player: Player)
	-- A story beat can open a world (Data/Worlds `needs`), so count the open worlds again when one plays.
	player:GetAttributeChangedSignal("StorySeen"):Connect(function()
		local state = states[player]
		if state then
			publish(player, state)
		end
	end)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	local starter = EchoPick.fromSave(saved.echo, Echoes)
	local state = OwnedEchoes.fromSave(saved.echoes, Echoes, starter, saved.level)
	if state then
		states[player] = state
		publish(player, state)
	end
end

function LevelService.start()
	SaveService.register("echoes", {
		get = function(player: Player)
			local state = states[player]
			return if state then OwnedEchoes.toSave(state) else nil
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

return LevelService
