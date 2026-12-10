--!strict
-- Saves and loads player progress with DataStore.
-- Fails soft: if DataStore is unavailable (e.g. Studio without API access), play continues unsaved.
-- TODO(backlog): session locking so two servers can't overwrite each other.

local DataStoreService = game:GetService("DataStoreService")

local SaveService = {}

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

local function keyFor(player: Player): string
	return "player_" .. player.UserId
end

function SaveService.load(player: Player): { [string]: any }?
	if store == nil then
		return nil
	end
	local success, data = pcall(function()
		return (store :: DataStore):GetAsync(keyFor(player))
	end)
	if not success then
		warn("[SaveService] Load failed for", player.Name, data)
		return nil
	end
	return data
end

function SaveService.save(player: Player, data: { [string]: any })
	if store == nil then
		return
	end
	local success, err = pcall(function()
		(store :: DataStore):SetAsync(keyFor(player), data)
	end)
	if not success then
		warn("[SaveService] Save failed for", player.Name, err)
	end
end

return SaveService
