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
		sp = 10,
		maxSp = 50,
		attack = 50,
		defense = 50,
		speed = 10,
		affinities = nil,
		skills = {
			{ id = "zap", name = "Zap", element = "Volt", power = 1, spCost = 4, target = "one" },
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

local function all(events, kind)
	local out = {}
	for _, e in events do
		if e.kind == kind then
			table.insert(out, e)
		end
	end
	return out
end

-- Singalong's user "sing" and teammates "a" and "b" against a weak enemy that won't die.
local function setup(rule)
	local sing = dummy("sing", "party", { speed = 30, rule = rule or "chorus" })
	local a = dummy("a", "party", { speed = 20 })
	local b = dummy("b", "party", { speed = 15 })
	local foe = dummy("e1", "enemy", {
		hp = 9999,
		maxHp = 9999,
		speed = 1,
		attack = 1,
		skills = { { id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" } },
	})
	return BattleResolver.new({ sing, a, b }, { foe }, {}, {})
end

local function play(state, picks)
	for _, id in { "sing", "a", "b" } do
		BattleResolver.submit(state, id, picks[id] or { kind = "attack", target = "e1" })
	end
	return BattleResolver.resolve(state, lowRng)
end

return function(t)
	t.test("Singalong's data uses the chorus rule", function()
		t.eq(Echoes.Singalong.rule, "chorus")
	end)

	t.test("everyone who acted gets SP back at round end", function()
		local state = setup()
		local events = play(state, { b = { kind = "guard" } })
		local chorus = all(events, "chorus")
		t.eq(#chorus, 2, "sing and a, not b")
		t.eq(chorus[1].actor, "sing")
		t.eq(state.fighters.sing.sp, 10 + BattleResolver.CHORUS_SP)
		t.eq(state.fighters.a.sp, 10 + BattleResolver.CHORUS_SP)
		t.eq(state.fighters.b.sp, 10 + BattleResolver.GUARD_SP, "guard SP only, no chorus")
		-- It comes after everything else in the round.
		t.eq(events[#events].kind, "chorus")
	end)

	t.test("skills cost first, then the chorus gives back", function()
		local state = setup()
		play(state, { a = { kind = "skill", skill = "zap", target = "e1" }, b = { kind = "guard" } })
		t.eq(state.fighters.a.sp, 10 - 4 + BattleResolver.CHORUS_SP)
	end)

	t.test("Singalong guarding still leads the chorus", function()
		local state = setup()
		local events = play(state, { sing = { kind = "guard" } })
		t.eq(#all(events, "chorus"), 2, "a and b")
		t.eq(state.fighters.sing.sp, 10 + BattleResolver.GUARD_SP, "guard SP only")
	end)

	t.test("no Singalong standing, no chorus", function()
		t.eq(#all(play(setup("none"), {}), "chorus"), 0)
		local state = setup()
		state.fighters.sing.hp = 0
		t.eq(#all(play(state, {}), "chorus"), 0)
	end)

	t.test("full SP gets nothing, and it never overfills", function()
		local state = setup()
		state.fighters.a.sp = 50
		state.fighters.b.sp = 49
		local events = play(state, {})
		t.eq(#all(events, "chorus"), 2, "sing and b")
		t.eq(state.fighters.b.sp, 50)
	end)

	t.test("resets each round", function()
		local state = setup()
		play(state, {})
		local events =
			play(state, { sing = { kind = "guard" }, a = { kind = "guard" }, b = { kind = "guard" } })
		t.eq(#all(events, "chorus"), 0)
	end)
end
