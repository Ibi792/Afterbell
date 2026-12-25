--!strict
-- The main story's moving parts (docs/STORY.md), as pure logic.
--
-- Greying out: while a crewmate's Hollow (the boss of the world built from their problem, Data/Worlds
-- `from`) is still up, their color drains a little in the hub. Beating it brings their color back.
-- Each player has their own progress, so the client tints its own view from the "BossesCleared"
-- player attribute ("1,3"), which LevelService keeps up to date.
--
-- Story beats: short scenes the server plays once per save, when their moment comes (StoryService).

local Story = {}

Story.GREY = 0.7 -- how far a greyed-out person's colors move toward grey (0 = none, 1 = fully grey)

export type Beat = {
	id: string, -- also the dialogue flag that marks it as seen
	dialogue: string, -- Data/Dialogue id
	after: "echoPick" | "boss", -- when it plays
	world: number?, -- "boss": whose boss
	skipIf: string?, -- never plays once this flag is set (a later beat already told the player more)
}

-- In order. "echoPick": as soon as the player has an Echo (right after the day 1 pick, or on the next
-- join for saves from before the beat existed). "boss": back in the hub after `world`'s boss is beaten.
local BEATS: { Beat } = {
	{ id = "storyHeardIt", dialogue = "JunoHeardIt", after = "echoPick" },
	-- Between worlds: the jars and the grey suit, Grandpa Joe going quiet (after the Lonely Jukebox),
	-- then Ms. Hale's Focus Plan with a Stillwater logo on it (after The Final Exam). Saves that already
	-- saw the Act 1 ending skip them, so the story never runs backwards.
	{ id = "storyJukebox", dialogue = "AfterJukebox", after = "boss", world = 1, skipIf = "storyBadge" },
	{ id = "storyMemo", dialogue = "HalesMemo", after = "boss", world = 2, skipIf = "storyBadge" },
	-- The end of Act 1: The Critic falls and a Collector drops a Stillwater badge.
	{ id = "storyBadge", dialogue = "TheBadge", after = "boss", world = 3 },
}
Story.BEATS = BEATS

-- "1,3" from a set of cleared world ids. Sorted so it only changes when the set does.
function Story.encodeCleared(cleared: { [number]: boolean }): string
	local ids = {}
	for id, on in cleared do
		if on then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	local parts = {}
	for _, id in ids do
		table.insert(parts, tostring(id))
	end
	return table.concat(parts, ",")
end

-- Reads encodeCleared's string back. Anything that isn't a whole number is skipped.
function Story.decodeCleared(text: any): { [number]: boolean }
	local out: { [number]: boolean } = {}
	if type(text) ~= "string" then
		return out
	end
	for digits in string.gmatch(text, "%d+") do
		local n = tonumber(digits)
		if n then
			out[n] = true
		end
	end
	return out
end

-- The world built from this person's problem, or nil if they don't have one.
function Story.hollowWorld(worlds: { any }, who: string): number?
	for _, w in worlds do
		if w.from == who then
			return w.id
		end
	end
	return nil
end

-- True while this person's Hollow is still up.
function Story.greyedOut(worlds: { any }, who: string, cleared: { [number]: boolean }): boolean
	local world = Story.hollowWorld(worlds, who)
	return world ~= nil and cleared[world] ~= true
end

-- A color pulled toward its own grey (same brightness, less color). Works on { r, g, b } in 0 to 255.
function Story.drain(rgb: { number }, amount: number?): { number }
	local t = math.clamp(amount or Story.GREY, 0, 1)
	local r, g, b = rgb[1], rgb[2], rgb[3]
	local grey = 0.3 * r + 0.59 * g + 0.11 * b
	local function mix(c: number): number
		return math.floor(c + (grey - c) * t + 0.5)
	end
	return { mix(r), mix(g), mix(b) }
end

-- Greyed out townspeople: grown-ups and kids in the hub with no world of their own (yet). They start
-- greying once a story beat has played (`after`, a beat id), and get their color back once your side
-- Bond with them reaches `backAt` (Isaac's call pending, see the backlog question; easy to change here).
export type Townsperson = {
	id: string, -- Data/SideBonds id
	after: string, -- Story.BEATS id
	backAt: number, -- side Bond rank that brings their color back
}

local TOWNSFOLK: { Townsperson } = {
	-- The first townspeople you see greying out (docs/STORY.md), from the scene after the Lonely Jukebox
	-- where Grandpa Joe stops waving.
	{ id = "Joe", after = "storyJukebox", backAt = 3 },
	{ id = "Pip", after = "storyJukebox", backAt = 3 },
}
Story.TOWNSFOLK = TOWNSFOLK

local function beatById(id: string): Beat?
	for _, beat in BEATS do
		if beat.id == id then
			return beat
		end
	end
	return nil
end

-- Whether a beat has happened in this save's story: seen, or skipped because a later beat played
-- (a save past the Act 1 ending skipped the Jukebox scene, but the town still went grey).
function Story.happened(beatId: string, seen: { [string]: boolean }): boolean
	local beat = beatById(beatId)
	if beat == nil then
		return seen[beatId] == true
	end
	return seen[beat.id] == true or (beat.skipIf ~= nil and seen[beat.skipIf] == true)
end

-- True while this townsperson is greyed out. `ranks` is side Bond id -> rank.
function Story.townGreyedOut(who: string, seen: { [string]: boolean }, ranks: { [string]: number }): boolean
	for _, person in TOWNSFOLK do
		if person.id == who then
			return Story.happened(person.after, seen) and (ranks[who] or 0) < person.backAt
		end
	end
	return false
end

-- Beat ids that have happened, as "storyHeardIt,storyJukebox" for the "StorySeen" player attribute
-- (in story order, so it only changes when the set does). decodeCleared's twin is decodeSeen.
function Story.encodeSeen(seen: { [string]: boolean }): string
	local ids = {}
	for _, beat in BEATS do
		if Story.happened(beat.id, seen) then
			table.insert(ids, beat.id)
		end
	end
	return table.concat(ids, ",")
end

function Story.decodeSeen(text: any): { [string]: boolean }
	local out: { [string]: boolean } = {}
	if type(text) ~= "string" then
		return out
	end
	for id in string.gmatch(text, "[%w_]+") do
		out[id] = true
	end
	return out
end

-- Whether a beat's moment has come.
function Story.ready(beat: Beat, hasEcho: boolean, cleared: { [number]: boolean }): boolean
	if not hasEcho then
		return false
	elseif beat.after == "boss" then
		return beat.world ~= nil and cleared[beat.world] == true
	end
	return true
end

-- Whether a beat is finished for good: seen, or skipped because a later beat already played.
function Story.done(beat: Beat, seen: { [string]: boolean }): boolean
	return seen[beat.id] == true or (beat.skipIf ~= nil and seen[beat.skipIf] == true)
end

-- The story beat to play now, or nil. `seen` holds dialogue flags, `hasEcho` is whether the pick is
-- made, `cleared` the worlds whose boss is beaten.
function Story.nextBeat(seen: { [string]: boolean }, hasEcho: boolean, cleared: { [number]: boolean }?): Beat?
	for _, beat in Story.BEATS do
		if not Story.done(beat, seen) and Story.ready(beat, hasEcho, cleared or {}) then
			return beat
		end
	end
	return nil
end

-- Whether any beat is still waiting (seen or not yet ready). The server stops watching once this is false.
function Story.anyLeft(seen: { [string]: boolean }): boolean
	for _, beat in Story.BEATS do
		if not Story.done(beat, seen) then
			return true
		end
	end
	return false
end

return Story
