-- World 2 winnable Echoes: Eureka, Second Draft, Snooze, Shush, Upswing, Summit.
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")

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

return function(t)
	t.test("every world 2 Echo's rule does something in battle", function()
		local rules =
			{ eureka = true, secondDraft = true, snooze = true, hush = true, upswing = true, summit = true }
		for id, echo in Echoes do
			if echo.joinsFrom and rules[echo.rule] then
				rules[echo.rule] = nil
				t.ok(#echo.skills == 4, id .. " has 4 skills")
			end
		end
		t.eq(next(rules), nil, "all 6 rules have an Echo")
	end)

	t.test("Eureka: the first skill of the fight crits, only once", function()
		local s = BattleResolver.new(
			{ dummy("p", "party", { rule = "eureka", speed = 30 }) },
			{ foe("e1", 1) },
			{},
			{}
		)
		local first = hits(round(s, { p = ZAP }), "p")[1]
		t.ok(first.crit, "first skill crits")
		local second = hits(round(s, { p = ZAP }), "p")[1]
		t.ok(not second.crit, "only once")
		-- Plain Attack doesn't use it up.
		local s2 = BattleResolver.new(
			{ dummy("p", "party", { rule = "eureka", speed = 30 }) },
			{ foe("e1", 1) },
			{},
			{}
		)
		round(s2, { p = { kind = "attack", target = "e1" } })
		t.ok(hits(round(s2, { p = ZAP }), "p")[1].crit, "still saved after an Attack")
	end)

	t.test("Second Draft: the first knockout of the fight is saved at 1 HP, once", function()
		local big = { { id = "smash", name = "Smash", element = "Physical", power = 999, target = "one" } }
		local user = dummy("u", "party", { rule = "secondDraft", speed = 30 })
		local pal = dummy("pal", "party", { hp = 5, speed = 30 })
		local enemy = foe("e1", 1, big)
		local s = BattleResolver.new({ user, pal }, { enemy }, {}, {})
		-- Force the enemy to aim at pal.
		local events = {}
		for _ = 1, 20 do
			s.fighters.pal.hp = 5
			s.draftUsed = nil
			events = round(s, { u = { kind = "guard" }, pal = { kind = "guard" } })
			if find(events, "secondDraft") then
				break
			end
		end
		local saved = find(events, "secondDraft")
		t.ok(saved ~= nil, "someone got saved")
		t.eq(s.fighters[saved.target].hp, 1)
		t.ok(s.draftUsed, "spent")
		-- Without a living user, nobody is saved.
		local s2 = BattleResolver.new(
			{ dummy("pal", "party", { hp = 5, speed = 30 }) },
			{ foe("e1", 1, big) },
			{},
			{}
		)
		local e2 = round(s2, { pal = { kind = "guard" } })
		t.eq(find(e2, "secondDraft"), nil)
		t.eq(s2.fighters.pal.hp, 0)
	end)

	t.test("Snooze: always moves last and hits harder", function()
		local plain = BattleResolver.new({ dummy("p", "party", { speed = 99 }) }, { foe("e1", 1) }, {}, {})
		local normal = hits(round(plain, { p = ZAP }), "p")[1].amount
		local s = BattleResolver.new(
			{ dummy("p", "party", { rule = "snooze", speed = 99 }) },
			{ foe("e1", 1) },
			{},
			{}
		)
		local events = round(s, { p = ZAP })
		local order = {}
		for _, e in events do
			if e.kind == "hit" then
				table.insert(order, e.actor)
			end
		end
		t.eq(order[#order], "p", "fastest, but still last")
		t.ok(hits(events, "p")[1].amount > normal, "hits harder")
	end)

	t.test("Shush: enemy hit-everyone skills do less while its user is up", function()
		local wave = { { id = "wave", name = "Wave", element = "Volt", power = 30, target = "all" } }
		local function damageTaken(rule)
			local s = BattleResolver.new(
				{ dummy("u", "party", { rule = rule }), dummy("pal", "party") },
				{ foe("e1", 50, wave) },
				{},
				{}
			)
			local events =
				round(s, { u = { kind = "attack", target = "e1" }, pal = { kind = "attack", target = "e1" } })
			for _, e in events do
				if e.kind == "hit" and e.actor == "e1" and e.target == "pal" then
					return e.amount
				end
			end
			return 0
		end
		local loud, quiet = damageTaken(nil), damageTaken("hush")
		t.ok(quiet < loud, string.format("shushed %d vs %d", quiet, loud))
	end)

	t.test("Upswing: each landed hit lifts the party's damage, capped", function()
		local s = BattleResolver.new(
			{ dummy("u", "party", { rule = "upswing", speed = 30 }), dummy("pal", "party", { speed = 1 }) },
			{ foe("e1", 5) },
			{},
			{}
		)
		local before = BattleResolver.new({ dummy("pal", "party", { speed = 1 }) }, { foe("e1", 5) }, {}, {})
		local normal = hits(round(before, { pal = ZAP }), "pal")[1].amount
		local events = round(s, { u = ZAP, pal = ZAP })
		t.eq(s.upswing, 1)
		t.ok(hits(events, "pal")[1].amount > normal, "pal hits harder after one Upswing hit")
		for _ = 1, 10 do
			round(s, { u = ZAP, pal = { kind = "guard" } })
		end
		t.eq(s.upswing, BattleResolver.UPSWING_MAX, "capped")
	end)

	t.test("Summit: after a guard, the next real turn's skills are free", function()
		local s = BattleResolver.new(
			{ dummy("p", "party", { rule = "summit", speed = 30 }) },
			{ foe("e1", 1) },
			{},
			{}
		)
		local sp = s.fighters.p.sp
		round(s, { p = { kind = "guard" } })
		t.ok(s.fighters.p.summitFree, "ready after a guard")
		round(s, { p = ZAP })
		t.eq(s.fighters.p.sp, sp, "that skill was free")
		t.eq(s.fighters.p.summitFree, nil, "used up")
		round(s, { p = ZAP })
		t.eq(s.fighters.p.sp, sp - 4, "back to normal")
	end)

	t.test("Summit's free turn doesn't follow you into a Swap", function()
		local me = BattleResolver.partyMember("me", "Me", Echoes.Summit, 10)
		me.speed = 30
		me.canSwap = true
		local s = BattleResolver.new({ me }, { foe("e1", 1) }, {}, {})
		round(s, { me = { kind = "guard" } })
		t.ok(s.fighters.me.summitFree)
		t.ok(BattleResolver.swap(s, "me", Echoes.Fanfare, 10))
		t.eq(s.fighters.me.summitFree, nil, "cleared by the Swap")
		local skill = s.fighters.me.skills[1]
		t.ok(BattleResolver.skillCost(s.fighters.me, skill) > 0, "Fanfare pays SP again")
	end)

	t.test("Upswing also boosts Rush", function()
		local function rushTotal(steps)
			local s = BattleResolver.new({ dummy("p", "party", { speed = 30 }) }, { foe("e1", 1) }, {}, {})
			s.upswing = steps
			s.fighters.e1.down = true
			s.phase = "oneMore"
			s.oneMoreActor = "p"
			BattleResolver.submit(s, "p", { kind = "rush" })
			for _, e in BattleResolver.resolve(s, lowRng) do
				if e.kind == "hit" and e.skill == "rush" then
					return e.amount
				end
			end
			return 0
		end
		t.ok(rushTotal(5) > rushTotal(0), "stacks count in a Rush")
	end)

	t.test("Snooze hits harder in a Rush too", function()
		local function rushTotal(rule)
			local me = dummy("p", "party", { speed = 30, rule = rule })
			local s = BattleResolver.new({ me }, { foe("e1", 1) }, {}, {})
			s.fighters.e1.down = true
			s.phase = "oneMore"
			s.oneMoreActor = "p"
			BattleResolver.submit(s, "p", { kind = "rush" })
			for _, e in BattleResolver.resolve(s, lowRng) do
				if e.kind == "hit" and e.skill == "rush" then
					return e.amount
				end
			end
			return 0
		end
		local plain = rushTotal(nil)
		t.ok(math.abs(rushTotal("snooze") - plain * BattleResolver.SNOOZE_MULTIPLIER) <= 1)
	end)

	t.test("world 2 Echoes join from world 2 enemies", function()
		local Enemies = require("../src/shared/Data/Enemies")
		for _, id in { "Eureka", "SecondDraft", "Snooze", "Shush", "Upswing", "Summit" } do
			t.eq(Enemies[Echoes[id].joinsFrom].world, 2, id)
		end
	end)
end
