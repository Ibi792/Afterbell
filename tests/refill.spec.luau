local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")

local function lowRng(min, _max)
	return min
end

local function all(events, kind)
	local out = {}
	for _, e in events do
		if e.kind == kind then
			table.insert(out, e)
		end
	end
	return out
end

local function enemy()
	return {
		id = "e1",
		name = "e1",
		side = "enemy",
		hp = 500,
		maxHp = 500,
		sp = 0,
		maxSp = 0,
		attack = 1,
		defense = 50,
		speed = 1,
		skills = { { id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" } },
		down = false,
		guarding = false,
		acted = false,
	}
end

-- Refill's user "me" at level 2 (Sip unlocked) and a friend "pal" who's low on SP.
local function setup(echo)
	local me = BattleResolver.partyMember("me", "Me", echo or Echoes.Refill, 2)
	local pal = BattleResolver.partyMember("pal", "Pal", Echoes.Reverb, 2)
	pal.sp = 5
	return BattleResolver.new({ me, pal }, { enemy() }, {}, {})
end

return function(t)
	t.test("Refill's data uses the spRefill rule", function()
		t.eq(Echoes.Refill.rule, "spRefill")
	end)

	t.test("Sip gives a friend SP instead of HP", function()
		local state = setup()
		state.fighters.pal.hp -= 30
		local hpBefore = state.fighters.pal.hp
		local mySp = state.fighters.me.sp
		t.ok(BattleResolver.submit(state, "me", { kind = "skill", skill = "sip", target = "pal" }))
		BattleResolver.submit(state, "pal", { kind = "guard" })
		local events = BattleResolver.resolve(state, lowRng)
		local refill = all(events, "refill")
		t.eq(#refill, 1)
		t.eq(refill[1].target, "pal")
		local expected = math.floor(45 * BattleResolver.SP_REFILL_SHARE)
		t.eq(refill[1].amount, expected)
		t.eq(state.fighters.pal.sp, 5 + expected)
		t.eq(state.fighters.pal.hp, hpBefore - 0, "no HP healing")
		t.eq(#all(events, "heal"), 0)
		t.eq(state.fighters.me.sp, mySp - 6, "Sip still costs SP")
	end)

	t.test("can't Sip yourself", function()
		local state = setup()
		local ok, why = BattleResolver.submit(state, "me", { kind = "skill", skill = "sip", target = "me" })
		t.eq(ok, false)
		t.eq(why, "pick a friend")
	end)

	t.test("doesn't overfill SP", function()
		local state = setup()
		state.fighters.pal.sp = state.fighters.pal.maxSp - 2
		BattleResolver.submit(state, "me", { kind = "skill", skill = "sip", target = "pal" })
		BattleResolver.submit(state, "pal", { kind = "guard" })
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(all(events, "refill")[1].amount, 2)
		t.eq(state.fighters.pal.sp, state.fighters.pal.maxSp)
	end)

	t.test("friend knocked out before it lands: SP comes back", function()
		local state = setup()
		BattleResolver.submit(state, "me", { kind = "skill", skill = "sip", target = "pal" })
		BattleResolver.submit(state, "pal", { kind = "guard" })
		state.fighters.pal.hp = 0
		local mySp = state.fighters.me.sp
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(#all(events, "refill"), 0)
		t.eq(state.fighters.me.sp, mySp, "refunded")
	end)

	t.test("other Echoes' ally skills still heal HP", function()
		local laurel = BattleResolver.partyMember("me", "Me", Echoes.Laurel, 2)
		t.eq(laurel.skills[2].id, "shade")
		t.eq(laurel.skills[2].refill, nil)
		local refill = BattleResolver.partyMember("me", "Me", Echoes.Refill, 2)
		t.eq(refill.skills[2].refill, true)
	end)
end
