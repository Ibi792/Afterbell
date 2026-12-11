--!strict
-- Saves and loads player progress with DataStore, as one versioned blob per player.
-- Services register a "section" (calendar, stats, ...) and SaveService writes them all together
-- on autosave, when the player leaves, and when the server shuts down.
--
-- Uses UpdateAsync with a session lock (see Logic/SaveSchema): only the server that has the player
-- can write their save, so hopping servers can't roll progress back.
-- Fails soft: if DataStore is unavailable (e.g. Studio without API access), play continues unsaved.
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
	while loading[player] do
		task.wait()
	end
	local cached = cache[player]
	if cached then
		return cached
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
	local success, err = pcall(function()
		(store :: DataStore):UpdateAsync(keyFor(player), function(raw)
			local blob = SaveSchema.write(raw, data, JOB_ID, os.time(), release == true)
			wrote = blob ~= nil
			return blob
		end)
	end)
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
	while loading[player] do
		task.wait()
	end
	SaveService.save(player, true)
	for _, section in sections do
		section.clear(player)
	end
	cache[player] = nil
	owned[player] = nil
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
		while pending > 0 do
			task.wait()
		end
	end)
end

return SaveService
