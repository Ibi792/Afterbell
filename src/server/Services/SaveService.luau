--!strict
-- Saves and loads player progress with DataStore, as one versioned blob per player.
-- Services register a "section" (calendar, stats, ...) and SaveService writes them all together
-- on autosave, when the player leaves, and when the server shuts down.
--
-- Uses UpdateAsync with a session lock (see Logic/SaveSchema): only the server that has the player
-- can write their save, so hopping servers can't roll progress back.
-- Fails soft: if DataStore is unavailable (e.g. Studio without API access), play continues unsaved.
-- The save on leaving is the one that counts, so it retries if DataStore hiccups. The server waits for it
-- before shutting down, and a quick rejoin waits for it before loading.
-- If a load fails, that player's save is NOT written this session, so a hiccup can't wipe progress.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SaveSchema = require(ReplicatedStorage.Shared.Logic.SaveSchema)

local SaveService = {}

export type Section = {
	get: (player: Player) -> any,
	clear: (player: Player) -> (),
}

local STORE_NAME = "AfterbellSave_v1"
local LOAD_ATTEMPTS = 6
local LOAD_RETRY_WAIT = 5 -- seconds between tries while another server still holds the lock
local JOB_ID = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)

local store: DataStore? = nil

local ok, result = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)
if ok then
	store = result
else
	warn("[SaveService] DataStore unavailable, progress will not save:", result)
end

local sections: { [string]: Section } = {}
local cache: { [Player]: { [string]: any } } = {}
local loading: { [Player]: boolean } = {}
local saving: { [Player]: boolean } = {}
local owned: { [Player]: boolean } = {} -- we hold this player's lock and may write
local leaving: { [number]: number } = {} -- UserId -> last saves still being written after they left
-- Things that must finish before the last save when someone leaves (a run ending moves their day on).
local leaveSteps: { (Player) -> () } = {}

-- Runs `step` when a player leaves, before their last save is collected. Use this instead of
-- Players.PlayerRemoving for anything that changes saved data on the way out, so the order is fixed.
function SaveService.beforeLeave(step: (Player) -> ())
	table.insert(leaveSteps, step)
end

local function keyFor(player: Player): string
	return "player_" .. player.UserId
end

function SaveService.register(name: string, section: Section)
	assert(sections[name] == nil, "Save section registered twice: " .. name)
	sections[name] = section
end

local function claimOnce(player: Player): (SaveSchema.Blob?, string)
	local outcome = "error"
	local claimed: SaveSchema.Blob? = nil
	local success, err = pcall(function()
		(store :: DataStore):UpdateAsync(keyFor(player), function(raw)
			-- May run more than once; keep it pure and only trust the last run.
			local blob, why = SaveSchema.claim(raw, JOB_ID, os.time())
			claimed = blob
			outcome = why
			return blob
		end)
	end)
	if not success then
		warn("[SaveService] Load failed for", player.Name, err)
		return nil, "error"
	end
	return claimed, outcome
end

-- Returns the player's save (a fresh one if new). Only hits DataStore once per session,
-- so every service can call this on join without extra requests.
function SaveService.load(player: Player): { [string]: any }
	-- If they just left and came straight back, let the old session's last save land first.
	while loading[player] or leaving[player.UserId] do
		task.wait()
	end
	local cached = cache[player]
	if cached then
		return cached
	end
	if player.Parent == nil then
		return SaveSchema.new() :: any -- already gone: don't take the lock for nobody
	end
	if store == nil then
		cache[player] = SaveSchema.new() :: any
		return cache[player]
	end

	loading[player] = true
	local blob, outcome = nil, "error"
	for attempt = 1, LOAD_ATTEMPTS do
		blob, outcome = claimOnce(player)
		if outcome == "ok" or outcome == "tooNew" or player.Parent == nil then
			break
		end
		if attempt < LOAD_ATTEMPTS then
			task.wait(LOAD_RETRY_WAIT)
		end
	end
	loading[player] = nil

	if outcome == "ok" and blob then
		cache[player] = blob :: any
		owned[player] = true
	else
		cache[player] = SaveSchema.new() :: any
		if outcome == "locked" then
			player:Kick("Your save is still open on another server. Wait a minute, then rejoin.")
		elseif outcome == "tooNew" then
			player:Kick("This server is out of date. Please rejoin.")
		else
			warn("[SaveService] Playing unsaved this session:", player.Name)
		end
	end
	return cache[player]
end

local function collect(player: Player): { [string]: any }
	local out = {}
	for name, section in sections do
		local value = section.get(player)
		if value ~= nil then
			out[name] = value
		end
	end
	return out
end

-- Writes the player's sections. release = true when they're leaving (drops the lock).
function SaveService.save(player: Player, release: boolean?)
	if store == nil then
		return
	end
	while saving[player] do
		task.wait()
	end
	if not owned[player] then
		return
	end
	saving[player] = true
	local data = collect(player)
	local wrote = false
	local success, err
	local attempt = 0
	while true do
		attempt += 1
		success, err = pcall(function()
			(store :: DataStore):UpdateAsync(keyFor(player), function(raw)
				local blob = SaveSchema.write(raw, data, JOB_ID, os.time(), release == true)
				wrote = blob ~= nil
				return blob
			end)
		end)
		local pause = if success then nil else SaveSchema.retryWait(attempt, release == true)
		if pause == nil then
			break
		end
		warn("[SaveService] Last save failed for", player.Name, "trying again:", err)
		task.wait(pause)
	end
	saving[player] = nil
	if not success then
		warn("[SaveService] Save failed for", player.Name, err)
	elseif not wrote then
		warn("[SaveService] Another server owns this save now, not writing:", player.Name)
		owned[player] = nil
	elseif release then
		owned[player] = nil
	end
end

local function onPlayerRemoving(player: Player)
	local userId = player.UserId
	leaving[userId] = (leaving[userId] or 0) + 1
	for _, step in leaveSteps do
		local stepOk, stepErr = pcall(step, player)
		if not stepOk then
			warn("[SaveService] A leave step went wrong for", player.Name, stepErr)
		end
	end
	-- pcall so an error can't leave `leaving` stuck, which would block their next load.
	local success, err = pcall(function()
		while loading[player] do
			task.wait()
		end
		SaveService.save(player, true)
	end)
	if not success then
		warn("[SaveService] Leaving went wrong for", player.Name, err)
	end
	cache[player] = nil
	owned[player] = nil
	local left = leaving[userId] - 1
	leaving[userId] = if left > 0 then left else nil
	for _, section in sections do
		section.clear(player)
	end
end

function SaveService.start()
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	task.spawn(function()
		while true do
			task.wait(SaveSchema.AUTOSAVE_INTERVAL)
			for player in owned do
				task.spawn(SaveService.save, player, false)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for _, player in Players:GetPlayers() do
			pending += 1
			task.spawn(function()
				SaveService.save(player, true)
				pending -= 1
			end)
		end
		-- Players who already left aren't in GetPlayers, but their last save may still be going out.
		-- That's every solo session: the server closes because its only player left.
		while pending > 0 or next(leaving) ~= nil do
			task.wait()
		end
	end)
end

return SaveService
