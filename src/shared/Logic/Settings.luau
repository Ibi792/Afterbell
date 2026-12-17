--!strict
-- Player settings: music and sound effect volume, and whether they've seen the how-to-play cards.
-- Pure logic: SettingsService saves it as the "settings" section, the client applies the volumes to the
-- "Music" and "Effects" SoundGroups in SoundService.

local Settings = {}

Settings.MAX_VOLUME = 10 -- volume steps, 0 = off
Settings.DEFAULT_VOLUME = 7
Settings.KINDS = { "music", "effects" }

export type State = {
	music: number,
	effects: number,
	tutorialSeen: boolean,
}

function Settings.new(): State
	return { music = Settings.DEFAULT_VOLUME, effects = Settings.DEFAULT_VOLUME, tutorialSeen = false }
end

local function cleanVolume(v: any): number?
	if type(v) ~= "number" or v ~= v then
		return nil
	end
	return math.clamp(math.floor(v + 0.5), 0, Settings.MAX_VOLUME)
end

-- Cleans a saved settings section. `isNewPlayer` = they haven't picked their day 1 Echo yet.
-- Players who started before the cards existed skip them (they can still open them from Settings).
function Settings.fromSave(saved: any, isNewPlayer: boolean): State
	local state = Settings.new()
	if type(saved) == "table" then
		state.music = cleanVolume(saved.music) or state.music
		state.effects = cleanVolume(saved.effects) or state.effects
		state.tutorialSeen = saved.tutorialSeen == true
	end
	if not isNewPlayer then
		state.tutorialSeen = true
	end
	return state
end

-- Sets "music" or "effects" to a step (clamped and rounded). Returns nil for anything else.
function Settings.setVolume(state: State, kind: any, level: any): State?
	if kind ~= "music" and kind ~= "effects" then
		return nil
	end
	local v = cleanVolume(level)
	if v == nil then
		return nil
	end
	local result = table.clone(state);
	(result :: any)[kind] = v
	return result
end

function Settings.markSeen(state: State): State
	local result = table.clone(state)
	result.tutorialSeen = true
	return result
end

-- A volume step as a SoundGroup volume (0 to 1).
function Settings.scale(level: number): number
	return math.clamp(level, 0, Settings.MAX_VOLUME) / Settings.MAX_VOLUME
end

function Settings.toSave(state: State): any
	return { music = state.music, effects = state.effects, tutorialSeen = state.tutorialSeen }
end

return Settings
