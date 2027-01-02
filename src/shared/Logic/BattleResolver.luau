--!strict
-- Turn-based battle rules. Pure logic: CombatService owns the timer and the remotes, this owns the rules.
--
-- How a battle runs:
--   1. new() builds the fighters. Phase is "choosing".
--   2. Each living party member gets one action with submit(): attack, skill, item or guard.
--      When the timer runs out, resolve() treats anyone who didn't pick as guarding.
--      A guard halves damage, blocks knockdowns and gives GUARD_SP back when its turn comes up.
--   3. resolve() plays the round. Guards go up first, then everyone acts fastest first
--      (CombatMath.turnOrder). Enemies pick a skill and a target with the rng you pass in.
--   4. Hitting a weakness (or a crit) knocks the target down. A fresh knockdown by a party member
--      gives them One More: the round pauses in phase "oneMore" and only that fighter picks.
--      resolve() again plays their bonus action and then the rest of the round.
--      An enemy that earns One More just acts again right away.
--   5. A downed fighter gets back up when its turn comes, then acts as normal.
--   6. The battle ends as soon as one side has nobody standing: phase "won" or "lost".
-- Every step returns a list of events for the client to animate.
--
-- Items come from a shared party bag passed to new(). Read state.items after the battle for what's left.
--   7. Rush: during a One More, if every enemy left is down, the actor can pick "rush". The whole party
--      piles in on every enemy. It ignores resistances, then the enemies scramble back up.
--   8. Echo rules. Each party fighter carries its Echo's `rule`. In so far:
--      - Tardy (delayTurn): Detention pushes an enemy to the back of the line. If it hasn't acted yet
--        this round it goes last this round; if it already acted (or is already last) it goes last next round.
--      - Vandal (punishActed): damage doubles against enemies who already acted this round.
--      - Reverb (repeatLastSkill): Encore replays the last damage or healing skill anyone used (ally or
--        enemy, not plain Attack, items or Rush) at half power, from Reverb's side.
--      - Bookmark (hpRewind): Dog-ear marks an ally's HP right now. When the round ends, if they're lower
--        than that (even knocked out), their HP goes back to the mark. Never rewinds downward.
--      - Mixtape (reverseLastEnemySkill): every enemy skill that does damage gets recorded (its biggest
--        single hit). BPM plays it back reversed: that much healing, to the ally picked if it was a
--        one-target skill, to the whole party if it hit everyone.
--      - Drip (styleStacks): taking a turn (not guarding) before any enemy has moved this round gives
--        a Style stack, up to 3. At 3, the next damaging Echo skill crits every target it hits
--        (1.5x, knockdown, One More) and the stacks reset. Plain Attack doesn't spend them.
--      - Overtime (restStacks, Priya): every guard (a picked one or a timeout) gives a Rest stack, up to
--        REST_MAX. Her next damaging Echo skill hits REST_POWER more per stack, and the stacks reset.
--        Plain Attack doesn't spend them. Isaac's note: resting makes you stronger.
--        Day Off (her evolved form, `restHeal`) also heals that share of her max HP on every guard.
--      World 2 winnable Echoes (Isaac approved the pitch):
--      - Eureka (eureka): its user's first damaging Echo skill each fight crits.
--      - Second Draft (secondDraft): once per fight, while its user is up, the first party member who
--        would be knocked out stays up at 1 HP.
--      - Snooze (snooze): its user always moves last in the round, and hits SNOOZE_MULTIPLIER harder.
--      - Shush (hush): while its user is up, enemy hit-everyone skills do SHUSH_MULTIPLIER damage to the party.
--      - Upswing (upswing): every hit its user lands on an enemy adds UPSWING_STEP to the whole party's
--        damage for the rest of the fight, up to UPSWING_MAX steps.
--      - Summit (summit): after its user guards, their skills cost no SP until they take a real turn.
--      World 3 winnable Echoes (Isaac approved the pitch):
--      - Footlight (shareLight): after its user takes a turn (not a guard), the light waits for the next
--        other party member to take one, even into next round. That whole turn hits LIGHT_MULTIPLIER harder.
--      - Hooray (cheerUp): once per fight, while its user is up, the first other party member to get knocked
--        out is right back up at CHEER_HP of their max. (Pitched for knockdowns, but the party has no
--        weaknesses so it never gets knocked down.) If Second Draft saves them first, the cheer is kept.
--      - Bravo (noResist): its user's hits treat "resist" as normal. "null" still blocks.
--      - Soundcheck (speakUp): once a round, after an enemy's skill hits its user, a small Gale hit goes back.
--        It never knocks down, so it can't waste a One More. Not during an ambush (caught off guard).
--      - Curtain Up (braver): its user hits BRAVE_STEP harder per round after the first, up to BRAVE_MAX.
--      - Perfect Ten (scorecard): while its user is up, each hit the party lands on an enemy is a point (a
--        Rush is one per enemy). At SCORE_GOAL, once that party turn is over, every enemy is knocked down and
--        whoever moved gets One More, so they can Rush. Once per fight.
--      - Evolved forms (Logic/Evolution) keep the rule with an upgrade from their Echo data:
--        Side B's `playbackBoost` multiplies BPM's healing, and Flow's `styleEasy` gives a stack for
--        moving before at least one living enemy instead of before all of them.
--      - Fanfare (partyHype): if Fanfare's user takes the first turn of the round (not a guard; guards go
--        up before anyone moves), the whole party hits HYPE_MULTIPLIER harder for the rest of that round,
--        Rush included. Stacks with Vandal's double damage.
--      - Laurel (standFirm): its user can't be knocked down. Once a round, the first enemy hit aimed at
--        the most hurt ally (lowest HP share, below full HP, not Laurel's user) lands on Laurel instead.
--        That includes that ally's share of a hit-everyone skill. Laurel's guard still halves it.
--      - Shuffle (passTheBaton): after its user takes a turn (not a guard), the teammate furthest back in
--        line who still has a move coming (not a guard) jumps to the front of the line.
--      - Wisp (fadeOut): after its user takes a turn (not a guard), enemies can't pick it as a target until
--        its next turn comes up (even into next round). Hit-everyone skills still reach it. If everyone
--        left standing has faded, enemies pick from all of them as normal.
--      - Refill (spRefill): its ally skills (Sip) give SP instead of HP, SP_REFILL_SHARE of the skill's
--        power. Only on a friend, never on Refill's user, so it can't top itself up.
--      - Singalong (chorus): when a round ends with Singalong's user standing, every party member who took
--        a turn that round (not a guard) and is still standing gets CHORUS_SP back. Once per member.
--   9. Timing tap: skills marked `timing` show a ring on the client. CombatService judges the tap
--      (Logic/TimingTap) and calls markTiming(). That skill's hits then do 1.2x. No tap = normal damage.
--  10. Swap (main character only, Isaac: like Persona): during their pick, a fighter with `canSwap`
--      can switch to another Echo they own with swap(). It's free, once per pick window (resolve()
--      opens a new one), and they still pick an action after. Skills, rule and stats follow the new
--      Echo and its level; HP and SP keep the same share of their max. Only before they've picked.
--  11. Side Bond perks (Logic/SideBonds, set by CombatService on the player's own fighter):
--      `spDiscount` takes that much off every skill's SP cost (never below 1), `rushBoost` multiplies
--      that fighter's share of a Rush, `timingBoost` multiplies hits that nailed the timing tap, and
--      `hpBonus` / `speedBonus` were already added to max HP and speed. All of them stay through a Swap.
--  12. Gear (Logic/Gear): CombatService folds the equipped weapon and charm into the same flat
--      bonuses (`attackBonus`, `spBonus`, `hpBonus`, `speedBonus`), so they also stay through a Swap.
--  13. Erasing (world 8's boss, Data/Enemies `erase`): the first round that starts with it at ERASE_AT of its
--      HP or lower, it erases the whole party's color ("erase" event). An erased fighter hits ERASE_SOFT as
--      hard, Rush share included. From the next round on, one voice a round (state.voices, the friends the
--      host rallied for Saturday, set by CombatService) shouts their line: it gives one erased ally their
--      color back ("voice" event, first in party order). Once nobody is erased, each leftover voice heals
--      the most hurt ally VOICE_HEAL of their max HP instead. Anyone still erased ERASE_ROUNDS rounds
--      after the erase finds their own color ("recolor" event), so the fight is always winnable.
-- Not in yet (later backlog items): damage variance.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local CombatMath = if script then require(script.Parent.CombatMath) else require("./CombatMath")

local BattleResolver = {}

BattleResolver.ATTACK_POWER = 30 -- plain Attack, Physical, free
BattleResolver.GUARD_SP = 3 -- SP a guard gives back
BattleResolver.RUSH_POWER = 50 -- per party member, on every enemy
BattleResolver.PUNISH_MULTIPLIER = 2 -- Vandal's hits on enemies who already acted
BattleResolver.STYLE_MAX = 3 -- Drip's Style stacks needed for a crit
BattleResolver.REST_MAX = 3 -- Overtime's Rest stacks
BattleResolver.SNOOZE_MULTIPLIER = 1.4 -- Snooze: moves last, hits harder
BattleResolver.SHUSH_MULTIPLIER = 0.7 -- Shush: enemy hit-everyone skills on the party
BattleResolver.UPSWING_STEP = 0.05 -- Upswing: party damage per landed hit
BattleResolver.UPSWING_MAX = 5 -- Upswing: steps (so up to +25%)
BattleResolver.LIGHT_MULTIPLIER = 1.2 -- Footlight: the next ally's turn
BattleResolver.CHEER_HP = 0.25 -- Hooray: share of max HP they pop back up with
BattleResolver.COUNTER_POWER = 20 -- Soundcheck: the hit back
BattleResolver.BRAVE_STEP = 0.1 -- Curtain Up: more damage per round
BattleResolver.BRAVE_MAX = 0.5 -- Curtain Up: the most it adds
BattleResolver.SCORE_GOAL = 10 -- Perfect Ten: hits needed
BattleResolver.REST_POWER = 0.5 -- extra damage per Rest stack on her next skill
BattleResolver.ENCORE_SHARE = 0.5 -- Reverb's Encore repeats at this share of the original power
BattleResolver.HYPE_MULTIPLIER = 1.1 -- Fanfare: the party's hits this round when it moves first
BattleResolver.SP_REFILL_SHARE = 0.25 -- Refill: SP given = this share of the ally skill's power (Sip 45 -> 11)
BattleResolver.CHORUS_SP = 3 -- Singalong: SP back at round end for each ally who took a turn
BattleResolver.ERASE_AT = 0.5 -- an erasing boss erases the party once its HP share is this low
BattleResolver.ERASE_SOFT = 0.6 -- an erased fighter's hits
BattleResolver.ERASE_ROUNDS = 4 -- rounds after the erase until anyone still erased finds their own color
BattleResolver.VOICE_HEAL = 0.15 -- a leftover voice heals the most hurt ally this share of max HP

-- Skill effects (Echo rules triggered by a no-damage skill) that work so far.
-- Skills with power 0 and no working effect are left out of the battle until their rule is in.
BattleResolver.EFFECTS = {
	delayTurn = true,
	repeatLastSkill = true,
	hpRewind = true,
	reverseLastEnemySkill = true,
}
BattleResolver.TURN_SECONDS = CombatMath.TURN_TIMER_SECONDS

export type Side = "party" | "enemy"
export type Phase = "choosing" | "oneMore" | "won" | "lost"
export type Rng = (min: number, max: number) -> number -- like math.random(min, max)

export type Skill = {
	id: string,
	name: string,
	element: string,
	power: number,
	spCost: number?, -- enemies don't use SP
	target: string, -- "one" | "all" | "ally" | "self"
	effect: string?, -- an Echo rule this skill triggers instead of damage
	timing: boolean?, -- shows the optional timing tap ring
	noKnockdown: boolean?, -- never knocks down (Soundcheck's hit back)
	refill: boolean?, -- Refill: gives SP instead of HP, and only to a friend (not the user)
}

export type Fighter = {
	id: string,
	name: string,
	side: Side,
	rare: boolean?, -- a Collector (Data/Enemies `rare`): the battle screen paints it Stillwater grey
	hp: number,
	maxHp: number,
	sp: number,
	maxSp: number,
	attack: number,
	defense: number,
	speed: number,
	affinities: { [string]: any }?,
	skills: { Skill },
	down: boolean,
	guarding: boolean,
	acted: boolean, -- acted this round (Vandal's rule reads this)
	delayed: boolean?, -- Tardy's Detention: goes last next round
	style: number?, -- Drip's Style stacks (0 to STYLE_MAX)
	rest: number?, -- Overtime's Rest stacks (0 to REST_MAX)
	restPower: number?, -- set only while a rested skill is landing
	bookmarkHp: number?, -- Bookmark's Dog-ear: HP to rewind to at round end
	bookmarkBy: string?, -- who placed the bookmark
	rule: string?, -- the Echo's signature rule, party only (Data/Echoes)
	echo: string?, -- the Echo's id, party only
	hyped: boolean?, -- Fanfare's hype is on: hits HYPE_MULTIPLIER harder this round
	covered: boolean?, -- Laurel already stepped in front of a hit this round
	faded: boolean?, -- Wisp faded out: enemies can't pick it until its next turn
	joinedIn: boolean?, -- took a real turn (not a guard) this round (Singalong reads this)
	lit: boolean?, -- set only while a turn under Footlight's light is playing
	spokeUp: boolean?, -- Soundcheck already hit back this round
	canSwap: boolean?, -- the main character: can Swap to another owned Echo mid-fight
	spDiscount: number?, -- side Bond perk: SP off every skill (BattleResolver.skillCost)
	rushBoost: number?, -- side Bond perk: this fighter's Rush share is multiplied by this
	timingBoost: number?, -- side Bond perk: timing tap hits are multiplied by this
	hpBonus: number?, -- side Bond perk: already in maxHp; kept so a Swap can add it back
	speedBonus: number?, -- side Bond perk: already in speed; kept so a Swap can add it back
	playbackBoost: number?, -- Side B: BPM heals this many times the recording
	styleEasy: boolean?, -- Flow: a Style stack for moving before at least one enemy
	restHeal: number?, -- Day Off: each guard heals this share of max HP
	eurekaUsed: boolean?, -- Eureka: the free crit is spent this fight
	summitFree: boolean?, -- Summit: guarded last turn, so skills are free
	attackBonus: number?, -- gear: already in attack; kept so a Swap can add it back
	itemBoost: number?, -- Mrs. Lim: snacks this fighter uses restore this many times as much
	robotBuddy: number?, -- Dex: flat damage the robot adds after each real turn
	spBonus: number?, -- gear: already in maxSp; kept so a Swap can add it back
	erases: boolean?, -- enemy: erases the party's color at ERASE_AT HP (Data/Enemies `erase`)
	erased: boolean?, -- party: color erased, hits ERASE_SOFT as hard until a voice brings it back
}

export type Action = {
	kind: "attack" | "skill" | "item" | "guard" | "rush",
	skill: string?, -- skill id, for kind = "skill"
	item: string?, -- item id, for kind = "item"
	target: string?, -- fighter id, for single-target actions
	timingHit: boolean?, -- the player nailed the timing tap (set by markTiming, never by the client)
}

export type Event = {
	kind: string, -- "round" | "guard" | "getUp" | "hit" | "heal" | "item" | "noItem" | "oneMore" | "rush"
	-- | "delay" | "style" | "rest" | "encore" | "mark" | "rewind" | "remix" | "ambush" | "swap" | "hype" | "cover"
	-- | "guardSp" | "baton" | "fade" | "refill" | "chorus" | "secondDraft" | "light" | "cheer" | "perfectTen"
	-- | "erase" | "voice" | "recolor" | "defeated" | "won" | "lost"
	effect: string?, -- for "item": "heal" or "sp". For "delay": "now" (this round) or "next" (next round)
	-- For "encore": "fizzle" when there was nothing to repeat (SP refunded); skillName is what got repeated
	-- For "remix": same idea for Mixtape; skillName is the enemy skill played back
	-- For "ambush": "party" (enemies skip round 1) or "enemy" (they got a free hit in first)
	-- For "voice": "heal" when nobody was erased, so the voice healed `target` by `amount` instead
	-- For "cover": actor is Laurel's user, target is the ally it protected (the "hit" right after lands on actor)
	actor: string?,
	target: string?,
	skill: string?,
	skillName: string?,
	amount: number?,
	affinity: string?,
	knockdown: boolean?,
	punish: boolean?, -- for "hit": Vandal's double damage kicked in
	crit: boolean?, -- for "hit": a critical hit (Drip at full Style)
	timing: boolean?, -- for "hit": the timing tap bonus kicked in
	line: string?, -- for "voice": what the friend shouts (skillName is their name)
}

-- A friend's voice for an erasing boss fight: who they are and the line they shout.
export type Voice = { name: string, line: string }

export type State = {
	upswing: number?, -- Upswing: steps of party damage built up this fight
	lightFrom: string?, -- Footlight: whose light is waiting for the next ally
	cheerUsed: boolean?, -- Hooray: the cheer is spent this fight
	score: number?, -- Perfect Ten: points so far
	tenUsed: boolean?, -- Perfect Ten: already gave its ten this fight
	draftUsed: boolean?, -- Second Draft: the 1 HP save is spent this fight
	fighters: { [string]: Fighter },
	partyIds: { string },
	enemyIds: { string },
	phase: Phase,
	round: number,
	actions: { [string]: Action },
	queue: { string }, -- who still acts this round
	oneMoreActor: string?,
	enemiesSkipRound: number?, -- the party ambushed them: enemies sit out this round
	items: { [string]: number }, -- the party's bag (item id -> count)
	lastSkill: Skill?, -- the last damage or healing skill anyone used (Reverb's Encore repeats it)
	lastEnemyHit: { name: string, amount: number, target: string }?, -- Mixtape's recording
	itemDefs: { [string]: any }, -- Data/Items
	swapped: { [string]: boolean }, -- who already Swapped in this pick window
	moved: boolean?, -- someone already took a (non-guard) turn this round (Fanfare reads this)
	voices: { Voice }?, -- friends who shout during an erase, in order (used up one a round)
	erasedRound: number?, -- the round an erasing boss erased the party (once per fight)
}

-- Base stats for a party member at a level. A first pass, tune freely.
function BattleResolver.partyStats(level: number)
	local l = math.max(1, math.floor(level))
	return {
		maxHp = 100 + l * 10,
		maxSp = 24 + l * 4,
		attack = 12 + l * 2,
		defense = 18 + l * 2,
		speed = 10 + l,
	}
end

-- A party fighter from an Echo (Data/Echoes) at a level. Skills unlock by level.
-- Skills with no power and no working effect belong to Echo rules that aren't in yet, so they're left out.
function BattleResolver.partyMember(id: string, name: string, echo: any, level: number): Fighter
	local stats = BattleResolver.partyStats(level)
	local skills: { Skill } = {}
	for _, skill in echo.skills do
		local usable = skill.power > 0
			or (skill.effect ~= nil and BattleResolver.EFFECTS[skill.effect] == true)
		if skill.unlockLevel <= level and usable then
			table.insert(skills, {
				id = skill.id,
				name = skill.name,
				element = skill.element,
				power = skill.power,
				spCost = skill.spCost,
				target = skill.target,
				effect = skill.effect,
				timing = if skill.timing then true else nil,
				refill = if echo.rule == "spRefill" and skill.target == "ally" then true else nil,
			})
		end
	end
	return {
		id = id,
		name = name,
		side = "party",
		hp = stats.maxHp,
		maxHp = stats.maxHp,
		sp = stats.maxSp,
		maxSp = stats.maxSp,
		attack = stats.attack,
		defense = stats.defense,
		speed = stats.speed,
		affinities = nil,
		skills = skills,
		down = false,
		guarding = false,
		acted = false,
		delayed = false,
		style = 0,
		rest = 0,
		rule = echo.rule,
		echo = echo.id,
		playbackBoost = echo.playbackBoost,
		styleEasy = echo.styleEasy,
		restHeal = echo.restHeal,
	}
end

-- An enemy fighter from Data/Enemies. `id` must be unique in the battle (e.g. "e1").
function BattleResolver.enemy(id: string, def: any): Fighter
	local skills: { Skill } = {}
	for _, skill in def.skills do
		table.insert(skills, {
			id = skill.id,
			name = skill.name,
			element = skill.element,
			power = skill.power,
			target = skill.target,
		})
	end
	return {
		id = id,
		name = def.name,
		side = "enemy",
		hp = def.hp,
		maxHp = def.hp,
		sp = 0,
		maxSp = 0,
		attack = def.attack,
		defense = def.defense,
		speed = def.speed,
		affinities = def.affinities,
		skills = skills,
		rare = def.rare == true,
		erases = if def.erase then true else nil,
		down = false,
		guarding = false,
		acted = false,
		delayed = false,
	}
end

function BattleResolver.new(
	party: { Fighter },
	enemies: { Fighter },
	items: { [string]: number }?,
	itemDefs: { [string]: any }?
): State
	assert(#party > 0 and #enemies > 0, "A battle needs both sides")
	local state: State = {
		fighters = {},
		partyIds = {},
		enemyIds = {},
		phase = "choosing",
		round = 1,
		actions = {},
		queue = {},
		oneMoreActor = nil,
		items = table.clone(items or {}),
		itemDefs = itemDefs or {},
		swapped = {},
	}
	for _, f in party do
		assert(state.fighters[f.id] == nil, "Duplicate fighter id " .. f.id)
		state.fighters[f.id] = table.clone(f)
		table.insert(state.partyIds, f.id)
	end
	for _, f in enemies do
		assert(state.fighters[f.id] == nil, "Duplicate fighter id " .. f.id)
		state.fighters[f.id] = table.clone(f)
		table.insert(state.enemyIds, f.id)
	end
	return state
end

local function alive(f: Fighter?): boolean
	return f ~= nil and f.hp > 0
end

local function livingIds(state: State, ids: { string }): { string }
	local out = {}
	for _, id in ids do
		if alive(state.fighters[id]) then
			table.insert(out, id)
		end
	end
	return out
end

function BattleResolver.livingParty(state: State): { string }
	return livingIds(state, state.partyIds)
end

function BattleResolver.livingEnemies(state: State): { string }
	return livingIds(state, state.enemyIds)
end

-- Side Bond battle perks, as totals from SideBonds.total: SP off skills, extra max HP and speed (flat),
-- and percent boosts for Rush and timing tap hits. Call once, when the fighter is built.
export type Perks = {
	spDiscount: number?,
	hpBonus: number?,
	speedBonus: number?,
	attackBonus: number?, -- gear
	spBonus: number?, -- gear: extra max SP
	itemBoost: number?, -- percent more from snacks (Mrs. Lim)
	robotBuddy: number?, -- flat extra damage after each real turn (Dex)
	rushBoost: number?, -- percent
	timingBoost: number?, -- percent
}
function BattleResolver.applyPerks(f: Fighter, perks: Perks)
	local function some(n: number?): number?
		return if n and n > 0 then n else nil
	end
	f.spDiscount = some(perks.spDiscount)
	f.hpBonus = some(perks.hpBonus)
	f.speedBonus = some(perks.speedBonus)
	f.maxHp += f.hpBonus or 0
	f.hp += f.hpBonus or 0
	f.speed += f.speedBonus or 0
	f.robotBuddy = some(perks.robotBuddy)
	f.itemBoost = if some(perks.itemBoost) then 1 + (perks.itemBoost :: number) / 100 else nil
	f.attackBonus = some(perks.attackBonus)
	f.spBonus = some(perks.spBonus)
	f.attack += f.attackBonus or 0
	f.maxSp += f.spBonus or 0
	f.sp += f.spBonus or 0
	f.rushBoost = if some(perks.rushBoost) then 1 + (perks.rushBoost :: number) / 100 else nil
	f.timingBoost = if some(perks.timingBoost) then 1 + (perks.timingBoost :: number) / 100 else nil
end

-- A fighter's weaknesses as "Frost, Blaze" (sorted), or nil if none (Grandpa Joe's scout perk).
function BattleResolver.weaknesses(f: Fighter): string?
	local out = {}
	for element, kind in f.affinities or {} do
		if kind == "weak" then
			table.insert(out, element)
		end
	end
	table.sort(out)
	return if #out > 0 then table.concat(out, ", ") else nil
end

-- What a skill really costs this fighter (side Bond discounts, never below 1 for a skill that costs SP).
function BattleResolver.skillCost(actor: Fighter, skill: Skill): number
	local cost = skill.spCost or 0
	if cost <= 0 or (actor.summitFree and actor.rule == "summit") then
		return 0
	end
	return math.max(1, cost - (actor.spDiscount or 0))
end

local function findSkill(f: Fighter, skillId: string?): Skill?
	for _, skill in f.skills do
		if skill.id == skillId then
			return skill
		end
	end
	return nil
end

-- Who still needs to pick an action right now.
function BattleResolver.waitingOn(state: State): { string }
	if state.phase == "oneMore" then
		local id = state.oneMoreActor
		if id and state.actions[id] == nil then
			return { id }
		end
		return {}
	end
	if state.phase ~= "choosing" then
		return {}
	end
	local out = {}
	for _, id in BattleResolver.livingParty(state) do
		if state.actions[id] == nil then
			table.insert(out, id)
		end
	end
	return out
end

-- Checks an action. Returns nil if it's fine, or a short reason it isn't.
function BattleResolver.check(state: State, actorId: string, action: any): string?
	if state.phase ~= "choosing" and state.phase ~= "oneMore" then
		return "battle is over"
	end
	local actor = state.fighters[actorId]
	if actor == nil or actor.side ~= "party" or not alive(actor) then
		return "not a fighter who can act"
	end
	if state.phase == "oneMore" and actorId ~= state.oneMoreActor then
		return "not your One More"
	end
	if type(action) ~= "table" then
		return "bad action"
	end
	if action.kind == "guard" then
		return nil
	end
	if action.kind == "rush" then
		if state.phase ~= "oneMore" or not BattleResolver.canRush(state) then
			return "can't Rush now"
		end
		return nil
	end
	local target = state.fighters[action.target]
	if action.kind == "item" then
		local def = state.itemDefs[action.item]
		if def == nil then
			return "unknown item"
		end
		-- Items other party members already picked this round are spoken for.
		local reserved = 0
		for otherId, other in state.actions do
			if otherId ~= actorId and other.kind == "item" and other.item == action.item then
				reserved += 1
			end
		end
		if (state.items[action.item] or 0) - reserved <= 0 then
			return "none left"
		end
		if def.target == "ally" and (target == nil or target.side ~= "party" or not alive(target)) then
			return "pick an ally"
		end
		return nil
	end
	if action.kind == "attack" then
		if target == nil or target.side ~= "enemy" or not alive(target) then
			return "pick an enemy"
		end
		return nil
	end
	if action.kind ~= "skill" then
		return "bad action"
	end
	local skill = findSkill(actor, action.skill)
	if skill == nil then
		return "unknown skill"
	end
	if actor.sp < BattleResolver.skillCost(actor, skill) then
		return "not enough SP"
	end
	if skill.target == "one" and (target == nil or target.side ~= "enemy" or not alive(target)) then
		return "pick an enemy"
	end
	if skill.target == "ally" and (target == nil or target.side ~= "party" or not alive(target)) then
		return "pick an ally"
	end
	if skill.refill and target == actor then
		return "pick a friend"
	end
	return nil
end

-- Locks in an action. Returns ok, and a reason when it's refused. You can change your pick until resolve().
function BattleResolver.submit(state: State, actorId: string, action: any): (boolean, string?)
	local problem = BattleResolver.check(state, actorId, action)
	if problem then
		return false, problem
	end
	state.actions[actorId] = {
		kind = action.kind,
		skill = if action.kind == "skill" then action.skill else nil,
		item = if action.kind == "item" then action.item else nil,
		target = if action.kind ~= "guard" then action.target else nil,
	}
	return true, nil
end

-- Swaps a fighter to another Echo (`echo` = a Data/Echoes entry) at `level`. Returns ok, a reason when
-- refused, and a "swap" event for the client. See rule 10 at the top.
function BattleResolver.swap(
	state: State,
	actorId: string,
	echo: any,
	level: number
): (boolean, string?, Event?)
	local actor = state.fighters[actorId]
	if actor == nil or actor.side ~= "party" or not actor.canSwap then
		return false, "can't Swap", nil
	end
	if table.find(BattleResolver.waitingOn(state), actorId) == nil then
		return false, "not picking now", nil
	end
	if state.swapped[actorId] then
		return false, "already swapped this turn", nil
	end
	if type(echo) ~= "table" or type(echo.id) ~= "string" or echo.owner ~= nil or echo.id == actor.echo then
		return false, "bad Echo", nil
	end
	local fresh = BattleResolver.partyMember(actor.id, actor.name, echo, level)
	local hpShare = if actor.maxHp > 0 then actor.hp / actor.maxHp else 1
	local spShare = if actor.maxSp > 0 then actor.sp / actor.maxSp else 1
	local oldMaxHp = math.max(1, actor.maxHp)
	local maxHp = fresh.maxHp + (actor.hpBonus or 0)
	actor.maxHp = maxHp
	if actor.bookmarkHp then
		-- Bookmark's mark keeps its share too, so it can't rewind past the new Echo's max.
		actor.bookmarkHp = math.clamp(math.ceil(actor.bookmarkHp * maxHp / oldMaxHp), 1, maxHp)
	end
	local maxSp = fresh.maxSp + (actor.spBonus or 0)
	actor.maxSp = maxSp
	actor.hp = math.clamp(math.ceil(hpShare * maxHp), 1, maxHp) -- alive stays alive
	actor.sp = math.clamp(math.floor(spShare * maxSp + 0.5), 0, maxSp)
	actor.attack = fresh.attack + (actor.attackBonus or 0)
	actor.defense = fresh.defense
	actor.speed = fresh.speed + (actor.speedBonus or 0)
	actor.skills = fresh.skills
	actor.rule = fresh.rule
	actor.echo = fresh.echo
	actor.summitFree = nil -- Summit's free turn belongs to Summit
	state.swapped[actorId] = true
	return true, nil, { kind = "swap", actor = actorId, skillName = echo.name, amount = math.floor(level) }
end

-- The timing skill this fighter picked, if their pick has a timing tap. Nil otherwise.
function BattleResolver.timingSkill(state: State, actorId: string): Skill?
	local action = state.actions[actorId]
	local actor = state.fighters[actorId]
	if action == nil or actor == nil or action.kind ~= "skill" then
		return nil
	end
	local skill = findSkill(actor, action.skill)
	if skill and skill.timing and skill.power > 0 then
		return skill
	end
	return nil
end

-- The player hit the timing tap for their current pick. Only works on a picked timing skill
-- that hasn't played yet. Returns whether the bonus was set.
function BattleResolver.markTiming(state: State, actorId: string): boolean
	if state.phase ~= "choosing" and state.phase ~= "oneMore" then
		return false
	end
	if BattleResolver.timingSkill(state, actorId) == nil then
		return false
	end
	state.actions[actorId].timingHit = true
	return true
end

function BattleResolver.ready(state: State): boolean
	return #BattleResolver.waitingOn(state) == 0
end

local function endCheck(state: State, events: { Event }): boolean
	if #BattleResolver.livingEnemies(state) == 0 then
		state.phase = "won"
		table.insert(events, { kind = "won" })
		return true
	end
	if #BattleResolver.livingParty(state) == 0 then
		state.phase = "lost"
		table.insert(events, { kind = "lost" })
		return true
	end
	return false
end

-- Applies one hit. Returns whether it was a fresh knockdown (One More).
-- Whether a living party member has this Echo rule (party-wide rules like Shush and Second Draft).
local function partyHasRule(state: State, rule: string): Fighter?
	for _, id in state.partyIds do
		local f = state.fighters[id]
		if f.rule == rule and f.hp > 0 then
			return f
		end
	end
	return nil
end

-- Curtain Up: how much harder its user hits by now.
local function bravery(state: State, f: Fighter): number
	if f.rule ~= "braver" then
		return 1
	end
	return 1 + math.min(BattleResolver.BRAVE_MAX, BattleResolver.BRAVE_STEP * (state.round - 1))
end

-- Perfect Ten: the party landed a hit on an enemy.
local function addPoint(state: State)
	if not state.tenUsed and partyHasRule(state, "scorecard") then
		state.score = math.min(BattleResolver.SCORE_GOAL, (state.score or 0) + 1)
	end
end

-- Perfect Ten's points for the screen, or nil when there's nothing to count.
function BattleResolver.scoreShown(state: State): number?
	if state.tenUsed or partyHasRule(state, "scorecard") == nil then
		return nil
	end
	return state.score or 0
end

local function hit(
	state: State,
	actor: Fighter,
	target: Fighter,
	skill: Skill,
	events: { Event },
	crit: boolean?,
	timing: boolean?
): boolean
	-- Vandal: enemies who already took their turn this round get hit twice as hard.
	local punish = actor.rule == "punishActed" and target.side ~= actor.side and target.acted
	local multiplier = (if punish then BattleResolver.PUNISH_MULTIPLIER else 1)
		* (if actor.hyped then BattleResolver.HYPE_MULTIPLIER else 1)
		* (if timing then actor.timingBoost or 1 else 1)
		* (actor.restPower or 1)
		* (if actor.lit then BattleResolver.LIGHT_MULTIPLIER else 1)
		* bravery(state, actor)
		* (if actor.rule == "snooze" then BattleResolver.SNOOZE_MULTIPLIER else 1)
		* (if actor.erased then BattleResolver.ERASE_SOFT else 1)
		* (if actor.side == "party" then 1 + BattleResolver.UPSWING_STEP * (state.upswing or 0) else 1)
		* (
			if actor.side == "enemy"
					and skill.target == "all"
					and partyHasRule(state, "hush")
				then BattleResolver.SHUSH_MULTIPLIER
				else 1
		)
	local result = CombatMath.computeHit(actor :: any, target :: any, {
		power = skill.power,
		element = skill.element :: any,
	}, {
		multiplier = if multiplier ~= 1 then multiplier else nil,
		crit = crit,
		timingHit = timing,
		ignoreResist = actor.rule == "noResist",
	})
	target.hp = math.max(0, target.hp - result.damage)
	-- Second Draft: once per fight, the first party member who'd be knocked out hangs on at 1 HP.
	local saver = if target.hp == 0
			and target.side == "party"
			and not state.draftUsed
		then partyHasRule(state, "secondDraft") or (if target.rule == "secondDraft" then target else nil)
		else nil
	if saver then
		target.hp = 1
		state.draftUsed = true
	end
	-- Upswing: each landed hit on an enemy lifts the whole party's damage a little.
	if actor.rule == "upswing" and target.side ~= actor.side and result.damage > 0 then
		state.upswing = math.min(BattleResolver.UPSWING_MAX, (state.upswing or 0) + 1)
	end
	if actor.side == "party" and target.side == "enemy" and result.damage > 0 then
		addPoint(state)
	end
	-- Laurel: rooted to the spot, so its user never gets knocked down (and gives no One More).
	if target.rule == "standFirm" or skill.noKnockdown then
		result.knockdown = false
		result.oneMore = false
	end
	if result.knockdown and target.hp > 0 then
		target.down = true
	end
	table.insert(events, {
		kind = "hit",
		actor = actor.id,
		target = target.id,
		skill = skill.id,
		skillName = skill.name,
		amount = result.damage,
		affinity = result.affinity,
		knockdown = result.knockdown and target.hp > 0,
		punish = if punish then true else nil,
		crit = if crit then true else nil,
		timing = if timing then true else nil,
	})
	if saver then
		table.insert(events, { kind = "secondDraft", actor = saver.id, target = target.id })
	end
	if target.hp == 0 then
		target.down = false
		table.insert(events, { kind = "defeated", target = target.id })
		-- Hooray: the first ally knocked out this fight pops right back up.
		local cheerer = if target.side == "party" and not state.cheerUsed
			then partyHasRule(state, "cheerUp")
			else nil
		if cheerer then
			state.cheerUsed = true
			target.hp = math.max(1, math.floor(target.maxHp * BattleResolver.CHEER_HP))
			table.insert(
				events,
				{ kind = "cheer", actor = cheerer.id, target = target.id, amount = target.hp }
			)
			return false
		end
	end
	return result.oneMore and target.hp > 0
end

local function attackSkill(): Skill
	return {
		id = "attack",
		name = "Attack",
		element = "Physical",
		power = BattleResolver.ATTACK_POWER,
		target = "one",
	}
end

-- Picks a living enemy-side target: the chosen one if it's still up, otherwise the first one left.
local function retarget(state: State, wanted: string?, ids: { string }): Fighter?
	local f = if wanted then state.fighters[wanted] else nil
	if alive(f) then
		return f
	end
	local left = livingIds(state, ids)
	return if #left > 0 then state.fighters[left[1]] else nil
end

local function useItem(state: State, actor: Fighter, action: Action, events: { Event })
	local id = action.item :: string
	local def = state.itemDefs[id]
	local left = state.items[id] or 0
	if def == nil or left <= 0 then
		table.insert(events, { kind = "noItem", actor = actor.id, skillName = if def then def.name else nil })
		return
	end
	state.items[id] = if left == 1 then nil else left - 1
	local targets: { Fighter } = {}
	if def.target == "party" then
		for _, pid in BattleResolver.livingParty(state) do
			table.insert(targets, state.fighters[pid])
		end
	else
		local t = retarget(state, action.target, state.partyIds)
		if t then
			table.insert(targets, t)
		end
	end
	for _, t in targets do
		local amount
		if def.effect == "sp" then
			local before = t.sp
			t.sp = math.min(t.maxSp, t.sp + math.floor(def.amount * (actor.itemBoost or 1)))
			amount = t.sp - before
		else
			local before = t.hp
			t.hp = math.min(t.maxHp, t.hp + math.floor(def.amount * (actor.itemBoost or 1)))
			amount = t.hp - before
		end
		table.insert(events, {
			kind = "item",
			actor = actor.id,
			target = t.id,
			skill = id,
			skillName = def.name,
			effect = def.effect,
			amount = amount,
		})
	end
end

-- Everyone still standing piles in on every enemy. No affinities, no knockdowns, then they get back up.
local function rush(state: State, actor: Fighter, events: { Event })
	local crew = BattleResolver.livingParty(state)
	table.insert(events, { kind = "rush", actor = actor.id, amount = #crew })
	for _, eid in BattleResolver.livingEnemies(state) do
		local enemy = state.fighters[eid]
		local total = 0
		for _, pid in crew do
			local plain = table.clone(enemy)
			plain.affinities = nil
			plain.guarding = false
			local member = state.fighters[pid]
			local result = CombatMath.computeHit(member :: any, plain :: any, {
				power = BattleResolver.RUSH_POWER,
				element = "Physical",
			}, {
				multiplier = (if member.hyped then BattleResolver.HYPE_MULTIPLIER else 1)
					* (member.rushBoost or 1)
					* bravery(state, member)
					* (if member.rule == "snooze" then BattleResolver.SNOOZE_MULTIPLIER else 1)
					* (if member.erased then BattleResolver.ERASE_SOFT else 1)
					* (1 + BattleResolver.UPSWING_STEP * (state.upswing or 0)),
			})
			total += result.damage
			-- Upswing: the user's share of a Rush counts as a landed hit.
			if member.rule == "upswing" and result.damage > 0 then
				state.upswing = math.min(BattleResolver.UPSWING_MAX, (state.upswing or 0) + 1)
			end
		end
		enemy.hp = math.max(0, enemy.hp - total)
		addPoint(state)
		enemy.down = false
		table.insert(events, {
			kind = "hit",
			actor = actor.id,
			target = eid,
			skill = "rush",
			skillName = "Rush",
			amount = total,
			affinity = "normal",
			knockdown = false,
		})
		if enemy.hp == 0 then
			table.insert(events, { kind = "defeated", target = eid })
		end
	end
end

-- Tardy: send the target to the back of the line. This round if it still has a turn coming
-- (and isn't already last), otherwise first thing next round.
local function delayTurn(state: State, actor: Fighter, skill: Skill, target: Fighter, events: { Event })
	local pos = table.find(state.queue, target.id)
	local now = pos ~= nil and pos < #state.queue
	if now then
		state.queue = CombatMath.pushToEnd(state.queue, target.id)
	else
		target.delayed = true
	end
	table.insert(events, {
		kind = "delay",
		actor = actor.id,
		target = target.id,
		skill = skill.id,
		skillName = skill.name,
		effect = if now then "now" else "next",
	})
end

-- Laurel: if this enemy hit is aimed at the party's most hurt ally, a Laurel user who hasn't covered
-- yet this round steps in and takes it. Returns who actually gets hit.
local function cover(state: State, actor: Fighter, target: Fighter, events: { Event }): Fighter
	if actor.side ~= "enemy" or target.side ~= "party" then
		return target
	end
	for _, id in state.partyIds do
		local laurel = state.fighters[id]
		if laurel.rule == "standFirm" and not laurel.covered and alive(laurel) and laurel ~= target then
			-- The most hurt ally Laurel could protect (lowest HP share, first one wins ties).
			local weakest: Fighter? = nil
			for _, pid in livingIds(state, state.partyIds) do
				local f = state.fighters[pid]
				if f ~= laurel and (weakest == nil or f.hp / f.maxHp < weakest.hp / weakest.maxHp) then
					weakest = f
				end
			end
			if weakest == target and target.hp < target.maxHp then
				laurel.covered = true
				table.insert(events, { kind = "cover", actor = laurel.id, target = target.id })
				return laurel
			end
		end
	end
	return target
end

-- Uses a damage or healing skill. Returns whether the actor earned One More.
local function applySkill(
	state: State,
	actor: Fighter,
	skill: Skill,
	targetId: string?,
	events: { Event },
	crit: boolean?,
	timing: boolean?
): boolean
	local foes = if actor.side == "party" then state.enemyIds else state.partyIds
	local friends = if actor.side == "party" then state.partyIds else state.enemyIds

	if skill.refill then
		-- Refill: SP to a friend. If the friend picked is gone, the next friend standing gets it.
		local target: Fighter? = state.fighters[targetId or ""]
		if not alive(target) or target == actor then
			target = nil
			for _, id in livingIds(state, friends) do
				if id ~= actor.id then
					target = state.fighters[id]
					break
				end
			end
		end
		if target == nil then
			actor.sp += BattleResolver.skillCost(actor, skill) -- nobody to give it to: SP back
			return false
		end
		local t = target :: Fighter
		local before = t.sp
		t.sp = math.min(t.maxSp, t.sp + math.floor(skill.power * BattleResolver.SP_REFILL_SHARE))
		table.insert(events, {
			kind = "refill",
			actor = actor.id,
			target = t.id,
			skill = skill.id,
			skillName = skill.name,
			amount = t.sp - before,
		})
		return false
	end

	if skill.target == "ally" or skill.target == "self" then
		local target = if skill.target == "self" then actor else retarget(state, targetId, friends)
		if target then
			local before = target.hp
			target.hp = math.min(target.maxHp, target.hp + skill.power)
			table.insert(events, {
				kind = "heal",
				actor = actor.id,
				target = target.id,
				skill = skill.id,
				skillName = skill.name,
				amount = target.hp - before,
			})
		end
		return false
	end

	local oneMore = false
	if skill.target == "all" then
		for _, id in livingIds(state, foes) do
			if not alive(state.fighters[id]) then
				continue -- Laurel got knocked out covering someone earlier in this same skill
			end
			local target = cover(state, actor, state.fighters[id], events)
			if hit(state, actor, target, skill, events, crit, timing) then
				oneMore = true
			end
		end
	else
		local target = retarget(state, targetId, foes)
		if target then
			oneMore = hit(state, actor, cover(state, actor, target, events), skill, events, crit, timing)
		end
	end
	return oneMore
end

-- The living fighter in this list who is hurt the most (lowest HP share). First one wins ties.
local function mostHurt(state: State, ids: { string }): Fighter?
	local best: Fighter? = nil
	for _, id in livingIds(state, ids) do
		local f = state.fighters[id]
		if best == nil or f.hp / f.maxHp < best.hp / best.maxHp then
			best = f
		end
	end
	return best
end

-- The living friend (not the actor) with the lowest SP share. First one wins ties.
local function lowestSp(state: State, actor: Fighter): string?
	local best: Fighter? = nil
	for _, id in livingIds(state, if actor.side == "party" then state.partyIds else state.enemyIds) do
		local f = state.fighters[id]
		if f ~= actor and (best == nil or f.sp / f.maxSp < best.sp / best.maxSp) then
			best = f
		end
	end
	return if best then best.id else nil
end

-- Reverb: replay the last skill anyone used, at half power, from Reverb's side.
-- Attacks go at the enemy Reverb picked (or all of them); heals go to the most hurt ally.
-- A repeated Sip (Refill) still gives SP, to the friend who's lowest on it.
-- Nothing to repeat yet: it fizzles and the SP comes back.
local function encore(state: State, actor: Fighter, skill: Skill, action: Action, events: { Event }): boolean
	local last = state.lastSkill
	if last == nil then
		actor.sp += BattleResolver.skillCost(actor, skill)
		table.insert(events, {
			kind = "encore",
			actor = actor.id,
			skill = skill.id,
			skillName = skill.name,
			effect = "fizzle",
		})
		return false
	end
	table.insert(events, {
		kind = "encore",
		actor = actor.id,
		skill = last.id,
		skillName = last.name,
	})
	local copy: Skill = {
		id = last.id,
		name = last.name,
		element = last.element,
		power = math.max(1, math.floor(last.power * BattleResolver.ENCORE_SHARE)),
		target = last.target,
		spCost = skill.spCost, -- so a Sip with no friend left gives Encore's SP back
		refill = last.refill,
	}
	local targetId = action.target
	if last.refill then
		targetId = lowestSp(state, actor)
	elseif last.target == "ally" then
		local friends = if actor.side == "party" then state.partyIds else state.enemyIds
		local hurt = mostHurt(state, friends)
		targetId = if hurt then hurt.id else nil
	end
	return applySkill(state, actor, copy, targetId, events, nil)
end

-- Mixtape: play the last enemy hit back reversed, as healing. Nothing recorded yet: fizzle, SP back.
local function remix(state: State, actor: Fighter, skill: Skill, action: Action, events: { Event })
	local rec = state.lastEnemyHit
	if rec == nil then
		actor.sp += BattleResolver.skillCost(actor, skill)
		table.insert(events, {
			kind = "remix",
			actor = actor.id,
			skill = skill.id,
			skillName = skill.name,
			effect = "fizzle",
		})
		return
	end
	table.insert(events, { kind = "remix", actor = actor.id, skill = skill.id, skillName = rec.name })
	local friends = if actor.side == "party" then state.partyIds else state.enemyIds
	local targets: { Fighter } = {}
	if rec.target == "all" then
		for _, id in livingIds(state, friends) do
			table.insert(targets, state.fighters[id])
		end
	else
		local t = retarget(state, action.target, friends)
		if t then
			table.insert(targets, t)
		end
	end
	local amount = math.floor(rec.amount * (actor.playbackBoost or 1) + 0.5)
	for _, t in targets do
		local before = t.hp
		t.hp = math.min(t.maxHp, t.hp + amount)
		table.insert(events, {
			kind = "heal",
			actor = actor.id,
			target = t.id,
			skill = skill.id,
			skillName = skill.name,
			amount = t.hp - before,
		})
	end
end

-- Soundcheck: if this enemy's skill just hit its user (events from `firstEvent` on), hit back a little.
local function speakUp(state: State, enemy: Fighter, events: { Event }, firstEvent: number)
	for i = firstEvent, #events do
		local e = events[i]
		local f = if e.kind == "hit"
				and e.actor == enemy.id
				and e.target
			then state.fighters[e.target]
			else nil
		if f and f.rule == "speakUp" and not f.spokeUp and alive(f) and alive(enemy) then
			f.spokeUp = true
			hit(state, f, enemy, {
				id = "speakup",
				name = "Soundcheck",
				element = "Gale",
				power = BattleResolver.COUNTER_POWER,
				target = "one",
				noKnockdown = true,
			}, events)
		end
	end
end

-- Runs one action. Returns whether the actor earned One More.
local function perform(state: State, actor: Fighter, action: Action, events: { Event }): boolean
	actor.acted = true
	if action.kind == "guard" then
		-- Every guard builds a little SP.
		local spBefore = actor.sp
		actor.sp = math.min(actor.maxSp, actor.sp + BattleResolver.GUARD_SP)
		if actor.sp > spBefore then
			table.insert(
				events,
				{ kind = "guardSp", actor = actor.id, target = actor.id, amount = actor.sp - spBefore }
			)
		end
		-- Overtime: taking a breather builds a Rest stack.
		if actor.rule == "restStacks" and (actor.rest or 0) < BattleResolver.REST_MAX then
			actor.rest = (actor.rest or 0) + 1
			table.insert(events, { kind = "rest", actor = actor.id, amount = actor.rest })
		end
		-- Day Off: the breather also heals a little.
		if actor.rule == "restStacks" and actor.restHeal and actor.hp < actor.maxHp then
			local before = actor.hp
			actor.hp = math.min(actor.maxHp, actor.hp + math.max(1, math.floor(actor.maxHp * actor.restHeal)))
			table.insert(
				events,
				{ kind = "heal", actor = actor.id, target = actor.id, amount = actor.hp - before }
			)
		end
		return false
	end
	if action.kind == "item" then
		useItem(state, actor, action, events)
		return false
	end
	if action.kind == "rush" then
		rush(state, actor, events)
		return false
	end
	local skill = if action.kind == "attack" then attackSkill() else findSkill(actor, action.skill)
	if skill == nil then
		return false
	end
	local cost = BattleResolver.skillCost(actor, skill)
	local fellBack = false
	if actor.sp < cost then
		-- Ran out of SP since picking (can't happen yet, but keep it safe): fall back to Attack.
		skill = attackSkill()
		cost = 0
		fellBack = true
	end
	actor.sp -= cost
	local foes = if actor.side == "party" then state.enemyIds else state.partyIds

	if skill.effect == "delayTurn" then
		local target = retarget(state, action.target, foes)
		if target then
			delayTurn(state, actor, skill, target, events)
		end
		return false
	end

	if skill.effect == "hpRewind" then
		local friends = if actor.side == "party" then state.partyIds else state.enemyIds
		local target = retarget(state, action.target, friends)
		if target then
			target.bookmarkHp = target.hp
			target.bookmarkBy = actor.id
			table.insert(events, {
				kind = "mark",
				actor = actor.id,
				target = target.id,
				skill = skill.id,
				skillName = skill.name,
				amount = target.hp,
			})
		end
		return false
	end

	if skill.effect == "repeatLastSkill" then
		return encore(state, actor, skill, action, events)
	end

	if skill.effect == "reverseLastEnemySkill" then
		remix(state, actor, skill, action, events)
		return false
	end

	-- Drip: at full Style, this Echo skill crits everything it hits and spends the stacks.
	local crit = action.kind == "skill"
		and not fellBack
		and actor.rule == "styleStacks"
		and skill.power > 0
		and (actor.style or 0) >= BattleResolver.STYLE_MAX
	if crit then
		actor.style = 0
	end
	-- Eureka: the first damaging Echo skill of the fight crits.
	if
		action.kind == "skill"
		and not fellBack
		and actor.rule == "eureka"
		and skill.power > 0
		and not actor.eurekaUsed
	then
		actor.eurekaUsed = true
		crit = true
	end

	-- Overtime: a rested skill hits harder and spends the stacks.
	local rested = action.kind == "skill"
		and not fellBack
		and actor.rule == "restStacks"
		and skill.power > 0
		and (actor.rest or 0) > 0
	if rested then
		actor.restPower = 1 + BattleResolver.REST_POWER * (actor.rest :: number)
		actor.rest = 0
	end

	local firstEvent = #events + 1
	-- Timing tap: only for the skill that was picked (not a fallback Attack).
	local timing = action.kind == "skill" and action.timingHit == true and skill.timing == true
	local oneMore = applySkill(state, actor, skill, action.target, events, crit, timing)
	actor.restPower = nil
	if actor.side == "enemy" then
		-- Mixtape records the enemy's biggest hit from this skill.
		local biggest = 0
		for i = firstEvent, #events do
			local e = events[i]
			if e.kind == "hit" and e.actor == actor.id and (e.amount or 0) > biggest then
				biggest = e.amount :: number
			end
		end
		if biggest > 0 then
			state.lastEnemyHit = { name = skill.name, amount = biggest, target = skill.target }
		end
		speakUp(state, actor, events, firstEvent)
	end
	if action.kind == "skill" then
		-- Reverb can repeat this one later.
		state.lastSkill = {
			id = skill.id,
			name = skill.name,
			element = skill.element,
			power = skill.power,
			target = skill.target,
			refill = skill.refill,
		}
	end
	return oneMore
end

-- An enemy's pick: a random skill on a random living party member. Wisp's faded users are skipped
-- unless nobody else is left.
local function enemyAction(state: State, enemy: Fighter, rng: Rng): Action
	local skill = enemy.skills[rng(1, #enemy.skills)]
	local living = BattleResolver.livingParty(state)
	local targets = {}
	for _, id in living do
		if not state.fighters[id].faded then
			table.insert(targets, id)
		end
	end
	if #targets == 0 then
		targets = living
	end
	local target = if #targets > 0 then targets[rng(1, #targets)] else nil
	return { kind = "skill", skill = skill.id, target = target }
end

-- Whether any party fighter's color is still erased.
function BattleResolver.anyErased(state: State): boolean
	for _, id in state.partyIds do
		if state.fighters[id].erased then
			return true
		end
	end
	return false
end

-- Erasing (rule 13), at the start of a round: the boss erases the party once, then one voice a round
-- brings a color back (or heals once nobody is erased), and after ERASE_ROUNDS the rest come back alone.
local function erasing(state: State, events: { Event })
	if state.erasedRound == nil then
		for _, id in state.enemyIds do
			local boss = state.fighters[id]
			if boss.erases and alive(boss) and boss.hp <= boss.maxHp * BattleResolver.ERASE_AT then
				state.erasedRound = state.round
				for _, pid in state.partyIds do
					state.fighters[pid].erased = true
				end
				table.insert(events, { kind = "erase", actor = boss.id })
				return
			end
		end
		return
	end
	local voices = state.voices
	if voices and #voices > 0 then
		local voice = table.remove(voices, 1) :: Voice
		-- Living allies first, so the color goes where it can be used.
		local pick: Fighter? = nil
		for _, pid in state.partyIds do
			local f = state.fighters[pid]
			if f.erased and (pick == nil or (alive(f) and not alive(pick))) then
				pick = f
			end
		end
		if pick then
			pick.erased = nil
			table.insert(
				events,
				{ kind = "voice", target = pick.id, skillName = voice.name, line = voice.line }
			)
		else
			local hurt = mostHurt(state, BattleResolver.livingParty(state))
			local amount = 0
			if hurt then
				local before = hurt.hp
				hurt.hp = math.min(hurt.maxHp, hurt.hp + math.floor(hurt.maxHp * BattleResolver.VOICE_HEAL))
				amount = hurt.hp - before
			end
			table.insert(events, {
				kind = "voice",
				target = if hurt then hurt.id else nil,
				skillName = voice.name,
				line = voice.line,
				amount = amount,
				effect = "heal",
			})
		end
	end
	if state.round >= state.erasedRound + BattleResolver.ERASE_ROUNDS then
		for _, pid in state.partyIds do
			local f = state.fighters[pid]
			if f.erased then
				f.erased = nil
				table.insert(events, { kind = "recolor", target = pid })
			end
		end
	end
end

local function startRound(state: State, events: { Event })
	for _, id in BattleResolver.livingParty(state) do
		if state.actions[id] == nil then
			state.actions[id] = { kind = "guard" } -- timer ran out
		end
	end
	local living = {}
	state.moved = false
	for _, f in state.fighters do
		f.acted = false
		f.guarding = false
		f.hyped = nil
		f.covered = nil
		f.joinedIn = nil
		f.spokeUp = nil
		if alive(f) then
			table.insert(living, f)
		end
	end
	table.insert(events, { kind = "round", amount = state.round })
	erasing(state, events)
	-- Guards go up before anyone moves, so a slow guard still blocks a fast hit.
	for _, id in state.partyIds do
		local action = state.actions[id]
		if action and action.kind == "guard" and alive(state.fighters[id]) then
			state.fighters[id].guarding = true
			table.insert(events, { kind = "guard", actor = id })
		end
	end
	state.queue = CombatMath.turnOrder(living :: any)
	if state.enemiesSkipRound == state.round then
		-- Ambushed: the enemies are still spinning around this round.
		local partyOnly = {}
		for _, id in state.queue do
			if state.fighters[id].side == "party" then
				table.insert(partyOnly, id)
			end
		end
		state.queue = partyOnly
		state.enemiesSkipRound = nil
	end
	-- Anyone Tardy delayed last round goes last now, in the order they'd normally have gone.
	local late = {}
	for _, id in state.queue do
		local f = state.fighters[id]
		if f.delayed then
			f.delayed = false
			table.insert(late, id)
		end
	end
	for _, id in late do
		state.queue = CombatMath.pushToEnd(state.queue, id)
	end
	-- Snooze always goes last (after anyone Tardy delayed).
	for _, id in table.clone(state.queue) do
		if state.fighters[id].rule == "snooze" then
			state.queue = CombatMath.pushToEnd(state.queue, id)
		end
	end
end

-- Who is likely to move next round, for the battle screen's turn order strip: everyone still standing by
-- speed, anyone Tardy delayed at the back, Snooze last. A preview only; the round itself decides.
function BattleResolver.previewOrder(state: State): { string }
	local living = {}
	for _, list in { state.partyIds, state.enemyIds } do
		for _, id in list do
			local f = state.fighters[id]
			if alive(f) then
				table.insert(living, f)
			end
		end
	end
	local order = CombatMath.turnOrder(living :: any)
	for _, id in table.clone(order) do
		if state.fighters[id].delayed then
			order = CombatMath.pushToEnd(order, id)
		end
	end
	for _, id in table.clone(order) do
		if state.fighters[id].rule == "snooze" then
			order = CombatMath.pushToEnd(order, id)
		end
	end
	return order
end

-- True while no enemy has taken a turn yet this round.
local function noEnemyActed(state: State): boolean
	for _, id in state.enemyIds do
		if state.fighters[id].acted then
			return false
		end
	end
	return true
end

-- Flow: at least one living enemy hasn't moved yet this round.
local function someEnemyStillToAct(state: State): boolean
	for _, id in state.enemyIds do
		local f = state.fighters[id]
		if alive(f) and not f.acted then
			return true
		end
	end
	return false
end

-- Drip: beat every enemy to the punch and gain a Style stack (up to STYLE_MAX).
local function gainStyle(actor: Fighter, events: { Event })
	local before = actor.style or 0
	if before >= BattleResolver.STYLE_MAX then
		return
	end
	actor.style = before + 1
	table.insert(events, { kind = "style", actor = actor.id, amount = actor.style })
end

-- Fanfare: it moved first, so the whole party (standing or not) hits harder for the rest of the round.
local function hypeParty(state: State, actor: Fighter, events: { Event })
	for _, id in state.partyIds do
		state.fighters[id].hyped = true
	end
	table.insert(events, { kind = "hype", actor = actor.id })
end

-- Footlight: steps into a waiting light, if it's someone else's. Call before a real (non-guard) turn.
local function stepIntoLight(state: State, actor: Fighter, events: { Event })
	local from = state.lightFrom
	if from ~= nil and from ~= actor.id then
		state.lightFrom = nil
		actor.lit = true
		table.insert(events, { kind = "light", actor = from, target = actor.id })
	end
end

-- Footlight: the turn is over. Its user leaves the light on for the next ally.
local function leaveLight(state: State, actor: Fighter)
	actor.lit = nil
	if actor.rule == "shareLight" then
		state.lightFrom = actor.id
	end
end

-- Perfect Ten: at 10 points every enemy goes down. Returns true if it happened (the actor gets One More).
local function giveTen(state: State, actor: Fighter, events: { Event }): boolean
	local judge = partyHasRule(state, "scorecard")
	if
		state.tenUsed
		or judge == nil
		or (state.score or 0) < BattleResolver.SCORE_GOAL
		or not alive(actor)
	then
		return false
	end
	state.tenUsed = true
	for _, id in BattleResolver.livingEnemies(state) do
		state.fighters[id].down = true
	end
	table.insert(events, { kind = "perfectTen", actor = judge.id })
	return true
end

-- Wisp: after a real move, fade out until its next turn.
local function fadeOut(actor: Fighter, events: { Event })
	actor.faded = true
	table.insert(events, { kind = "fade", actor = actor.id })
end

-- Shuffle: the teammate furthest back in line (with a real move coming) jumps to the front.
local function passBaton(state: State, actor: Fighter, events: { Event })
	for pos = #state.queue, 2, -1 do
		local id = state.queue[pos]
		local f = state.fighters[id]
		local action = state.actions[id]
		if f.side == "party" and id ~= actor.id and alive(f) and action and action.kind ~= "guard" then
			table.remove(state.queue, pos)
			table.insert(state.queue, 1, id)
			table.insert(events, { kind = "baton", actor = actor.id, target = id })
			return
		end
	end
end

-- Singalong: everyone who joined in this round gets a little SP back. One singer is enough.
local function chorus(state: State, events: { Event })
	local singer: Fighter? = nil
	for _, id in BattleResolver.livingParty(state) do
		if state.fighters[id].rule == "chorus" then
			singer = state.fighters[id]
			break
		end
	end
	if singer == nil then
		return
	end
	for _, id in BattleResolver.livingParty(state) do
		local f = state.fighters[id]
		if f.joinedIn and f.sp < f.maxSp then
			local before = f.sp
			f.sp = math.min(f.maxSp, f.sp + BattleResolver.CHORUS_SP)
			table.insert(
				events,
				{ kind = "chorus", actor = (singer :: Fighter).id, target = id, amount = f.sp - before }
			)
		end
	end
end

-- Bookmark: anyone marked this round gets their HP back if it dropped since the mark.
local function rewindBookmarks(state: State, events: { Event })
	for _, id in state.partyIds do
		local f = state.fighters[id]
		local mark = f.bookmarkHp
		if mark ~= nil then
			if f.hp < mark then
				local gained = mark - f.hp
				f.hp = mark
				f.down = false
				table.insert(events, {
					kind = "rewind",
					actor = f.bookmarkBy,
					target = id,
					amount = gained,
				})
			end
			f.bookmarkHp = nil
			f.bookmarkBy = nil
		end
	end
end

local function endRound(state: State)
	state.round += 1
	state.actions = {}
	state.queue = {}
	state.oneMoreActor = nil
	state.phase = "choosing"
end

-- Plays the round (or the rest of it, after a One More pick) until it ends, the battle ends,
-- or a party member earns One More. Call it when ready() is true or the timer runs out.
function BattleResolver.resolve(state: State, rng: Rng): { Event }
	local events: { Event } = {}
	if state.phase == "won" or state.phase == "lost" then
		return events
	end
	state.swapped = {} -- every pick window after this one gets a fresh Swap

	if state.phase == "oneMore" then
		local id = state.oneMoreActor :: string
		local action = state.actions[id] or { kind = "guard" } -- timed out: the bonus is lost
		state.actions[id] = nil
		state.oneMoreActor = nil
		state.phase = "choosing"
		local actor = state.fighters[id]
		if alive(actor) and action.kind ~= "guard" then
			actor.joinedIn = true
			stepIntoLight(state, actor, events)
			local again = perform(state, actor, action, events)
			leaveLight(state, actor)
			if endCheck(state, events) then
				return events
			end
			again = giveTen(state, actor, events) or again
			if actor.rule == "passTheBaton" and alive(actor) then
				passBaton(state, actor, events)
			end
			if actor.rule == "fadeOut" and alive(actor) then
				fadeOut(actor, events)
			end
			if again then
				state.phase = "oneMore"
				state.oneMoreActor = id
				table.insert(events, { kind = "oneMore", actor = id })
				return events
			end
		end
	else
		startRound(state, events)
	end

	while #state.queue > 0 do
		local id = table.remove(state.queue, 1) :: string
		local actor = state.fighters[id]
		if alive(actor) then
			if actor.down then
				actor.down = false
				table.insert(events, { kind = "getUp", actor = id })
			end
			if actor.side == "party" then
				actor.faded = nil -- Wisp: its next turn is here, so it's back in sight
				local action = state.actions[id] or { kind = "guard" }
				state.actions[id] = nil
				local first = noEnemyActed(state)
				local early = first or (actor.styleEasy == true and someEnemyStillToAct(state))
				if action.kind ~= "guard" then
					actor.joinedIn = true
					if not state.moved and actor.rule == "partyHype" then
						hypeParty(state, actor, events)
					end
					state.moved = true
					stepIntoLight(state, actor, events)
				end
				local oneMore = perform(state, actor, action, events)
				if action.kind ~= "guard" then
					leaveLight(state, actor)
				end
				-- Summit: a guard makes the next real turn's skills free; taking that turn uses it up.
				actor.summitFree = (actor.rule == "summit" and action.kind == "guard") or nil
				if actor.rule == "styleStacks" and early and action.kind ~= "guard" and alive(actor) then
					gainStyle(actor, events)
				end
				-- Dex's Robot Buddy: a small extra hit after each real turn (flat damage, no affinities).
				if actor.robotBuddy and action.kind ~= "guard" and alive(actor) then
					local living = livingIds(state, state.enemyIds)
					local foe = if #living > 0 then state.fighters[living[1]] else nil
					if foe then
						local amount = math.min(foe.hp, actor.robotBuddy)
						foe.hp -= amount
						addPoint(state)
						table.insert(events, {
							kind = "hit",
							actor = actor.id,
							target = foe.id,
							skill = "robot",
							skillName = "Robot Buddy",
							amount = amount,
							affinity = "normal",
							knockdown = false,
						})
						if foe.hp == 0 then
							foe.down = false
							table.insert(events, { kind = "defeated", target = foe.id })
						end
					end
				end
				if endCheck(state, events) then
					return events
				end
				if action.kind ~= "guard" then
					oneMore = giveTen(state, actor, events) or oneMore
				end
				if actor.rule == "passTheBaton" and action.kind ~= "guard" and alive(actor) then
					passBaton(state, actor, events)
				end
				if actor.rule == "fadeOut" and action.kind ~= "guard" and alive(actor) then
					fadeOut(actor, events)
				end
				if oneMore then
					state.phase = "oneMore"
					state.oneMoreActor = id
					table.insert(events, { kind = "oneMore", actor = id })
					return events
				end
			else
				state.moved = true
				local again = true
				local guard = 0
				while again and alive(actor) do
					guard += 1
					again = perform(state, actor, enemyAction(state, actor, rng), events)
					if endCheck(state, events) then
						return events
					end
					if again then
						table.insert(events, { kind = "oneMore", actor = id })
					end
					if guard >= 5 then
						break
					end
				end
			end
		end
	end

	rewindBookmarks(state, events)
	chorus(state, events)
	endRound(state)
	return events
end

-- Who got the jump, before round 1. "party": you hit first, so the enemies sit out round 1.
-- "enemy": they caught you from behind and each gets one free move right now (no chaining One Mores).
-- Returns the events to show before the first pick.
function BattleResolver.ambush(state: State, side: "party" | "enemy", rng: Rng): { Event }
	assert(state.round == 1 and state.phase == "choosing", "Ambush only before the first round")
	local events: { Event } = { { kind = "ambush", effect = side } }
	if side == "party" then
		state.enemiesSkipRound = 1
		return events
	end
	for _, id in state.partyIds do
		state.fighters[id].spokeUp = true -- Soundcheck is caught off guard too. Round 1 resets this.
	end
	local living = {}
	for _, id in BattleResolver.livingEnemies(state) do
		table.insert(living, state.fighters[id])
	end
	for _, id in CombatMath.turnOrder(living :: any) do
		local enemy = state.fighters[id]
		if alive(enemy) then
			perform(state, enemy, enemyAction(state, enemy, rng), events)
			if endCheck(state, events) then
				return events
			end
		end
	end
	for _, f in state.fighters do
		f.acted = false
		f.down = false -- knockdowns from the ambush don't carry into round 1
	end
	return events
end

-- Rush (all-out attack) is ready when every enemy left is down. The Rush item will use this.
function BattleResolver.canRush(state: State): boolean
	local enemies = {}
	for _, id in state.enemyIds do
		table.insert(enemies, state.fighters[id])
	end
	return CombatMath.canRush(enemies :: any)
end

return BattleResolver
