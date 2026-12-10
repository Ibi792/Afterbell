local CombatMath = require("../src/shared/Logic/CombatMath")

local function fighter(overrides)
	local f = { id = "a", attack = 50, defense = 50, speed = 10, hp = 100, maxHp = 100 }
	for k, v in overrides or {} do
		f[k] = v
	end
	return f
end

return function(t)
	t.test("even stats deal power-sized damage", function()
		local hit = CombatMath.computeHit(fighter(), fighter({ id = "b" }), { power = 40, element = "Blaze" })
		t.eq(hit.damage, 40)
		t.eq(hit.affinity, "normal")
		t.eq(hit.knockdown, false)
	end)

	t.test("weakness multiplies damage, knocks down, grants One More", function()
		local enemy = fighter({ id = "b", affinities = { Blaze = "weak" } })
		local hit = CombatMath.computeHit(fighter(), enemy, { power = 40, element = "Blaze" })
		t.eq(hit.damage, 60)
		t.ok(hit.knockdown)
		t.ok(hit.oneMore)
	end)

	t.test("no One More against an already downed enemy", function()
		local enemy = fighter({ id = "b", down = true, affinities = { Blaze = "weak" } })
		local hit = CombatMath.computeHit(fighter(), enemy, { power = 40, element = "Blaze" })
		t.ok(hit.knockdown)
		t.eq(hit.oneMore, false)
	end)

	t.test("resist halves, null blocks entirely", function()
		local enemy = fighter({ id = "b", affinities = { Frost = "resist", Void = "null" } })
		t.eq(CombatMath.computeHit(fighter(), enemy, { power = 40, element = "Frost" }).damage, 20)
		t.eq(CombatMath.computeHit(fighter(), enemy, { power = 40, element = "Void" }).damage, 0)
	end)

	t.test("guarding halves damage and prevents knockdown", function()
		local enemy = fighter({ id = "b", guarding = true, affinities = { Volt = "weak" } })
		local hit = CombatMath.computeHit(fighter(), enemy, { power = 40, element = "Volt" })
		t.eq(hit.damage, 30)
		t.eq(hit.knockdown, false)
	end)

	t.test("crit (Drip at 3 stacks) boosts damage and knocks down", function()
		local hit = CombatMath.computeHit(
			fighter(),
			fighter({ id = "b" }),
			{ power = 40, element = "Frost" },
			{ crit = true }
		)
		t.eq(hit.damage, 60)
		t.ok(hit.knockdown)
	end)

	t.test("minimum 1 damage when not nulled", function()
		local hit = CombatMath.computeHit(
			fighter({ attack = 1 }),
			fighter({ id = "b", defense = 999 }),
			{ power = 1, element = "Gale" }
		)
		t.eq(hit.damage, 1)
	end)

	t.test("turn order is fastest first with stable tie-break", function()
		local order = CombatMath.turnOrder({
			fighter({ id = "slow", speed = 5 }),
			fighter({ id = "fast", speed = 20 }),
			fighter({ id = "b-tie", speed = 10 }),
			fighter({ id = "a-tie", speed = 10 }),
		})
		t.eq(table.concat(order, ","), "fast,a-tie,b-tie,slow")
	end)

	t.test("Tardy pushes a fighter to the end", function()
		local order = CombatMath.pushToEnd({ "x", "y", "z" }, "x")
		t.eq(table.concat(order, ","), "y,z,x")
		t.eq(table.concat(CombatMath.pushToEnd({ "x", "y" }, "missing"), ","), "x,y")
	end)

	t.test("Rush only when every living enemy is down", function()
		local a = fighter({ id = "a", down = true })
		local b = fighter({ id = "b", down = false })
		local dead = fighter({ id = "c", hp = 0 })
		t.eq(CombatMath.canRush({ a, b }), false)
		b.down = true
		t.ok(CombatMath.canRush({ a, b, dead }))
		t.eq(CombatMath.canRush({ dead }), false, "no Rush with no living enemies")
	end)

	t.test("co-op turn timer is 30 seconds", function()
		t.eq(CombatMath.TURN_TIMER_SECONDS, 30)
	end)
end
