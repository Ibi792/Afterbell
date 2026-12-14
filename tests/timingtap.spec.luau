local TimingTap = require("../src/shared/Logic/TimingTap")
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")

local function lowRng(min, _max)
	return min
end

-- p1 is fast so it hits before the enemy does anything. Zap has the timing ring, Wave (all) too.
local function fighter(id, side, overrides)
	local f = {
		id = id,
		name = id,
		side = side,
		hp = 200,
		maxHp = 200,
		sp = 40,
		maxSp = 40,
		attack = 50,
		defense = 50,
		speed = if side == "party" then 30 else 5,
		skills = {
			{
				id = "zap",
				name = "Zap",
				element = "Volt",
				power = 40,
				spCost = 4,
				target = "one",
				timing = true,
			},
			{
				id = "wave",
				name = "Wave",
				element = "Volt",
				power = 20,
				spCost = 8,
				target = "all",
				timing = true,
			},
			{ id = "plain", name = "Plain", element = "Volt", power = 40, spCost = 4, target = "one" },
			{ id = "mend", name = "Mend", element = "Radiant", power = 30, spCost = 5, target = "ally" },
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

local function battle(enemyCount)
	local enemies = {}
	for i = 1, enemyCount or 1 do
		table.insert(enemies, fighter("e" .. i, "enemy"))
	end
	return BattleResolver.new({ fighter("p1", "party") }, enemies)
end

local function firstHit(events, actor)
	for _, e in events do
		if e.kind == "hit" and e.actor == actor then
			return e
		end
	end
	return nil
end

return function(t)
	t.test("judge: too early, on time (with lag room), too late", function()
		local ring = TimingTap.RING_SECONDS
		t.eq(TimingTap.judge(0), "early")
		t.eq(TimingTap.judge(ring - TimingTap.EARLY - 0.01), "early")
		t.eq(TimingTap.judge(ring - TimingTap.EARLY), "hit")
		t.eq(TimingTap.judge(ring), "hit")
		t.eq(TimingTap.judge(ring + TimingTap.LATE + TimingTap.LAG), "hit", "laggy phones still count")
		t.eq(TimingTap.judge(TimingTap.WINDOW_END + 0.01), "late")
		t.eq(TimingTap.judge(5), "late")
	end)

	t.test("the bonus is 20% and a miss is never worse than not trying", function()
		t.eq(TimingTap.multiplier(true), 1.2)
		t.eq(TimingTap.multiplier(false), 1)
		t.eq(TimingTap.multiplier(nil), 1)
	end)

	t.test("one ring per fighter per pick window, and only the first tap counts", function()
		local rings = TimingTap.new()
		t.ok(TimingTap.open(rings, "p1", 10))
		t.ok(not TimingTap.open(rings, "p1", 10.5), "re-picking doesn't give another ring")
		t.eq(TimingTap.tap(rings, "p1", 10.1), false, "too early is a miss")
		t.eq(TimingTap.tap(rings, "p1", 10 + TimingTap.RING_SECONDS), nil, "ring already closed")
		t.eq(TimingTap.tap(rings, "p2", 11), nil, "no ring for p2")
	end)

	t.test("a tap on time is a hit", function()
		local rings = TimingTap.new()
		TimingTap.open(rings, "p1", 3)
		t.eq(TimingTap.tap(rings, "p1", 3 + TimingTap.RING_SECONDS + 0.1), true)
	end)

	t.test("the round waits on an open ring until it's tapped or runs out", function()
		local rings = TimingTap.new()
		t.ok(not TimingTap.waiting(rings, 0), "no rings, nothing to wait for")
		TimingTap.open(rings, "p1", 0)
		TimingTap.open(rings, "p2", 0)
		t.ok(TimingTap.waiting(rings, 0.5))
		TimingTap.tap(rings, "p1", TimingTap.RING_SECONDS)
		t.ok(TimingTap.waiting(rings, 0.5), "p2 still has a ring up")
		TimingTap.tap(rings, "p2", TimingTap.RING_SECONDS)
		t.ok(not TimingTap.waiting(rings, 0.5), "both tapped")

		local idle = TimingTap.new()
		TimingTap.open(idle, "p1", 0)
		t.ok(TimingTap.waiting(idle, TimingTap.WINDOW_END - 0.01))
		t.ok(not TimingTap.waiting(idle, TimingTap.WINDOW_END + 0.01), "no tap: ring runs out")
	end)

	t.test("a timing hit does 1.2x damage; no tap does normal damage", function()
		local plain = battle()
		BattleResolver.submit(plain, "p1", { kind = "skill", skill = "zap", target = "e1" })
		local normal = firstHit(BattleResolver.resolve(plain, lowRng), "p1")
		t.eq(normal.amount, 40)
		t.eq(normal.timing, nil)

		local tapped = battle()
		BattleResolver.submit(tapped, "p1", { kind = "skill", skill = "zap", target = "e1" })
		t.ok(BattleResolver.markTiming(tapped, "p1"))
		local bonus = firstHit(BattleResolver.resolve(tapped, lowRng), "p1")
		t.eq(bonus.amount, 48)
		t.eq(bonus.timing, true, "the hit event says so, for the NICE popup")
	end)

	t.test("the bonus lands on every target of an all-enemies skill", function()
		local s = battle(2)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "wave" })
		BattleResolver.markTiming(s, "p1")
		BattleResolver.resolve(s, lowRng)
		t.eq(s.fighters.e1.hp, 200 - 24)
		t.eq(s.fighters.e2.hp, 200 - 24)
	end)

	t.test("markTiming only works on a picked timing skill", function()
		local s = battle()
		t.ok(not BattleResolver.markTiming(s, "p1"), "nothing picked yet")
		BattleResolver.submit(s, "p1", { kind = "attack", target = "e1" })
		t.ok(not BattleResolver.markTiming(s, "p1"), "plain Attack has no ring")
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "plain", target = "e1" })
		t.ok(not BattleResolver.markTiming(s, "p1"), "skill without a ring")
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "mend", target = "p1" })
		t.ok(not BattleResolver.markTiming(s, "p1"), "healing has no ring")
		t.ok(not BattleResolver.markTiming(s, "e1"), "enemies don't tap")
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		t.ok(BattleResolver.timingSkill(s, "p1") ~= nil)
		t.ok(BattleResolver.markTiming(s, "p1"))
	end)

	t.test("the client can't send its own timing bonus", function()
		local s = battle()
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1", timingHit = true })
		t.eq(s.actions.p1.timingHit, nil)
		t.eq(firstHit(BattleResolver.resolve(s, lowRng), "p1").amount, 40)
	end)

	t.test("re-picking clears an earlier timing hit", function()
		local s = battle()
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.markTiming(s, "p1")
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		t.eq(firstHit(BattleResolver.resolve(s, lowRng), "p1").amount, 40)
	end)

	t.test("the bonus only lasts for that pick, not the next round", function()
		local s = battle()
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.markTiming(s, "p1")
		BattleResolver.resolve(s, lowRng)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		t.eq(firstHit(BattleResolver.resolve(s, lowRng), "p1").amount, 40)
	end)

	t.test("every Echo has a timing skill from level 1, and real party members keep the flag", function()
		for id, echo in Echoes do
			local found = false
			for _, skill in echo.skills do
				if skill.timing then
					t.ok(
						skill.power > 0 and skill.effect == nil,
						id .. "." .. skill.id .. " timing skills do damage"
					)
					if skill.unlockLevel == 1 then
						found = true
					end
				end
			end
			t.ok(found, id .. " has a level 1 timing skill")
			local member = BattleResolver.partyMember("p1", "P", echo, 1)
			local carried = false
			for _, skill in member.skills do
				carried = carried or skill.timing == true
			end
			t.ok(carried, id .. " brings its timing skill into battle")
		end
	end)
end
