--!strict
-- The shape of a player's save, how old saves upgrade, and the session lock.
-- Pure logic: SaveService wraps these in DataStore UpdateAsync calls.
--
-- Session lock: the server that has a player writes its JobId into the save. Another server
-- won't load or overwrite that save until the lock is released or goes stale (server crashed).

local SaveSchema = {}

SaveSchema.VERSION = 1
SaveSchema.LOCK_TIMEOUT = 300 -- seconds; a lock older than this is treated as abandoned
SaveSchema.AUTOSAVE_INTERVAL = 120 -- seconds; autosaves also refresh the lock
-- Seconds to wait before each retry of a failed last save. Kept short: a closing server gets 30 seconds.
SaveSchema.LEAVE_RETRY_WAITS = { 1, 2, 4 }

export type Lock = {
	jobId: string,
	at: number,
}

export type Blob = {
	version: number,
	calendar: any?,
	stats: any?,
	bonds: { [string]: number },
	flags: any?, -- dialogue flags, cleaned by Dialogue.flagsFromSave
	quiz: any?, -- Morning quiz progress, cleaned by Quiz.fromSave
	echo: any?, -- the player's Echo id, cleaned by EchoPick.fromSave
	items: any?, -- item bag, cleaned by Inventory.fromSave
	level: any?, -- pre-Swap single Echo level; only read to carry old saves over (OwnedEchoes.fromSave)
	echoes: any?, -- owned Echoes, their levels and boss clears, cleaned by OwnedEchoes.fromSave
	marks: any?, -- the player's Marks, cleaned by Wallet.fromSave
	gear: any?, -- owned and equipped gear, cleaned by Gear.fromSave
	settings: any?, -- volumes and the how-to-play flag, cleaned by Settings.fromSave
	outfit: any?, -- the outfit id you chose ("" = none), checked by Wardrobe.worn
	story: any?, -- the day each story beat happened on, cleaned by Story.fromSave
	lock: Lock?,
}

export type LoadResult = "ok" | "locked" | "tooNew"

-- Each entry upgrades a save from version N to N + 1.
local migrations: { [number]: (any) -> any } = {
	-- v0: the kickoff saves, { calendar = ..., stats = ... } with no version or bonds.
	[0] = function(old)
		return {
			version = 1,
			calendar = old.calendar,
			stats = old.stats,
			bonds = {},
		}
	end,
}

function SaveSchema.new(): Blob
	return { version = SaveSchema.VERSION, bonds = {} }
end

local function cleanBonds(bonds: any): { [string]: number }
	local result = {}
	if type(bonds) == "table" then
		for id, points in bonds do
			if type(id) == "string" and type(points) == "number" and points == points then
				result[id] = math.max(0, math.floor(points))
			end
		end
	end
	return result
end

-- Upgrades anything loaded from DataStore to the current version.
-- Returns nil if the save is from a newer version of the game (don't touch it).
function SaveSchema.migrate(raw: any): Blob?
	if type(raw) ~= "table" then
		return SaveSchema.new()
	end
	local data = table.clone(raw)
	local version = if type(data.version) == "number" then data.version else 0
	if version > SaveSchema.VERSION then
		return nil
	end
	while version < SaveSchema.VERSION do
		local step = migrations[version]
		assert(step, "No save migration from version " .. version)
		local lock = data.lock
		data = step(data)
		data.lock = lock
		version = data.version
	end
	data.bonds = cleanBonds(data.bonds)
	if type(data.calendar) ~= "table" then
		data.calendar = nil
	end
	if type(data.stats) ~= "table" then
		data.stats = nil
	end
	if type(data.lock) ~= "table" or type(data.lock.jobId) ~= "string" or type(data.lock.at) ~= "number" then
		data.lock = nil
	end
	return data :: Blob
end

function SaveSchema.isLockedByOther(blob: Blob, jobId: string, now: number): boolean
	local lock = blob.lock
	if lock == nil or lock.jobId == jobId then
		return false
	end
	return now - lock.at < SaveSchema.LOCK_TIMEOUT
end

-- Load step, run inside UpdateAsync. Returns what to write back (nil = write nothing) and why.
function SaveSchema.claim(raw: any, jobId: string, now: number): (Blob?, LoadResult)
	local blob = SaveSchema.migrate(raw)
	if blob == nil then
		return nil, "tooNew"
	end
	if SaveSchema.isLockedByOther(blob, jobId, now) then
		return nil, "locked"
	end
	blob.lock = { jobId = jobId, at = now }
	return blob, "ok"
end

-- How long to wait before trying a failed save again, or nil to give up. `attempt` is the try that just
-- failed (1 = the first). Only the save on leaving retries: a missed autosave gets another go soon anyway.
function SaveSchema.retryWait(attempt: number, release: boolean): number?
	return if release then SaveSchema.LEAVE_RETRY_WAITS[attempt] else nil
end

-- Save step, run inside UpdateAsync. Merges this server's sections into the stored save.
-- Returns nil (write nothing) if another server owns the save or it's from a newer game version.
-- release = true drops the lock (player left); otherwise the lock is refreshed.
function SaveSchema.write(
	raw: any,
	sections: { [string]: any },
	jobId: string,
	now: number,
	release: boolean
): Blob?
	local blob = SaveSchema.migrate(raw)
	if blob == nil or SaveSchema.isLockedByOther(blob, jobId, now) then
		return nil
	end
	local merged: any = table.clone(blob)
	for name, value in sections do
		if name ~= "version" and name ~= "lock" then
			merged[name] = value
		end
	end
	merged.bonds = cleanBonds(merged.bonds)
	merged.lock = if release then nil else { jobId = jobId, at = now }
	return merged :: Blob
end

return SaveSchema
