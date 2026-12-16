local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local CombatMath = require("../src/shared/Logic/CombatMath")

local function lowRng(min, _max)
	return min
end

local function dummy(id, side, overrides)
	local f = {
		id = id,
		name = id,
		side = side,
		hp = 500,
		maxHp = 500,
		sp = 50,
		maxSp = 50,
		attack = 50,
		defense = 50,
		speed = 10,
		affinities = nil,
		skills = {
			{ id = "zap", name = "Zap", element = "Volt", power = 40, spCost = 4, target = "one" },
		},
		down = false,
		guarding = false,
		acted = false,
	}
	for k, v in overrides or {} do
		f[k] = v
	end
	return f
end

local function hitBy(events, actor)
	for _, e in events do
		if e.kind == "hit" and e.actor == actor then
			return e
		end
	end
	return nil
end

local function has(events, kind)
	for _, e in events do
		if e.kind == kind then
			return e
		end
	end
	return nil
end

-- Fanfare user "fan" and a teammate "pal" against one enemy. Speeds decide who goes first.
local function setup(fanSpeed, palSpeed, enemySpeed, fanRule)
	local fan = dummy("fan", "party", { speed = fanSpeed, rule = fanRule or "partyHype" })
	local pal = dummy("pal", "party", { speed = palSpeed })
	local foe = dummy("e1", "enemy", {
		speed = enemySpeed,
		skills = {
			{ id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" },
		},
	})
	return BattleResolver.new({ fan, pal }, { foe }, {}, {})
end

local function play(state, fanAction)
	BattleResolver.submit(state, "fan", fanAction or { kind = "attack", target = "e1" })
	BattleResolver.submit(state, "pal", { kind = "attack", target = "e1" })
	return BattleResolver.resolve(state, lowRng)
end

return function(t)
	t.test("Fanfare's data uses the partyHype rule", function()
		t.eq(Echoes.Fanfare.rule, "partyHype")
	end)

	t.test("moving first hypes the whole party: 10% more damage", function()
		local plain = play(setup(30, 20, 5, "none"))
		local hyped = play(setup(30, 20, 5))
		t.ok(has(hyped, "hype") ~= nil, "hype event")
		t.eq(has(hyped, "hype").actor, "fan")
		t.eq(has(plain, "hype"), nil)
		local pal = dummy("pal", "party")
		local foe = dummy("e1", "enemy")
		local attack = { power = BattleResolver.ATTACK_POWER, element = "Physical" }
		local expectPlain = CombatMath.computeHit(pal, foe, attack).damage
		local expectHyped = CombatMath.computeHit(pal, foe, attack, { multiplier = 1.1 }).damage
		t.eq(hitBy(plain, "pal").amount, expectPlain)
		t.eq(hitBy(hyped, "pal").amount, expectHyped)
		t.ok(expectHyped > expectPlain, "it's a real bump")
		t.ok(hitBy(hyped, "fan").amount > hitBy(plain, "fan").amount, "Fanfare's own hit too")
	end)

	t.test("not first, no hype", function()
		local events = play(setup(20, 30, 5)) -- the teammate is faster
		t.eq(has(events, "hype"), nil)
		events = play(setup(20, 5, 30)) -- the enemy is faster
		t.eq(has(events, "hype"), nil)
	end)

	t.test("guarding doesn't count as moving", function()
		local events = play(setup(30, 20, 5), { kind = "guard" })
		t.eq(has(events, "hype"), nil, "Fanfare guarding gets no hype")
		-- A faster teammate guarding doesn't steal first move.
		local state = setup(20, 30, 5)
		BattleResolver.submit(state, "fan", { kind = "attack", target = "e1" })
		BattleResolver.submit(state, "pal", { kind = "guard" })
		events = BattleResolver.resolve(state, lowRng)
		t.ok(has(events, "hype") ~= nil, "pal guarded, so Fanfare moved first")
	end)

	t.test("hype wears off next round", function()
		local state = setup(30, 20, 5)
		play(state)
		t.ok(state.fighters.pal.hyped, "on this round")
		BattleResolver.submit(state, "fan", { kind = "guard" })
		BattleResolver.submit(state, "pal", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(has(events, "hype"), nil)
		t.ok(not state.fighters.pal.hyped, "off next round")
	end)

	t.test("enemies never get hyped", function()
		local state = setup(30, 20, 5)
		play(state)
		t.ok(not state.fighters.e1.hyped)
	end)
end
