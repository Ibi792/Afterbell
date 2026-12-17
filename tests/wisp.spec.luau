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
			{ id = "bonk", name = "Bonk", element = "Physical", power = 5, target = "one" },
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

local function hitsOn(events, target)
	local n = 0
	for _, e in events do
		if e.kind == "hit" and e.target == target then
			n += 1
		end
	end
	return n
end

-- Wisp's user "wisp" is listed first, so lowRng enemies always go for it when they can.
local function setup(opts)
	opts = opts or {}
	local wisp = dummy("wisp", "party", { speed = opts.wispSpeed or 30, rule = opts.rule or "fadeOut" })
	local pal = dummy("pal", "party", { speed = 5 })
	local foe = dummy("e1", "enemy", {
		speed = 20,
		skills = {
			opts.enemySkill
				or { id = "bonk", name = "Bonk", element = "Physical", power = 5, target = "one" },
		},
	})
	return BattleResolver.new({ wisp, pal }, { foe }, {}, {})
end

local function play(state, wispAction)
	BattleResolver.submit(state, "wisp", wispAction or { kind = "attack", target = "e1" })
	BattleResolver.submit(state, "pal", { kind = "guard" })
	return BattleResolver.resolve(state, lowRng)
end

return function(t)
	t.test("Wisp's data uses the fadeOut rule", function()
		t.eq(Echoes.Wisp.rule, "fadeOut")
	end)

	t.test("after acting, enemies pick someone else", function()
		local plain = play(setup({ rule = "none" }))
		t.eq(hitsOn(plain, "wisp"), 1, "normally the enemy goes for wisp")
		local state = setup()
		local events = play(state)
		t.eq(#all(events, "fade"), 1)
		t.eq(all(events, "fade")[1].actor, "wisp")
		t.eq(hitsOn(events, "wisp"), 0)
		t.eq(hitsOn(events, "pal"), 1)
	end)

	t.test("guarding doesn't fade", function()
		local events = play(setup(), { kind = "guard" })
		t.eq(#all(events, "fade"), 0)
		t.eq(hitsOn(events, "wisp"), 1)
	end)

	t.test("a slow Wisp stays faded into next round, until its own turn", function()
		local state = setup({ wispSpeed = 1 }) -- the enemy moves before wisp every round
		local events = play(state)
		t.eq(hitsOn(events, "wisp"), 1, "the enemy hit before wisp faded")
		t.ok(state.fighters.wisp.faded, "faded at round end")
		events = play(state, { kind = "guard" })
		t.eq(hitsOn(events, "wisp"), 0, "still faded when the enemy moves next round")
		t.ok(not state.fighters.wisp.faded, "back in sight after its turn")
		events = play(state, { kind = "guard" })
		t.eq(hitsOn(events, "wisp"), 1, "and it can be hit again")
	end)

	t.test("hit-everyone skills still reach it", function()
		local events = play(setup({
			enemySkill = { id = "boom", name = "Boom", element = "Physical", power = 5, target = "all" },
		}))
		t.eq(hitsOn(events, "wisp"), 1)
	end)

	t.test("if Wisp is the only one left, it can still be picked", function()
		local state = setup()
		state.fighters.pal.hp = 0
		local events = play(state)
		t.eq(#all(events, "fade"), 1)
		t.eq(hitsOn(events, "wisp"), 1)
	end)
end
