--!strict
-- Saves and loads player progress with DataStore, as one blob per player.
-- Services register a "section" (calendar, stats, ...) and SaveService writes them all together
-- when the player leaves or the server shuts down.
-- Fails soft: if DataStore is unavailable (e.g. Studio without API access), play continues unsaved.
-- If a load fails, that player's save is NOT written this session, so a hiccup can't wipe progress.
-- TODO(backlog: Save schema v1): UpdateAsync, schema version, session locking.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local SaveService = {}

export type Section = {
	get: (player: Player) -> any,
	clear: (player: Player) -> (),
}

local STORE_NAME = "AfterbellSave_v1"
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
local loadFailed: { [Player]: boolean } = {}

local function keyFor(player: Player): string
	return "player_" .. player.UserId
end

function SaveService.register(name: string, section: Section)
	assert(sections[name] == nil, "Save section registered twice: " .. name)
	sections[name] = section
end

-- Returns the player's saved blob (empty table if new). Only hits DataStore once per session,
-- so every service can call this on join without extra requests.
function SaveService.load(player: Player): { [string]: any }
	while loading[player] do
		task.wait()
	end
	local cached = cache[player]
	if cached then
		return cached
	end

	local data: { [string]: any } = {}
	if store ~= nil then
		loading[player] = true
		local success, loaded = pcall(function()
			return (store :: DataStore):GetAsync(keyFor(player))
		end)
		loading[player] = nil
		if not success then
			warn("[SaveService] Load failed for", player.Name, loaded)
			loadFailed[player] = true
		elseif type(loaded) == "table" then
			data = loaded
		end
	end
	cache[player] = data
	return data
end

local function collect(player: Player): { [string]: any }
	local blob = table.clone(cache[player] or {})
	for name, section in sections do
		local value = section.get(player)
		if value ~= nil then
			blob[name] = value
		end
	end
	return blob
end

function SaveService.save(player: Player)
	if store == nil or loadFailed[player] then
		return
	end
	local blob = collect(player)
	local success, err = pcall(function()
		(store :: DataStore):SetAsync(keyFor(player), blob)
	end)
	if not success then
		warn("[SaveService] Save failed for", player.Name, err)
	end
end

local function onPlayerRemoving(player: Player)
	SaveService.save(player)
	for _, section in sections do
		section.clear(player)
	end
	cache[player] = nil
	loadFailed[player] = nil
end

function SaveService.start()
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	game:BindToClose(function()
		local pending = 0
		for _, player in Players:GetPlayers() do
			pending += 1
			task.spawn(function()
				SaveService.save(player)
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
	end)
end

return SaveService
