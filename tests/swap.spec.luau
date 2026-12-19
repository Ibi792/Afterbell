local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")

local function lowRng(min, _max)
	return min
end

local function hasSkill(f, id)
	for _, s in f.skills do
		if s.id == id then
			return true
		end
	end
	return false
end

-- You (Reverb, can Swap) and Juno (Mixtape, can't) against two Wallflowers.
local function setup(level)
	local you = BattleResolver.partyMember("p1", "You", Echoes.Reverb, level or 1)
	you.canSwap = true
	local juno = BattleResolver.partyMember("Juno", "Juno", Echoes.Mixtape, 1)
	local enemies = {
		BattleResolver.enemy("e1", Enemies.Wallflower),
		BattleResolver.enemy("e2", Enemies.Wallflower),
	}
	return BattleResolver.new({ you, juno }, enemies, {}, {})
end

return function(t)
	t.test("party members remember which Echo they use", function()
		local state = setup()
		t.eq(state.fighters.p1.echo, "Reverb")
		t.eq(state.fighters.Juno.echo, "Mixtape")
	end)

	t.test("swapping changes skills, rule, stats and gives a swap event", function()
		local state = setup(1)
		local ok, why, event = BattleResolver.swap(state, "p1", Echoes.Fanfare, 3)
		t.ok(ok, why)
		local f = state.fighters.p1
		t.eq(f.echo, "Fanfare")
		t.eq(f.rule, "partyHype")
		t.ok(hasSkill(f, "kazoo"), "Fanfare's skill")
		t.ok(not hasSkill(f, "zap"), "Reverb's skill is gone")
		local stats = BattleResolver.partyStats(3)
		t.eq(f.maxHp, stats.maxHp)
		t.eq(f.attack, stats.attack)
		t.eq(f.speed, stats.speed)
		t.eq(f.name, "You", "name stays")
		t.eq((event :: any).kind, "swap")
		t.eq((event :: any).skillName, "Fanfare")
		t.eq((event :: any).amount, 3)
	end)

	t.test("HP and SP keep their share of the max", function()
		local state = setup(1)
		local f = state.fighters.p1
		f.hp = math.floor(f.maxHp / 2)
		f.sp = 0
		BattleResolver.swap(state, "p1", Echoes.Fanfare, 5)
		t.ok(math.abs(f.hp / f.maxHp - 0.5) < 0.02, "half HP")
		t.eq(f.sp, 0, "empty SP stays empty")
	end)

	t.test("a bookmark Swaps with you, so it can't rewind past your max HP", function()
		local state = setup(10)
		local f = state.fighters.p1
		f.bookmarkHp = f.maxHp -- marked at full HP, then Swap to a low level Echo on a One More
		f.bookmarkBy = "p1"
		state.phase = "oneMore"
		state.oneMoreActor = "p1"
		t.ok(BattleResolver.swap(state, "p1", Echoes.Fanfare, 1))
		t.eq(f.bookmarkHp, f.maxHp, "still marked at full")
		f.hp = 10
		BattleResolver.submit(state, "p1", { kind = "guard" })
		BattleResolver.resolve(state, lowRng)
		t.eq(f.hp, f.maxHp, "rewound to full, not past it")
	end)

	t.test("a sliver of HP never rounds down to knocked out", function()
		local state = setup(5)
		local f = state.fighters.p1
		f.hp = 1
		BattleResolver.swap(state, "p1", Echoes.Fanfare, 1)
		t.eq(f.hp, 1)
	end)

	t.test("only once per turn, and you still pick after", function()
		local state = setup()
		t.ok((BattleResolver.swap(state, "p1", Echoes.Fanfare, 1)))
		local ok, why = BattleResolver.swap(state, "p1", Echoes.Reverb, 1)
		t.ok(not ok)
		t.eq(why, "already swapped this turn")
		t.ok(table.find(BattleResolver.waitingOn(state), "p1") ~= nil, "still picking")
		t.ok((BattleResolver.submit(state, "p1", { kind = "skill", skill = "kazoo", target = "e1" })))
	end)

	t.test("the next turn gets a fresh Swap", function()
		local state = setup()
		BattleResolver.swap(state, "p1", Echoes.Fanfare, 1)
		BattleResolver.submit(state, "p1", { kind = "guard" })
		BattleResolver.submit(state, "Juno", { kind = "guard" })
		BattleResolver.resolve(state, lowRng)
		t.eq(state.phase, "choosing")
		t.ok((BattleResolver.swap(state, "p1", Echoes.Reverb, 1)), "can swap back next round")
		t.eq(state.fighters.p1.echo, "Reverb")
	end)

	t.test("no swapping after you've picked, or to the Echo you already use", function()
		local state = setup()
		t.ok(not (BattleResolver.swap(state, "p1", Echoes.Reverb, 1)), "same Echo")
		BattleResolver.submit(state, "p1", { kind = "guard" })
		local ok, why = BattleResolver.swap(state, "p1", Echoes.Fanfare, 1)
		t.ok(not ok)
		t.eq(why, "not picking now")
	end)

	t.test("classmates can't swap, and nobody swaps to a classmate's Echo", function()
		local state = setup()
		t.ok(not (BattleResolver.swap(state, "Juno", Echoes.Fanfare, 1)), "Juno keeps Mixtape")
		t.ok(not (BattleResolver.swap(state, "p1", Echoes.Drip, 1)), "Drip is Theo's")
		t.ok(not (BattleResolver.swap(state, "p1", nil, 1)), "junk")
		t.ok(not (BattleResolver.swap(state, "e1", Echoes.Fanfare, 1)), "enemies")
	end)

	t.test("the new Echo's skills work in the round", function()
		local state = setup()
		BattleResolver.swap(state, "p1", Echoes.Fanfare, 1)
		t.ok((BattleResolver.submit(state, "p1", { kind = "skill", skill = "kazoo", target = "e1" })))
		BattleResolver.submit(state, "Juno", { kind = "guard" })
		local events = BattleResolver.resolve(state, lowRng)
		local found = false
		for _, e in events do
			if e.kind == "hit" and e.actor == "p1" and e.skillName == "Kazoo" then
				found = true
			end
		end
		t.ok(found, "Kazoo hit")
	end)
end
