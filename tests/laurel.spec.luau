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
	local out = {}
	for _, e in events do
		if e.kind == "hit" and e.target == target then
			table.insert(out, e)
		end
	end
	return out
end

-- Laurel user "tree" (listed first, so lowRng enemies aim at it unless it's gone), a hurt teammate "pal",
-- and a teammate at full HP "buddy". `enemySkill` is what every enemy uses. The party is slow.
local function setup(opts)
	opts = opts or {}
	local tree = dummy("tree", "party", { speed = 1, rule = opts.rule or "standFirm" })
	local pal = dummy("pal", "party", { speed = 1, hp = opts.palHp or 200 })
	local buddy = dummy("buddy", "party", { speed = 1 })
	local enemies = {}
	for i = 1, opts.enemies or 1 do
		table.insert(
			enemies,
			dummy("e" .. i, "enemy", {
				speed = 20 + i,
				skills = {
					opts.enemySkill
						or { id = "bonk", name = "Bonk", element = "Physical", power = 20, target = "one" },
				},
			})
		)
	end
	return BattleResolver.new({ tree, pal, buddy }, enemies, {}, {})
end

-- Everyone in the party guards (or tree does `treeAction`), and enemies aim at `aim` (a party index).
local function play(state, aim, treeAction)
	BattleResolver.submit(state, "tree", treeAction or { kind = "guard" })
	BattleResolver.submit(state, "pal", { kind = "guard" })
	BattleResolver.submit(state, "buddy", { kind = "guard" })
	local function rng(min, max)
		if max == 3 then
			return aim -- picking a target among the 3 party members
		end
		return min
	end
	return BattleResolver.resolve(state, rng)
end

return function(t)
	t.test("Laurel's data uses the standFirm rule", function()
		t.eq(Echoes.Laurel.rule, "standFirm")
		t.eq(Echoes.Laurel.joinsFrom, "Wallflower")
	end)

	t.test("a hit aimed at the most hurt ally lands on Laurel", function()
		local state = setup()
		local events = play(state, 2) -- the enemy goes for pal (200 / 500)
		local covers = all(events, "cover")
		t.eq(#covers, 1)
		t.eq(covers[1].actor, "tree")
		t.eq(covers[1].target, "pal")
		t.eq(#hitsOn(events, "pal"), 0, "pal is safe")
		t.eq(#hitsOn(events, "tree"), 1, "Laurel took it")
		t.eq(state.fighters.pal.hp, 200)
		t.ok(state.fighters.tree.hp < 500)
	end)

	t.test("only once a round", function()
		local state = setup({ enemies = 2 })
		local events = play(state, 2) -- both enemies go for pal
		t.eq(#all(events, "cover"), 1)
		t.eq(#hitsOn(events, "tree"), 1)
		t.eq(#hitsOn(events, "pal"), 1, "the second hit gets through")
		-- Next round it's back.
		events = play(state, 2)
		t.eq(#all(events, "cover"), 1, "ready again next round")
	end)

	t.test("hits on anyone else aren't covered", function()
		local events = play(setup(), 3) -- buddy is at full HP
		t.eq(#all(events, "cover"), 0)
		t.eq(#hitsOn(events, "buddy"), 1)
	end)

	t.test("nobody hurt, nobody covered", function()
		local events = play(setup({ palHp = 500 }), 2)
		t.eq(#all(events, "cover"), 0)
		t.eq(#hitsOn(events, "pal"), 1)
	end)

	t.test("Laurel doesn't cover itself", function()
		local state = setup()
		state.fighters.tree.hp = 50 -- Laurel is the most hurt now, pal is next
		local events = play(state, 1)
		t.eq(#all(events, "cover"), 0)
		t.eq(#hitsOn(events, "tree"), 1)
	end)

	t.test("a hit-everyone skill: Laurel takes the hurt ally's share too", function()
		local state = setup({
			enemySkill = { id = "boom", name = "Boom", element = "Physical", power = 20, target = "all" },
		})
		local events = play(state, 1)
		t.eq(#all(events, "cover"), 1)
		t.eq(#hitsOn(events, "pal"), 0)
		t.eq(#hitsOn(events, "tree"), 2, "its own share plus pal's")
		t.eq(#hitsOn(events, "buddy"), 1)
	end)

	t.test("knocked out while covering a hit-everyone skill: Laurel isn't hit again", function()
		local tree = dummy("tree", "party", { rule = "standFirm", hp = 1 })
		local pal = dummy("pal", "party", { hp = 1, maxHp = 10000 })
		local boom = { id = "boom", name = "Boom", element = "Volt", power = 40, target = "all" }
		local enemy = dummy("e1", "enemy", { speed = 99, skills = { boom } })
		-- pal is listed first, so Laurel covers pal and goes down before its own share comes up.
		local state = BattleResolver.new({ pal, tree }, { enemy })
		BattleResolver.submit(state, "tree", { kind = "attack", target = "e1" })
		BattleResolver.submit(state, "pal", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(#hitsOn(events, "tree"), 1)
		t.eq(#all(events, "defeated"), 1)
		t.eq(state.fighters.pal.hp, 1)
	end)

	t.test("without the rule, nothing changes", function()
		local events = play(setup({ rule = "none" }), 2)
		t.eq(#all(events, "cover"), 0)
		t.eq(#hitsOn(events, "pal"), 1)
	end)

	t.test("a knocked out Laurel can't cover", function()
		local state = setup()
		state.fighters.tree.hp = 0
		local events = play(state, 1) -- aims at index 1 of the living (pal)
		t.eq(#all(events, "cover"), 0)
	end)

	t.test("Laurel's guard still halves the covered hit", function()
		local guarded = setup()
		play(guarded, 2)
		local open = setup()
		play(open, 2, { kind = "attack", target = "e1" })
		local tookGuarded = 500 - guarded.fighters.tree.hp
		local tookOpen = 500 - open.fighters.tree.hp
		t.ok(tookGuarded < tookOpen, "guarding helps")
	end)

	t.test("Laurel's user can't be knocked down", function()
		-- Give Laurel's user a weakness so a hit would normally knock it down.
		local state = setup({
			enemySkill = { id = "burn", name = "Burn", element = "Blaze", power = 20, target = "one" },
		})
		state.fighters.tree.affinities = { Blaze = "weak" }
		local events = play(state, 1, { kind = "attack", target = "e1" })
		local hit = hitsOn(events, "tree")[1]
		t.eq(hit.affinity, "weak", "still a weakness hit")
		t.eq(hit.knockdown, false)
		t.ok(not state.fighters.tree.down)
		t.eq(#all(events, "oneMore"), 0, "no One More for the enemy")
		-- Same setup without the rule does get knocked down.
		local plain = setup({
			rule = "none",
			enemySkill = { id = "burn", name = "Burn", element = "Blaze", power = 20, target = "one" },
		})
		plain.fighters.tree.affinities = { Blaze = "weak" }
		events = play(plain, 1, { kind = "attack", target = "e1" })
		t.eq(hitsOn(events, "tree")[1].knockdown, true)
	end)

	t.test("enemies never cover each other", function()
		local tree = dummy("tree", "party", { speed = 30 })
		local foeA = dummy("a", "enemy", { hp = 100, rule = "standFirm" })
		local foeB = dummy("b", "enemy", { hp = 300 })
		local state = BattleResolver.new({ tree }, { foeA, foeB }, {}, {})
		BattleResolver.submit(state, "tree", { kind = "attack", target = "a" })
		local events = BattleResolver.resolve(state, lowRng)
		t.eq(#all(events, "cover"), 0)
	end)
end
