--!strict
-- The main story's moving parts (docs/STORY.md), as pure logic.
--
-- Greying out: while a crewmate's Hollow (the boss of the world built from their problem, Data/Worlds
-- `from`) is still up, their color drains a little in the hub. Beating it brings their color back.
-- Each player has their own progress, so the client tints its own view from the "BossesCleared"
-- player attribute ("1,3"), which LevelService keeps up to date.
--
-- Story beats: short scenes the server plays once per save, when their moment comes (StoryService).
-- Some wait for "the day after" another beat, so the server keeps the day each beat happened on
-- (`seenOn`, the "story" save section).
--
-- The hub changes with the story too: decor placements can carry `showAfter` (only there once a beat
-- has happened) or `darkAfter` (lights off once it has). `lightWorld` undoes both once that world's
-- boss is beaten: the lights come back on and the `showAfter` part goes away again (the arcade after
-- Closing Time, the library's closing sign after The Big Hush, the Lakeday sign after world 6). The client applies them per player (hubLook).

local Story = {}

Story.GREY = 0.7 -- how far a greyed-out person's colors move toward grey (0 = none, 1 = fully grey)

export type Beat = {
	id: string, -- also the dialogue flag that marks it as seen
	dialogue: string, -- Data/Dialogue id
	after: "echoPick" | "boss" | "nextDay" | "rally" | "ready", -- when it plays ("ready": only from a button)
	world: number?, -- "boss": whose boss
	beat: string?, -- "nextDay": plays on any day after the day this beat happened
	who: string?, -- "rally": the side Bond friend who says yes to Saturday (Story.canRally)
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
	-- Act 2 opens the day after: Stillwater's sign goes up on the arcade, the arcade goes dark, Mr. Hollis
	-- greys out, and the Afterbell rings for a grown-up for the first time.
	{ id = "storyArcade", dialogue = "ArcadeGoesDark", after = "nextDay", beat = "storyBadge" },
	-- Closing Time falls: back in the hub the arcade lights up again and Mr. Hollis gets his color back.
	{ id = "storyArcadeBack", dialogue = "ArcadeLightsUp", after = "boss", world = 4 },
	-- The day after: Ms. Hale's Focus Plan closes the library early, Ms. Okafor greys out, and she hears
	-- the Afterbell for the first time since she was a kid.
	{ id = "storyLibrary", dialogue = "LibraryOnTheList", after = "nextDay", beat = "storyArcadeBack" },
	-- The Big Hush falls: back in the hub the closing sign is gone, Ms. Okafor has her color back, and she
	-- stops pretending she never heard the Afterbell.
	{ id = "storyLibraryBack", dialogue = "LibraryReopens", after = "boss", world = 5 },
	-- The day after: Stillwater buys the pier and cancels Lakeday, Mrs. Lim's first noodle stand goes with
	-- it and she greys out. Ms. Okafor tells the crew about the glass-flat lake she saw down there as a kid.
	{ id = "storyLake", dialogue = "LakeGoesStill", after = "nextDay", beat = "storyLibraryBack" },
	-- Last Lakeday falls: back in the hub the Lakeday sign is gone, Mrs. Lim has her color back and opens
	-- her stand for real, and Ms. Okafor asks to come along next time.
	{ id = "storyLakeBack", dialogue = "LakedayIsBack", after = "boss", world = 6 },
	-- Act 2's twist, the day after: Ms. Okafor finds out Ms. Hale used to be the art teacher, Rosa has her
	-- old sketchbook, and Ms. Hale says why she thinks feelings get in the way. Then she greys out: her
	-- own Hollow is up (world 7, pitched in the backlog).
	{ id = "storyHale", dialogue = "HalesHollow", after = "nextDay", beat = "storyLakeBack" },
	-- Office Hours falls: back in the hub Ms. Hale has her color back, gives Rosa back the art club, and
	-- says who A.P. is: Augustin Pale, Stillwater's founder. Sets up Act 3.
	{ id = "storyHaleBack", dialogue = "HaleComesBack", after = "boss", world = 7 },
	-- Act 3 opens the day after: Stillwater announces One Quiet Night (the whole town at the lake on
	-- Saturday), Priya works out Pale's plan to bottle everyone at once, Ms. Okafor says she's coming,
	-- and the crew decides to bring everyone they helped. The billboard gets a banner.
	{ id = "storyPale", dialogue = "OneQuietNight", after = "nextDay", beat = "storyHaleBack" },
	-- Rallying the town (Act 3 pitch, step 1): from the day after One Quiet Night, each side Bond friend at
	-- rank RALLY_RANK or higher agrees to show up on Saturday in a short scene. One a day, so they don't
	-- pile up. Friends below the rank wait until you raise your Bond with them.
	{ id = "rallyRosa", dialogue = "RallyRosa", after = "rally", who = "Rosa" },
	{ id = "rallyOkafor", dialogue = "RallyOkafor", after = "rally", who = "Okafor" },
	{ id = "rallyDale", dialogue = "RallyDale", after = "rally", who = "Dale" },
	{ id = "rallyPip", dialogue = "RallyPip", after = "rally", who = "Pip" },
	{ id = "rallyHollis", dialogue = "RallyHollis", after = "rally", who = "Hollis" },
	{ id = "rallyLim", dialogue = "RallyLim", after = "rally", who = "Lim" },
	{ id = "rallyJoe", dialogue = "RallyJoe", after = "rally", who = "Joe" },
	{ id = "rallyDex", dialogue = "RallyDex", after = "rally", who = "Dex" },
	-- Saturday night (Act 3 pitch, step 2): never plays by itself. From the day after One Quiet Night, the
	-- Evening shows an I'M READY button (Story.saturdayOpen) and the scene starts when the player taps it,
	-- so nobody misses it. Every rallied friend shouts one line (Story.shoutFlags).
	{ id = "storySaturday", dialogue = "SaturdayNight", after = "ready" },
	-- The finale (Act 3 pitch, step 3): The Quiet Architect falls, Pale is a tired man at a desk, Ms. Hale's
	-- message gets through to him, Stillwater closes, and the crew becomes the Underside's keepers.
	{ id = "storyFinale", dialogue = "TheQuietDesk", after = "boss", world = 8 },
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

-- The world built from this crewmate's problem, or nil if they don't have one. Worlds built from a
-- townsperson's problem (`town`) don't count: townsfolk grey out by their own rules (Story.TOWNSFOLK).
function Story.hollowWorld(worlds: { any }, who: string): number?
	for _, w in worlds do
		if w.from == who and not w.town then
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

-- Greyed out townspeople: grown-ups and kids in the hub. They start greying once a story beat has
-- played (`after`, a beat id). People with no world of their own get their color back once your side
-- Bond with them reaches `backAt`; people whose problem builds a world (`backWorld`) come back when that
-- world's Hollow falls (Isaac's call pending, see the backlog question; easy to change here).
export type Townsperson = {
	id: string, -- Data/SideBonds id
	after: string, -- Story.BEATS id
	backAt: number?, -- side Bond rank that brings their color back
	backWorld: number?, -- or: the world whose boss brings it back (it may not be built yet)
}

local TOWNSFOLK: { Townsperson } = {
	-- The first townspeople you see greying out (docs/STORY.md), from the scene after the Lonely Jukebox
	-- where Grandpa Joe stops waving.
	{ id = "Joe", after = "storyJukebox", backAt = 3 },
	{ id = "Pip", after = "storyJukebox", backAt = 3 },
	-- Act 2: Stillwater buys the arcade's block. Mr. Hollis stays grey until world 4, The Dark Arcade
	-- (built from his problem, Data/Worlds), is cleared.
	{ id = "Hollis", after = "storyArcade", backWorld = 4 },
	-- Then the library goes on Ms. Hale's closing list. Ms. Okafor stays grey until world 5, The Library
	-- Archive (built from her problem, Data/Worlds), is cleared.
	{ id = "Okafor", after = "storyLibrary", backWorld = 5 },
	-- Then Stillwater buys the pier and Lakeday is cancelled. Mrs. Lim stays grey until world 6, The Still
	-- Lake (built from her problem, Data/Worlds), is cleared.
	{ id = "Lim", after = "storyLake", backWorld = 6 },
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

-- True while this townsperson is greyed out. `ranks` is side Bond id -> rank, `cleared` the worlds whose
-- boss is beaten.
function Story.townGreyedOut(
	who: string,
	seen: { [string]: boolean },
	ranks: { [string]: number },
	cleared: { [number]: boolean }?
): boolean
	for _, person in TOWNSFOLK do
		if person.id == who then
			if not Story.happened(person.after, seen) then
				return false
			elseif person.backWorld ~= nil then
				return (cleared or {})[person.backWorld] ~= true
			end
			return (ranks[who] or 0) < (person.backAt or math.huge)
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

-- Today's day number and the day each beat happened on (beat id -> day), for "nextDay" beats.
export type Clock = {
	day: number,
	seenOn: { [string]: number },
}

-- Whether a beat's moment has come. "nextDay" and "rally" beats need the clock; without one they wait.
-- "rally" beats also need `seen` and the side Bond ranks (Story.rallyReady).
function Story.ready(
	beat: Beat,
	hasEcho: boolean,
	cleared: { [number]: boolean },
	clock: Clock?,
	seen: { [string]: boolean }?,
	ranks: { [string]: number }?
): boolean
	if not hasEcho then
		return false
	elseif beat.after == "rally" then
		return Story.rallyReady(beat, seen or {}, ranks or {}, clock)
	elseif beat.after == "ready" then
		return false -- only from its button (Story.saturdayOpen)
	elseif beat.after == "boss" then
		return beat.world ~= nil and cleared[beat.world] == true
	elseif beat.after == "nextDay" then
		local on = if clock and beat.beat then clock.seenOn[beat.beat] else nil
		return on ~= nil and (clock :: Clock).day > on
	end
	return true
end

-- Whether a beat is finished for good: seen, or skipped because a later beat already played.
function Story.done(beat: Beat, seen: { [string]: boolean }): boolean
	return seen[beat.id] == true or (beat.skipIf ~= nil and seen[beat.skipIf] == true)
end

-- The story beat to play now, or nil. `seen` holds dialogue flags, `hasEcho` is whether the pick is
-- made, `cleared` the worlds whose boss is beaten.
-- `clock` (optional) is for beats that wait a day, `ranks` (side Bond id -> rank) for the rally scenes.
function Story.nextBeat(
	seen: { [string]: boolean },
	hasEcho: boolean,
	cleared: { [number]: boolean }?,
	clock: Clock?,
	ranks: { [string]: number }?
): Beat?
	for _, beat in Story.BEATS do
		if not Story.done(beat, seen) and Story.ready(beat, hasEcho, cleared or {}, clock, seen, ranks) then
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

-- Notes today's day for every beat that has happened but has no day yet. Returns a new table and
-- whether anything changed. Old saves that saw a beat before days were kept get today: a "nextDay"
-- beat after it then plays tomorrow.
function Story.stamp(
	seen: { [string]: boolean },
	seenOn: { [string]: number },
	day: number
): ({ [string]: number }, boolean)
	local out = table.clone(seenOn)
	local changed = false
	for _, beat in BEATS do
		if out[beat.id] == nil and Story.happened(beat.id, seen) then
			out[beat.id] = day
			changed = true
		end
	end
	return out, changed
end

-- Cleans the "story" save section: { seenOn = { [beat id] = day } }. Bad entries are dropped.
function Story.fromSave(saved: any): { seenOn: { [string]: number } }
	local seenOn: { [string]: number } = {}
	local raw = if type(saved) == "table" then saved.seenOn else nil
	if type(raw) == "table" then
		for id, day in raw do
			if
				type(id) == "string"
				and type(day) == "number"
				and day == day
				and day >= 1
				and day < math.huge
				and day == math.floor(day)
			then
				seenOn[id] = day
			end
		end
	end
	return { seenOn = seenOn }
end

-- How a story-tagged hub part looks for this player: `showAfter` parts are only there once their beat
-- has happened, `darkAfter` parts turn their lights off once theirs has. Once `lightWorld` is cleared
-- both are undone: lights back on, `showAfter` parts gone again.
export type HubTags = { showAfter: string?, darkAfter: string?, lightWorld: number? }

-- Whether a tagged part (or sound) is back to normal because its `lightWorld` boss is beaten.
function Story.restored(tags: HubTags, cleared: { [number]: boolean }?): boolean
	return tags.lightWorld ~= nil and (cleared or {})[tags.lightWorld] == true
end

function Story.hubLook(
	tags: HubTags,
	seen: { [string]: boolean },
	cleared: { [number]: boolean }?
): { visible: boolean, dark: boolean }
	local back = Story.restored(tags, cleared)
	local visible = tags.showAfter == nil or (not back and Story.happened(tags.showAfter, seen))
	local dark = tags.darkAfter ~= nil and not back and Story.happened(tags.darkAfter, seen)
	return { visible = visible, dark = dark }
end

-- Whether an ambience spot is silent for this player: its `quietAfter` beat happened and its
-- `lightWorld` (if any) isn't cleared yet.
function Story.quiet(
	spot: { quietAfter: string?, lightWorld: number? },
	seen: { [string]: boolean },
	cleared: { [number]: boolean }?
): boolean
	return spot.quietAfter ~= nil
		and not Story.restored(spot, cleared)
		and Story.happened(spot.quietAfter, seen)
end

Story.DARK = 0.35 -- how much light a dark part keeps (0 = black)

-- A color with its lights off: drained to grey, then dimmed. { r, g, b } in 0 to 255.
function Story.dim(rgb: { number }): { number }
	local grey = Story.drain(rgb, 0.8)
	local out = {}
	for i = 1, 3 do
		out[i] = math.floor(grey[i] * Story.DARK + 0.5)
	end
	return out
end

-- Rallying the town (Act 3). After One Quiet Night (RALLY_AFTER), every side Bond friend at RALLY_RANK or
-- higher says yes to Saturday in their own short scene (the "rally" beats). Lower ranks wait.
Story.RALLY_AFTER = "storyPale"
Story.RALLY_RANK = 3

-- The rally beat for a side Bond friend, or nil if they don't have one.
function Story.rallyBeat(who: string): Beat?
	for _, beat in BEATS do
		if beat.after == "rally" and beat.who == who then
			return beat
		end
	end
	return nil
end

-- Whether this friend is ready to be asked: Act 3 has opened and your Bond is high enough.
function Story.canRally(who: string, seen: { [string]: boolean }, ranks: { [string]: number }): boolean
	return Story.rallyBeat(who) ~= nil
		and Story.happened(Story.RALLY_AFTER, seen)
		and (ranks[who] or 0) >= Story.RALLY_RANK
end

-- Whether a rally scene can play now: the friend can be asked, it's a day after One Quiet Night, and
-- no other rally scene played today (one a day).
function Story.rallyReady(
	beat: Beat,
	seen: { [string]: boolean },
	ranks: { [string]: number },
	clock: Clock?
): boolean
	if beat.who == nil or clock == nil or not Story.canRally(beat.who, seen, ranks) then
		return false
	end
	local opened = clock.seenOn[Story.RALLY_AFTER]
	if opened == nil or clock.day <= opened then
		return false
	end
	for _, other in BEATS do
		if other.after == "rally" and seen[other.id] and clock.seenOn[other.id] == clock.day then
			return false
		end
	end
	return true
end

-- Who has said yes to Saturday, in story order: friends you can rally whose rally scene has played.
function Story.rallied(seen: { [string]: boolean }, ranks: { [string]: number }): { string }
	local out = {}
	for _, beat in BEATS do
		if beat.after == "rally" and beat.who and seen[beat.id] and Story.canRally(beat.who, seen, ranks) then
			table.insert(out, beat.who)
		end
	end
	return out
end

-- Saturday night (Act 3, step 2). The player starts it with the I'M READY button in any Evening from the
-- day after One Quiet Night, instead of on a fixed day, so nobody misses it (Isaac's call (c) in the
-- backlog; easy to change here). It plays once.
Story.SATURDAY = "storySaturday"

-- Whether the I'M READY button shows right now. `block` is the calendar's time of day.
function Story.saturdayOpen(seen: { [string]: boolean }, clock: Clock?, block: string?): boolean
	if block ~= "Evening" or clock == nil or seen[Story.SATURDAY] then
		return false
	end
	local opened = clock.seenOn[Story.RALLY_AFTER]
	return Story.happened(Story.RALLY_AFTER, seen) and opened ~= nil and clock.day > opened
end

-- The flag that lets a friend's shout play in the Saturday scene ("shoutRosa"). The SaturdayNight nodes
-- for each friend carry it as their `ifFlag`.
function Story.shoutFlag(who: string): string
	return "shout" .. who
end

-- The shout flags to set right before Saturday starts: one per rallied friend, in story order. Anyone
-- who never said yes stays quiet.
function Story.shoutFlags(seen: { [string]: boolean }, ranks: { [string]: number }): { string }
	local out = {}
	for _, who in Story.rallied(seen, ranks) do
		table.insert(out, Story.shoutFlag(who))
	end
	return out
end

-- How the night ends, from how many friends showed up: "few" (0 to 2), "some" (3 to 5) or "all" (6+).
-- The scene's last crowd line picks by the "crowdSome" and "crowdAll" flags (Story.crowdFlags).
Story.CROWD_SOME = 3
Story.CROWD_ALL = 6

function Story.crowd(count: number): "few" | "some" | "all"
	if count >= Story.CROWD_ALL then
		return "all"
	elseif count >= Story.CROWD_SOME then
		return "some"
	end
	return "few"
end

-- The voices for world 8's boss fight (BattleResolver rule 13): one per rallied friend, in the order they
-- said yes, from Data/FinaleVoices. Friends with no line are skipped.
function Story.finaleVoices(
	rallied: { string },
	lines: { [string]: { name: string, line: string } }
): { { name: string, line: string } }
	local out = {}
	for _, who in rallied do
		local voice = lines[who]
		if voice then
			table.insert(out, { name = voice.name, line = voice.line })
		end
	end
	return out
end

-- Flags for the crowd line: "crowdSome" from CROWD_SOME friends, plus "crowdAll" from CROWD_ALL.
function Story.crowdFlags(count: number): { string }
	local size = Story.crowd(count)
	if size == "all" then
		return { "crowdSome", "crowdAll" }
	elseif size == "some" then
		return { "crowdSome" }
	end
	return {}
end

return Story
