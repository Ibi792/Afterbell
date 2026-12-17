local BattleResolver = require("../src/shared/Logic/BattleResolver")
local SideBonds = require("../src/shared/Logic/SideBonds")
local Echoes = require("../src/shared/Data/Echoes")

local function lowRng(min, _max)
	return min
end

local function foe(id, hp)
	return {
		id = id,
		name = id,
		side = "enemy",
		hp = hp or 900,
		maxHp = hp or 900,
		sp = 0,
		maxSp = 0,
		attack = 1,
		defense = 20,
		speed = 1,
		affinities = { Physical = "weak" },
		skills = { { id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" } },
		down = false,
		guarding = false,
		acted = false,
	}
end

return function(t)
	t.test("Color Theory: skills cost 1 less SP, never below 1", function()
		local me = BattleResolver.partyMember("me", "Me", Echoes.Reverb, 5)
		local zap = me.skills[1]
		t.ok((zap.spCost or 0) > 1, "test needs a skill that costs more than 1")
		t.eq(BattleResolver.skillCost(me, zap), zap.spCost)
		me.spDiscount = SideBonds.COLOR_THEORY_DISCOUNT
		t.eq(BattleResolver.skillCost(me, zap), zap.spCost - 1)
		t.eq(
			BattleResolver.skillCost(
				me,
				{ id = "x", name = "x", element = "Volt", power = 1, spCost = 1, target = "one" }
			),
			1
		)
		t.eq(
			BattleResolver.skillCost(
				me,
				{ id = "x", name = "x", element = "Volt", power = 1, target = "one" }
			),
			0
		)
		local state = BattleResolver.new({ me }, { foe("e1") }, {}, {})
		local before = state.fighters.me.sp
		BattleResolver.submit(state, "me", { kind = "skill", skill = zap.id, target = "e1" })
		BattleResolver.resolve(state, lowRng)
		t.eq(state.fighters.me.sp, before - (zap.spCost - 1))
	end)

	t.test("Color Theory lets you cast with exactly the discounted SP", function()
		local me = BattleResolver.partyMember("me", "Me", Echoes.Reverb, 5)
		local zap = me.skills[1]
		me.sp = zap.spCost - 1
		local state = BattleResolver.new({ me }, { foe("e1") }, {}, {})
		t.eq(
			BattleResolver.check(state, "me", { kind = "skill", skill = zap.id, target = "e1" }),
			"not enough SP"
		)
		state.fighters.me.spDiscount = 1
		t.eq(BattleResolver.check(state, "me", { kind = "skill", skill = zap.id, target = "e1" }), nil)
	end)

	t.test("the discount stays through a Swap", function()
		local me = BattleResolver.partyMember("me", "Me", Echoes.Reverb, 5)
		me.canSwap = true
		me.spDiscount = 1
		local state = BattleResolver.new({ me }, { foe("e1") }, {}, {})
		t.ok(BattleResolver.swap(state, "me", Echoes.Fanfare, 5))
		t.eq(state.fighters.me.spDiscount, 1)
	end)

	t.test("Masterpiece: your share of Rush hits harder", function()
		local function rushTotal(boost)
			local me = BattleResolver.partyMember("me", "Me", Echoes.Reverb, 5)
			me.speed = 50
			me.rushBoost = boost
			local state = BattleResolver.new({ me }, { foe("e1") }, {}, {})
			BattleResolver.submit(state, "me", { kind = "attack", target = "e1" }) -- weak: knockdown, One More
			BattleResolver.resolve(state, lowRng)
			t.eq(state.phase, "oneMore")
			BattleResolver.submit(state, "me", { kind = "rush" })
			for _, e in BattleResolver.resolve(state, lowRng) do
				if e.kind == "hit" and e.skill == "rush" then
					return e.amount
				end
			end
			return 0
		end
		local plain = rushTotal(nil)
		local boosted = rushTotal(SideBonds.MASTERPIECE_RUSH)
		t.ok(plain > 0)
		t.ok(boosted > plain, string.format("boosted %d vs plain %d", boosted, plain))
	end)
end
