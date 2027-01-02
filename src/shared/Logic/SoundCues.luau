--!strict
-- Which sound goes with what: button taps, battle events. Pure logic, used by the client's SoundController.
-- Sound names are keys of Data/Sounds.

local SoundCues = {}

local BACK_WORDS = { "close", "back", "cancel", "no", "not now", "leave", "x", "✕", "×" }
local CONFIRM_WORDS =
	{ "buy", "yes", "ok", "team up", "go", "start", "confirm", "pick", "equip", "rest", "accept" }

local function startsWithWord(text: string, words: { string }): boolean
	for _, w in words do
		if
			text == w
			or string.sub(text, 1, #w + 1) == w .. " "
			or string.sub(text, 1, #w + 1) == w .. "!"
		then
			return true
		end
	end
	return false
end

-- The sound for tapping a button, from its name and text. "back" for closing things, "confirm" for
-- saying yes or buying, "tap" for everything else. A button can pick its own with a "Sound" attribute.
function SoundCues.forButton(name: string, text: string, override: string?): string
	if override and override ~= "" then
		return override
	end
	local n = string.lower(name)
	local t = string.lower((string.gsub(text, "^%s+", "")))
	-- Names count only at the start ("CloseButton", "Back"), so "Feedback" isn't a back button.
	if string.match(n, "^close") or string.match(n, "^back") or startsWithWord(t, BACK_WORDS) then
		return "back"
	end
	if string.match(n, "^confirm") or string.match(n, "^buy") or startsWithWord(t, CONFIRM_WORDS) then
		return "confirm"
	end
	return "tap"
end

export type BattleEvent = {
	kind: string,
	effect: string?,
	amount: number?,
	crit: boolean?,
	affinity: string?,
}

-- The sound for one battle event as it plays out, or nil for none.
function SoundCues.forBattleEvent(e: BattleEvent): string?
	if e.kind == "hit" then
		if e.affinity == "null" or (e.amount or 0) <= 0 then
			return "guard" -- blocked: a clank
		end
		return if e.crit or e.affinity == "weak" then "crit" else "hit"
	elseif e.kind == "heal" or e.kind == "refill" or e.kind == "voice" or e.kind == "recolor" then
		return "heal"
	elseif e.kind == "item" then
		return if e.effect == "heal" or e.effect == "sp" then "heal" else "tap"
	elseif e.kind == "guard" then
		return "guard"
	end
	return nil
end

-- Which music loop to play. `battle` is the player's "Battle" attribute ("fight", "boss" or nil),
-- `inUnderside` their "InUnderside" attribute.
-- `override` (the opening cinematic's choice) wins over everything: a music name, or "none" for quiet.
function SoundCues.music(battle: string?, inUnderside: boolean, override: string?): string
	if override ~= nil and override ~= "" then
		return override
	elseif battle == "boss" then
		return "music_boss"
	elseif battle ~= nil then
		return "music_battle"
	elseif inUnderside then
		return "music_underside"
	end
	return "music_day"
end

-- The sound when a battle ends.
function SoundCues.forBattleEnd(won: boolean): string
	return if won then "win" else "lose"
end

return SoundCues
