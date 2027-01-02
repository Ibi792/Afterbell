-- World 8's boss, phase 2: The Quiet Architect erases the crew's color and rallied friends shout it back
-- (BattleResolver rule 13), plus Ms. Okafor patching the crew up between fights in the Silent City.
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Enemies = require("../src/shared/Data/Enemies")
local Worlds = require("../src/shared/Data/Worlds")
local FinaleVoices = require("../src/shared/Data/FinaleVoices")
local SideBondDefs = require("../src/shared/Data/SideBonds")
local Story = require("../src/shared/Logic/Story")
local Underside = require("../src/shared/Logic/Underside")
local SoundCues = require("../src/shared/Logic/SoundCues")

local function lowRng(min, _max)
	return min
end

local function dummy(id, side, overrides)
	local f = {
		id = id,
		name = id,
		side = side,
		hp = 1000,
		maxHp = 1000,
		sp = 20,
		maxSp = 20,
		attack = 50,
		defense = 50,
		speed = 10,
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

-- A boss that barely scratches anyone, so only the erase rules move HP around.
local function boss(hp)
	return dummy("boss", "enemy", { hp = hp, maxHp = 1000, attack = 1, erases = true })
end

local function find(events, kind, target)
	for _, e in events do
		if e.kind == kind and (target == nil or e.target == target) then
			return e
		end
	end
	return nil
end

local function voice(name)
	return { name = name, line = name .. " shouts!" }
end

return function(t)
	t.test("the Architect is the only enemy that erases", function()
		t.eq(BattleResolver.enemy("e1", Enemies.QuietArchitect).erases, true)
		for id, def in Enemies do
			if id ~= "QuietArchitect" then
				t.ok(not def.erase, id .. " shouldn't erase")
			end
		end
	end)

	t.test("nothing happens while the boss is above half HP", function()
		local s = BattleResolver.new({ dummy("a", "party"), dummy("b", "party") }, { boss(600) })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(find(events, "erase"), nil)
		t.eq(BattleResolver.anyErased(s), false)
	end)

	t.test("at half HP the next round starts with the whole party erased, once", function()
		local s = BattleResolver.new({ dummy("a", "party"), dummy("b", "party", { hp = 0 }) }, { boss(500) })
		local events = BattleResolver.resolve(s, lowRng)
		local e = find(events, "erase")
		t.ok(e, "erased")
		t.eq(e.actor, "boss")
		t.eq(events[2], e, "right after the round starts")
		t.eq(s.fighters.a.erased, true)
		t.eq(s.fighters.b.erased, true, "even someone knocked out")
		t.eq(s.erasedRound, 1)
		-- Later rounds never erase again, even once everyone has their color back.
		for _ = 1, BattleResolver.ERASE_ROUNDS + 2 do
			t.eq(find(BattleResolver.resolve(s, lowRng), "erase"), nil)
		end
		t.eq(BattleResolver.anyErased(s), false)
	end)

	t.test("an erased fighter hits softer, Rush included", function()
		local function damage(erased)
			local s = BattleResolver.new(
				{ dummy("a", "party", { erased = erased, speed = 99 }) },
				{ dummy("e", "enemy", { attack = 1 }) }
			)
			BattleResolver.submit(s, "a", { kind = "attack", target = "e" })
			return find(BattleResolver.resolve(s, lowRng), "hit", "e").amount
		end
		local normal, soft = damage(nil), damage(true)
		t.ok(soft < normal, "softer")
		t.ok(math.abs(soft / normal - BattleResolver.ERASE_SOFT) < 0.1, "about ERASE_SOFT as hard")
	end)

	t.test("one voice a round gives one ally their color back, living allies first", function()
		local s = BattleResolver.new({
			dummy("a", "party", { hp = 0 }),
			dummy("b", "party"),
			dummy("c", "party"),
		}, { boss(400) })
		s.voices = { voice("Rosa"), voice("Pip") }
		BattleResolver.resolve(s, lowRng) -- round 1: erased
		local events = BattleResolver.resolve(s, lowRng)
		local v = find(events, "voice")
		t.eq(v.target, "b", "the knocked out ally waits")
		t.eq(v.skillName, "Rosa")
		t.eq(v.line, "Rosa shouts!")
		t.eq(s.fighters.b.erased, nil)
		t.eq(s.fighters.c.erased, true)
		t.eq(#s.voices, 1, "used up")
		t.eq(find(BattleResolver.resolve(s, lowRng), "voice").target, "c")
		t.eq(s.fighters.a.erased, true, "out of voices")
	end)

	t.test("leftover voices heal the most hurt ally once nobody is erased", function()
		local s = BattleResolver.new({
			dummy("a", "party", { hp = 900 }),
			dummy("b", "party", { hp = 300 }),
		}, { boss(400) })
		s.voices = { voice("Rosa"), voice("Pip"), voice("Dale") }
		for _ = 1, 3 do
			BattleResolver.resolve(s, lowRng) -- erase, then Rosa and Pip bring both colors back
		end
		t.eq(BattleResolver.anyErased(s), false)
		local before = s.fighters.b.hp
		local v = find(BattleResolver.resolve(s, lowRng), "voice")
		t.eq(v.effect, "heal")
		t.eq(v.target, "b")
		t.eq(v.skillName, "Dale")
		t.ok(v.amount > 0 and v.amount <= math.floor(1000 * BattleResolver.VOICE_HEAL))
		t.ok(s.fighters.b.hp > before - 5, "healed (minus the boss's scratch)")
	end)

	t.test("with no friends rallied, colors come back by themselves after ERASE_ROUNDS", function()
		local s = BattleResolver.new({ dummy("a", "party"), dummy("b", "party") }, { boss(400) })
		BattleResolver.resolve(s, lowRng)
		for _ = 2, BattleResolver.ERASE_ROUNDS do
			local events = BattleResolver.resolve(s, lowRng)
			t.eq(find(events, "recolor"), nil)
			t.eq(find(events, "voice"), nil)
		end
		local events = BattleResolver.resolve(s, lowRng)
		t.ok(find(events, "recolor", "a") and find(events, "recolor", "b"))
		t.eq(BattleResolver.anyErased(s), false)
	end)

	t.test("finaleVoices: one per rallied friend, in the order they said yes", function()
		local list = Story.finaleVoices({ "Pip", "Nobody", "Rosa" }, FinaleVoices)
		t.eq(#list, 2)
		t.eq(list[1].name, FinaleVoices.Pip.name)
		t.eq(list[2].line, FinaleVoices.Rosa.line)
		t.eq(#Story.finaleVoices({}, FinaleVoices), 0)
	end)

	t.test("every friend who can rally has a voice, and every voice is a real friend", function()
		for _, beat in Story.BEATS do
			if beat.after == "rally" then
				local v = FinaleVoices[beat.who]
				t.ok(v, beat.who .. " has no voice")
				t.ok(#v.name > 0 and #v.line > 0 and #v.line <= 70, beat.who .. "'s line should fit a banner")
				t.ok(not string.find(v.line, "\u{2014}"), "no em dashes")
			end
		end
		for id in FinaleVoices do
			t.ok(SideBondDefs[id], id .. " isn't a side Bond friend")
		end
	end)

	t.test("the Silent City has Ms. Okafor as its helper, and she adds to the breather", function()
		t.eq(Worlds[8].helper, "Okafor")
		t.ok(SideBondDefs.Okafor)
		for _, w in Worlds do
			if w.id ~= 8 then
				t.eq(w.helper, nil)
			end
		end
		local function after(helper)
			local run = { carry = {}, tired = {} }
			Underside.storeStats(
				run :: any,
				{ { id = "a", hp = 10, sp = 0, maxHp = 100, maxSp = 100 } },
				helper
			)
			return run.carry.a
		end
		local plain, helped = after(nil), after(true)
		t.eq(
			helped.hp - plain.hp,
			math.floor(100 * (Underside.BREATHER_HP + Underside.HELPER_HP))
				- math.floor(100 * Underside.BREATHER_HP)
		)
		t.ok(helped.sp > plain.sp)
	end)

	t.test("voices and recolors play the heal sound", function()
		t.eq(SoundCues.forBattleEvent({ kind = "voice" }), "heal")
		t.eq(SoundCues.forBattleEvent({ kind = "recolor" }), "heal")
	end)
end
