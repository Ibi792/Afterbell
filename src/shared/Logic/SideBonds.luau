--!strict
-- Side Bonds: people around school and town with their own storylines who never join the night party.
-- Like the classmate Bonds, but each rank plays a story beat, some ranks wait on a social stat, and
-- ranks unlock perks. Pure logic: SideBondService checks you're at their spot, plays what pick() says,
-- and hands out perks. Data lives in Data/SideBonds; their scenes are normal Data/Dialogue files.
--
-- How a side Bond plays out (see pick()):
--   Free time is After school, or the Evening if you haven't gone to the Underside today.
--   Outside free time, tapping them plays their short chat. It never uses time.
--   A gate ({ atRank, stat, need }) holds the story at a rank until that stat is high enough. Rank 0
--   means before you've met. While held, their "not yet" talk plays instead, and no time is used.
--   First hangout: their intro (you meet). Then at each rank, that rank's story beat plays once.
--   Once you've seen the beat for your rank but haven't ranked up yet, a casual hangout plays
--   (they rotate by day). Points come from the scenes' choices, like any dialogue.
--   Reaching the top rank plays the finale right away, and after that it's casual hangouts only.
-- Bond points share the "bonds" save and the Bonds rank table, so the slice cap is Bonds.SLICE_MAX_RANK.

local SideBonds = {}

SideBonds.TOP_RANK = 5 -- the finale plays here (Bonds.SLICE_MAX_RANK)

-- Perks the game knows how to give. Data can only use these, or a title perk (any id, with `title`).
SideBonds.KNOWN_PERKS = {
	freshEyes = true, -- every Style gain gets +1 point (StatsService modifier)
	colorTheory = true, -- Echo skills cost 1 less SP in battle (BattleResolver spDiscount)
	masterpiece = true, -- Rush hits harder (BattleResolver rushBoost)
}
SideBonds.FRESH_EYES_BONUS = 1 -- extra Style points per Style gain
SideBonds.COLOR_THEORY_DISCOUNT = 1 -- SP off each skill
SideBonds.MASTERPIECE_RUSH = 1.25 -- Rush multiplier for your share
SideBonds.TITLE_MAX = 24 -- characters, so it fits over a head on a phone

export type Gate = {
	atRank: number, -- 0 = before meeting
	stat: string, -- a Stats name
	need: number, -- the stat rank needed
	dialogue: string, -- plays while held ("not yet")
}

export type Perk = {
	id: string,
	name: string,
	text: string, -- one short line for the unlock toast
	title: string?, -- a title perk: this text shows over your head (cosmetic)
}

export type Def = {
	id: string, -- also their dialogue speaker id and Bond id
	name: string,
	role: string,
	look: string,
	problem: string,
	color: { number }, -- name tag and Bond panel color
	schedule: { string | false }, -- spot label per day, repeating. false = not around that day
	chat: string,
	intro: string,
	story: { string }, -- story[r] plays once at rank r (r = 1 .. TOP_RANK - 1)
	casual: { string }, -- between beats, and after the finale
	finale: string,
	gates: { Gate },
	perks: { [number]: Perk }, -- rank -> what it unlocks
}

export type Pick = {
	dialogue: string,
	isHangout: boolean, -- true = uses up the free time block when it ends
	held: boolean?, -- a stat gate is holding the story
}

-- Flag set once a scene has been played to the end. Same shape as classmate hangouts.
function SideBonds.seenFlag(sceneId: string): string
	return "seen" .. sceneId
end

-- Where they are on `day` (a spot label), or nil if they're not around that day.
function SideBonds.spotFor(def: Def, day: number): string?
	if #def.schedule == 0 then
		return nil
	end
	local index = (math.max(1, math.floor(day)) - 1) % #def.schedule + 1
	local spot = def.schedule[index]
	return if spot then spot else nil
end

-- After school, or an Evening you haven't spent in the Underside.
function SideBonds.isFreeTime(block: string, wentToUndersideToday: boolean): boolean
	return block == "AfterSchool" or (block == "Evening" and not wentToUndersideToday)
end

-- The gate holding the story right now, if any. `stage` is their rank, or 0 before meeting.
function SideBonds.heldBy(def: Def, stage: number, statRanks: { [string]: number }): Gate?
	for _, gate in def.gates do
		if gate.atRank == stage and (statRanks[gate.stat] or 0) < gate.need then
			return gate
		end
	end
	return nil
end

