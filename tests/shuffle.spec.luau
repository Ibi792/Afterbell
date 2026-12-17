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
			{ id = "bonk", name = "Bonk", element = "Physical", power = 1, target = "one" },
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

-- Who took a turn, in order (hits only, so guards don't show).
local function order(events)
	local out = {}
	for _, e in events do
		if e.kind == "hit" then
			table.insert(out, e.actor)
		end
	end
	return table.concat(out, ",")
end

-- Shuffle's user "sq" is fastest, then two enemies, then teammates "a" (speed 4) and "b" (speed 2).
local function setup(rule)
	local sq = dummy("sq", "party", { speed = 30, rule = rule or "passTheBaton" })
	local a = dummy("a", "party", { speed = 4 })
	local b = dummy("b", "party", { speed = 2 })
	local e1 = dummy("e1", "enemy", { speed = 20 })
	local e2 = dummy("e2", "enemy", { speed = 15 })
	return BattleResolver.new({ sq, a, b }, { e1, e2 }, {}, {})
end

local function play(state, picks)
	for _, id in { "sq", "a", "b" } do
		BattleResolver.submit(state, id, picks and picks[id] or { kind = "attack", target = "e1" })
	end
	return BattleResolver.resolve(state, lowRng)
end

return function(t)
	t.test("Shuffle's data uses the passTheBaton rule", function()
		t.eq(Echoes.Shuffle.rule, "passTheBaton")
	end)

	t.test("the teammate furthest back jumps to the front", function()
		t.eq(order(play(setup("none"))), "sq,e1,e2,a,b", "normal order")
		local events = play(setup())
		t.eq(order(events), "sq,b,e1,e2,a")
		local baton = all(events, "baton")
		t.eq(#baton, 1)
		t.eq(baton[1].actor, "sq")
		t.eq(baton[1].target, "b")
	end)

	t.test("teammates who guard are skipped over", function()
		local events = play(setup(), { b = { kind = "guard" } })
		t.eq(order(events), "sq,a,e1,e2")
		t.eq(all(events, "baton")[1].target, "a")
	end)

	t.test("Shuffle guarding passes nothing", function()
		local events = play(setup(), { sq = { kind = "guard" } })
		t.eq(#all(events, "baton"), 0)
		t.eq(order(events), "e1,e2,a,b")
	end)

	t.test("nobody left to pass to, nothing happens", function()
		local events = play(setup(), { a = { kind = "guard" }, b = { kind = "guard" } })
		t.eq(#all(events, "baton"), 0)
	end)

	t.test("a slow Shuffle can only pass to someone still behind it", function()
		local sq = dummy("sq", "party", { speed = 3, rule = "passTheBaton" })
		local a = dummy("a", "party", { speed = 25 })
		local e1 = dummy("e1", "enemy", { speed = 20 })
		local state = BattleResolver.new({ sq, a }, { e1 }, {}, {})
		BattleResolver.submit(state, "sq", { kind = "attack", target = "e1" })
		BattleResolver.submit(state, "a", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(#all(events, "baton"), 0, "a already went")
	end)
end
