-- World 3 winnable Echoes: Footlight, Hooray, Bravo, Soundcheck, Curtain Up, Perfect Ten.
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")
local OwnedEchoes = require("../src/shared/Logic/OwnedEchoes")
local EchoJoin = require("../src/shared/Logic/EchoJoin")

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

local function foe(id, speed, skills)
	return dummy(id, "enemy", {
		speed = speed,
		hp = 99999,
		maxHp = 99999,
		skills = skills
			or { { id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" } },
	})
end

local function hits(events, actor)
	local out = {}
	for _, e in events do
		if e.kind == "hit" and e.actor == actor then
			table.insert(out, e)
		end
	end
	return out
end

local function find(events, kind)
	for _, e in events do
		if e.kind == kind then
			return e
		end
	end
	return nil
end

-- One round: everyone in `actions` picks, then resolve.
local function round(s, actions)
	for id, action in actions do
		assert(BattleResolver.submit(s, id, action), "submit " .. id)
	end
	return BattleResolver.resolve(s, lowRng)
end

local ZAP = { kind = "skill", skill = "zap", target = "e1" }

local GUARD = { kind = "guard" }

local function new(party, enemies)
	return BattleResolver.new(party, enemies, {}, {})
end

return function(t)
	t.test("world 3 Echoes: one per enemy, one per element", function()
		local elements = {}
		for _, id in { "Footlight", "Hooray", "Bravo", "Soundcheck", "CurtainUp", "PerfectTen" } do
			local echo = Echoes[id]
			t.eq(Enemies[echo.joinsFrom].world, 3, id)
			t.eq(#echo.skills, 4, id .. " skills")
			t.ok(not elements[echo.element], "element used once: " .. echo.element)
			elements[echo.element] = true
			local level = Enemies[echo.joinsFrom].level
			t.ok(
				#BattleResolver.partyMember("p", "p", echo, level).skills >= 3,
				id .. " joins ready to fight"
			)
		end
		for id, enemy in Enemies do
			if enemy.world == 3 and not enemy.rare then
				t.ok(EchoJoin.echoFor(id, Echoes) ~= nil, id .. " has an Echo")
			end
		end
	end)

	t.test("Footlight: the next ally's turn hits 20% harder, once", function()
		local s = new({
			dummy("u", "party", { rule = "shareLight", speed = 30 }),
			dummy("a", "party", { speed = 20 }),
			dummy("b", "party", { speed = 10 }),
		}, { foe("e1", 1) })
		local events = round(s, { u = ZAP, a = ZAP, b = ZAP })
		local plain = hits(events, "b")[1].amount
		t.eq(hits(events, "u")[1].amount, plain, "not its own user")
		t.ok(math.abs(hits(events, "a")[1].amount - plain * 1.2) <= 1, "next ally is lit")
		t.eq(find(events, "light").target, "a")
	end)

	t.test("Footlight: waits past guards and into the next round, and guarding doesn't light it", function()
		local s = new({
			dummy("u", "party", { rule = "shareLight", speed = 5 }),
			dummy("a", "party", { speed = 20 }),
		}, { foe("e1", 1) })
		round(s, { u = ZAP, a = GUARD })
		t.eq(s.lightFrom, "u")
		round(s, { u = GUARD, a = GUARD })
		t.eq(s.lightFrom, "u", "still waiting")
		t.ok(find(round(s, { u = GUARD, a = ZAP }), "light") ~= nil)
		t.eq(s.lightFrom, nil, "used, and a guard didn't relight it")
		t.eq(s.fighters.a.lit, nil)
	end)

	t.test("Hooray: the first ally knocked out pops back up, once per fight", function()
		local smash = { { id = "smash", name = "Smash", element = "Physical", power = 60, target = "all" } }
		local s = new({
			dummy("u", "party", { rule = "cheerUp", speed = 30 }),
			dummy("pal", "party", { hp = 1, speed = 30 }),
		}, { foe("e1", 1, smash) })
		local events = round(s, { u = GUARD, pal = GUARD })
		t.eq(find(events, "cheer").target, "pal")
		t.eq(s.fighters.pal.hp, 125, "a quarter of 500")
		t.eq(s.phase, "choosing")
		s.fighters.pal.hp = 1
		t.eq(find(round(s, { u = GUARD, pal = GUARD }), "cheer"), nil, "only once")
		t.eq(s.fighters.pal.hp, 0)
	end)

	t.test("Hooray: can't cheer for itself", function()
		local s = new({ dummy("u", "party", { rule = "cheerUp", hp = 1 }) }, { foe("e1", 50) })
		t.eq(find(round(s, { u = GUARD }), "cheer"), nil)
		t.eq(s.phase, "lost")
	end)

	t.test("Bravo: resists don't count, full blocks still do", function()
		local function damage(rule, affinity)
			local e = foe("e1", 1)
			e.affinities = { Volt = affinity }
			local s = new({ dummy("u", "party", { rule = rule, speed = 30 }) }, { e })
			return hits(round(s, { u = ZAP }), "u")[1].amount
		end
		t.eq(damage("noResist", "resist"), damage(nil, nil), "same as a normal hit")
		t.ok(damage(nil, "resist") < damage("noResist", "resist"))
		t.eq(damage("noResist", "null"), 0)
		t.eq(damage("noResist", "weak"), damage(nil, "weak"), "weakness still works")
	end)

	t.test("Soundcheck: hits back once a round, never knocks down", function()
		local e1, e2 = foe("e1", 50), foe("e2", 40)
		e1.affinities = { Gale = "weak" }
		local s = new({ dummy("u", "party", { rule = "speakUp", speed = 1 }) }, { e1, e2 })
		for _ = 1, 2 do
			local back = hits(round(s, { u = GUARD }), "u")
			t.eq(#back, 1, "one hit back each round")
			t.eq(back[1].target, "e1", "at whoever hit first")
			t.ok(not back[1].knockdown)
			t.eq(s.phase, "choosing")
		end
	end)

	t.test("Soundcheck: can win the fight, but not during an ambush", function()
		local e = foe("e1", 50)
		e.hp = 1
		local s = new({ dummy("u", "party", { rule = "speakUp", speed = 1 }) }, { e })
		t.eq(#hits(BattleResolver.ambush(s, "enemy", lowRng), "u"), 0, "caught off guard")
		t.eq(s.phase, "choosing")
		round(s, { u = GUARD })
		t.eq(s.phase, "won")
	end)

	t.test("Curtain Up: 10% harder each round, up to 50%", function()
		local s = new(
			{ dummy("u", "party", { rule = "braver", speed = 30, sp = 999, maxSp = 999 }) },
			{ foe("e1", 1) }
		)
		local first = 0
		for r = 1, 8 do
			local amount = hits(round(s, { u = ZAP }), "u")[1].amount
			if r == 1 then
				first = amount
			end
			local want = first * (1 + math.min(0.5, 0.1 * (r - 1)))
			t.ok(math.abs(amount - want) <= 1, string.format("round %d: %d vs %.1f", r, amount, want))
		end
	end)

	t.test("Perfect Ten: ten hits knock everyone down and open a Rush, once", function()
		local s = new({
			dummy("u", "party", { rule = "scorecard", speed = 30, sp = 999, maxSp = 999 }),
			dummy("a", "party", { speed = 20, sp = 999, maxSp = 999 }),
		}, { foe("e1", 1), foe("e2", 1) })
		t.eq(BattleResolver.scoreShown(s), 0)
		for _ = 1, 4 do
			round(s, { u = ZAP, a = ZAP })
		end
		t.eq(BattleResolver.scoreShown(s), 8)
		local events = round(s, { u = ZAP, a = ZAP })
		t.ok(find(events, "perfectTen") ~= nil)
		t.eq(s.phase, "oneMore")
		t.eq(s.oneMoreActor, "a", "whoever landed the tenth hit")
		t.ok(BattleResolver.canRush(s))
		t.eq(BattleResolver.scoreShown(s), nil)
		round(s, { a = { kind = "rush" } })
		for _ = 1, 8 do
			t.eq(find(round(s, { u = ZAP, a = ZAP }), "perfectTen"), nil, "once per fight")
		end
	end)

	t.test("Perfect Ten: a Rush scores one per enemy, and no user means no score", function()
		local s = new({ dummy("u", "party", { rule = "scorecard" }) }, { foe("e1", 1), foe("e2", 1) })
		s.fighters.e1.down, s.fighters.e2.down = true, true
		s.phase, s.oneMoreActor = "oneMore", "u"
		round(s, { u = { kind = "rush" } })
		t.eq(s.score, 2)
		local plain = new({ dummy("p", "party") }, { foe("e1", 1) })
		round(plain, { p = ZAP })
		t.eq(plain.score, nil)
		t.eq(BattleResolver.scoreShown(plain), nil)
	end)

	t.test("The Critic asks for sure, even if it was beaten before it had an Echo", function()
		local old = OwnedEchoes.fromSave(
			{ bossClears = { ["1"] = true, ["2"] = true, ["3"] = true } },
			Echoes,
			"Reverb",
			nil
		) :: any
		local after, first, ask = OwnedEchoes.recordWin(old, { "TheCritic" }, Enemies)
		t.eq(first, false, "not a first clear")
		t.eq(ask, true, "but it still owes an ask")
		local function none()
			return false
		end
		local function high(_min, max)
			return max
		end
		t.eq((EchoJoin.roll({ "TheCritic" }, none, ask, Echoes, Enemies, high) :: any).echo, "PerfectTen")
		local _, _, again = OwnedEchoes.recordWin(old, { "LonelyJukebox" }, Enemies)
		t.eq(again, false, "older bosses already asked")
		-- And it stays used after saving and loading.
		local loaded = OwnedEchoes.fromSave(OwnedEchoes.toSave(after), Echoes, "Reverb", nil) :: any
		local _, _, twice = OwnedEchoes.recordWin(loaded, { "TheCritic" }, Enemies)
		t.eq(twice, false, "only once")
	end)
end