export type Context = {
	rank: number, -- Bond rank (1 if you haven't met yet)
	flags: { [string]: boolean },
	statRanks: { [string]: number },
	freeTime: boolean,
	day: number,
}

function SideBonds.met(def: Def, flags: { [string]: boolean }): boolean
	return flags[SideBonds.seenFlag(def.intro)] == true
end

-- What plays when you tap them.
function SideBonds.pick(def: Def, ctx: Context): Pick
	if not ctx.freeTime then
		return { dialogue = def.chat, isHangout = false }
	end
	local met = SideBonds.met(def, ctx.flags)
	local stage = if met then ctx.rank else 0
	local gate = SideBonds.heldBy(def, stage, ctx.statRanks)
	if gate then
		return { dialogue = gate.dialogue, isHangout = false, held = true }
	end
	if not met then
		return { dialogue = def.intro, isHangout = true }
	end
	if ctx.rank >= SideBonds.TOP_RANK then
		if ctx.flags[SideBonds.seenFlag(def.finale)] ~= true then
			return { dialogue = def.finale, isHangout = true }
		end
	else
		local beat = def.story[ctx.rank]
		if beat and ctx.flags[SideBonds.seenFlag(beat)] ~= true then
			return { dialogue = beat, isHangout = true }
		end
	end
	local index = (math.max(1, math.floor(ctx.day)) - 1) % #def.casual + 1
	return { dialogue = def.casual[index], isHangout = true }
end

-- True when the finale should play right after a hangout: top rank reached and not seen yet.
function SideBonds.finaleDue(def: Def, rank: number, flags: { [string]: boolean }): boolean
	return rank >= SideBonds.TOP_RANK and flags[SideBonds.seenFlag(def.finale)] ~= true
end

-- Every perk unlocked at `rank` or below, lowest rank first.
function SideBonds.perksAt(def: Def, rank: number): { Perk }
	local out = {}
	for r = 1, rank do
		local perk = def.perks[r]
		if perk then
			table.insert(out, perk)
		end
	end
	return out
end

-- Whether any side Bond has unlocked `perkId`. `ranks` = side Bond id -> rank (only people you've met).
function SideBonds.hasPerk(defs: { [string]: Def }, ranks: { [string]: number }, perkId: string): boolean
	for id, rank in ranks do
		local def = defs[id]
		if def then
			for _, perk in SideBonds.perksAt(def, rank) do
				if perk.id == perkId then
					return true
				end
			end
		end
	end
	return false
end

-- The title perk text to wear, if any (the highest-rank one wins).
function SideBonds.title(defs: { [string]: Def }, ranks: { [string]: number }): string?
	local best: string? = nil
	local bestRank = 0
	for id, rank in ranks do
		local def = defs[id]
		if def then
			for r = 1, rank do
				local perk = def.perks[r]
				if perk and perk.title and r > bestRank then
					best, bestRank = perk.title, r
				end
			end
		end
	end
	return best
end

-- Checks the data. Returns a list of problems (empty = fine).
function SideBonds.validate(
	defs: { [string]: Def },
	dialogues: { [string]: any },
	statNames: { string },
	spotLabels: { [string]: boolean },
	classmates: { [string]: any }
): { string }
	local problems = {}
	local function bad(id: string, why: string)
		table.insert(problems, id .. ": " .. why)
	end
	local isStat = {}
	for _, s in statNames do
		isStat[s] = true
	end
	local perkSeen = {}
	for id, def in defs do
		if def.id ~= id then
			bad(id, "id doesn't match its key")
		end
		if classmates[id] then
			bad(id, "is also a classmate id")
		end
		local function needDialogue(what: string, dialogueId: any)
			if type(dialogueId) ~= "string" or dialogues[dialogueId] == nil then
				bad(id, what .. " dialogue '" .. tostring(dialogueId) .. "' is missing")
			end
		end
		needDialogue("chat", def.chat)
		needDialogue("intro", def.intro)
		needDialogue("finale", def.finale)
		if #def.story ~= SideBonds.TOP_RANK - 1 then
			bad(
				id,
				string.format("needs %d story beats (one per rank below the top)", SideBonds.TOP_RANK - 1)
			)
		end
		for _, scene in def.story do
			needDialogue("story", scene)
		end
		if #def.casual == 0 then
			bad(id, "needs at least one casual hangout")
		end
		for _, scene in def.casual do
			needDialogue("casual", scene)
		end
		local around = false
		for _, spot in def.schedule do
			if spot then
				around = true
				if not spotLabels[spot] then
					bad(id, "schedule spot '" .. spot .. "' isn't in the hub")
				end
			end
		end
		if not around then
			bad(id, "is never around (schedule is all false)")
		end
		for _, gate in def.gates do
			if not isStat[gate.stat] then
				bad(id, "gate uses unknown stat '" .. tostring(gate.stat) .. "'")
			end
			if gate.atRank < 0 or gate.atRank >= SideBonds.TOP_RANK then
				bad(id, "gate rank " .. tostring(gate.atRank) .. " is out of range")
			end
			needDialogue("gate", gate.dialogue)
		end
		for rank, perk in def.perks do
			if rank < 1 or rank > SideBonds.TOP_RANK then
				bad(id, "perk at rank " .. tostring(rank) .. " is out of range")
			end
			if perk.title ~= nil then
				if type(perk.title) ~= "string" or #perk.title == 0 or #perk.title > SideBonds.TITLE_MAX then
					bad(id, "title perk needs a short title")
				end
			elseif not SideBonds.KNOWN_PERKS[perk.id] then
				bad(id, "perk '" .. tostring(perk.id) .. "' isn't one the game knows")
			end
			if perkSeen[perk.id] then
				bad(id, "perk '" .. perk.id .. "' is already given by " .. perkSeen[perk.id])
			end
			perkSeen[perk.id] = id
		end
	end
	return problems
end

return SideBonds
