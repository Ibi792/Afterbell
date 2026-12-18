--!strict
-- Damage, turn order, knockdowns, One More and Rush rules.
-- Pure logic: randomness is passed in so tests stay deterministic.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local Elements = if script then require(script.Parent.Elements) else require("./Elements")

local CombatMath = {}

export type Fighter = {
	id: string,
	attack: number,
	defense: number,
	speed: number,
	hp: number,
	maxHp: number,
	guarding: boolean?,
	down: boolean?,
	affinities: { [string]: Elements.Affinity }?,
}

export type Skill = {
	power: number,
	element: Elements.Element,
}

export type HitResult = {
	damage: number,
	affinity: Elements.Affinity,
	knockdown: boolean,
	oneMore: boolean,
}

CombatMath.GUARD_MULTIPLIER = 0.5
CombatMath.CRIT_MULTIPLIER = 1.5
CombatMath.TIMING_BONUS = 1.2 -- Kingdom Hearts style tap prompt, never required
CombatMath.TURN_TIMER_SECONDS = 30 -- co-op action pick timer

-- variance: 0.95 to 1.05 from the caller's RNG. Defaults to 1.
function CombatMath.computeHit(
	attacker: Fighter,
	defender: Fighter,
	skill: Skill,
	options: {
		variance: number?,
		crit: boolean?,
		timingHit: boolean?,
		multiplier: number?,
		ignoreResist: boolean?, -- Bravo: resisted hits land as normal ones (null still blocks)
	}?
): HitResult
	local opts = options or {}
	local affinity = Elements.affinityOf(defender.affinities, skill.element)
	if opts.ignoreResist and affinity == "resist" then
		affinity = "normal"
	end

	local ratio = attacker.attack / math.max(1, attacker.attack + defender.defense)
	local raw = skill.power * ratio * 2
	raw *= Elements.Multiplier[affinity]
	raw *= opts.variance or 1
	raw *= opts.multiplier or 1 -- Echo rule bonuses, like Vandal's double damage
	if opts.crit then
		raw *= CombatMath.CRIT_MULTIPLIER
	end
	if opts.timingHit then
		raw *= CombatMath.TIMING_BONUS
	end
	if defender.guarding then
		raw *= CombatMath.GUARD_MULTIPLIER
	end

	local damage = if affinity == "null" then 0 else math.max(1, math.floor(raw + 0.5))

	-- Weakness or a crit knocks the target down. Guarding blocks knockdown.
	local knockdown = (affinity == "weak" or opts.crit == true) and not defender.guarding
	-- One More only triggers on a fresh knockdown, so you can't chain on a downed foe.
	local oneMore = knockdown and not defender.down

	return {
		damage = damage,
		affinity = affinity,
		knockdown = knockdown,
		oneMore = oneMore,
	}
end

-- Fastest first. Ties break by id so every client sees the same order.
function CombatMath.turnOrder(fighters: { Fighter }): { string }
	local sorted = table.clone(fighters)
	table.sort(sorted, function(a, b)
		if a.speed == b.speed then
			return a.id < b.id
		end
		return a.speed > b.speed
	end)
	local order = {}
	for _, f in sorted do
		table.insert(order, f.id)
	end
	return order
end

-- Tardy's rule: push a fighter to the end of the remaining order.
function CombatMath.pushToEnd(order: { string }, id: string): { string }
	local result = {}
	local found = false
	for _, other in order do
		if other == id then
			found = true
		else
			table.insert(result, other)
		end
	end
	if found then
		table.insert(result, id)
	end
	return result
end

-- Rush (all-out attack) is ready when every living enemy is down.
function CombatMath.canRush(enemies: { Fighter }): boolean
	local anyAlive = false
	for _, e in enemies do
		if e.hp > 0 then
			anyAlive = true
			if not e.down then
				return false
			end
		end
	end
	return anyAlive
end

return CombatMath
