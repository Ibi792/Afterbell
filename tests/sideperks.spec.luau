local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Loot = require("../src/shared/Logic/Loot")
local Shop = require("../src/shared/Logic/Shop")
local Quiz = require("../src/shared/Logic/Quiz")
local QuizQuestions = require("../src/shared/Data/QuizQuestions")
local Enemies = require("../src/shared/Data/Enemies")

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

local function me(perks)
	local f = BattleResolver.partyMember("me", "Me", Echoes.Reverb, 5)
	BattleResolver.applyPerks(f, perks or {})
	return f
end

return function(t)
	t.test("SP discount: skills cost less, never below 1", function()
		local plain = me()
		local zap = plain.skills[1]
		t.ok((zap.spCost or 0) > 1, "test needs a skill that costs more than 1")
		t.eq(BattleResolver.skillCost(plain, zap), zap.spCost)
		local cheap = me({ spDiscount = 1 })
		t.eq(BattleResolver.skillCost(cheap, zap), zap.spCost - 1)
		local one = { id = "x", name = "x", element = "Volt", power = 1, spCost = 1, target = "one" }
		t.eq(BattleResolver.skillCost(cheap, one), 1)
		local free = { id = "x", name = "x", element = "Volt", power = 1, target = "one" }
		t.eq(BattleResolver.skillCost(cheap, free), 0)
		local state = BattleResolver.new({ cheap }, { foe("e1") }, {}, {})
		local before = state.fighters.me.sp
		BattleResolver.submit(state, "me", { kind = "skill", skill = zap.id, target = "e1" })
		BattleResolver.resolve(state, lowRng)
		t.eq(state.fighters.me.sp, before - (zap.spCost - 1))
	end)

	t.test("SP discount lets you cast with exactly the discounted SP", function()
		local f = me()
		local zap = f.skills[1]
		f.sp = zap.spCost - 1
		local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
		t.eq(
			BattleResolver.check(state, "me", { kind = "skill", skill = zap.id, target = "e1" }),
			"not enough SP"
		)
		state.fighters.me.spDiscount = 1
		t.eq(BattleResolver.check(state, "me", { kind = "skill", skill = zap.id, target = "e1" }), nil)
	end)

	t.test("HP and speed bonuses add on, and survive a Swap", function()
		local plain = me()
		local f = me({ hpBonus = 20, speedBonus = 2 })
		t.eq(f.maxHp, plain.maxHp + 20)
		t.eq(f.hp, plain.hp + 20)
		t.eq(f.speed, plain.speed + 2)
		f.canSwap = true
		f.spDiscount = 1
		local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
		t.ok(BattleResolver.swap(state, "me", Echoes.Fanfare, 5))
		local fresh = BattleResolver.partyMember("x", "x", Echoes.Fanfare, 5)
		t.eq(state.fighters.me.maxHp, fresh.maxHp + 20)
		t.eq(state.fighters.me.hp, fresh.maxHp + 20, "full HP stays full")
		t.eq(state.fighters.me.speed, fresh.speed + 2)
		t.eq(state.fighters.me.spDiscount, 1)
	end)

	t.test("gear attack and SP bonuses add on, and survive a Swap", function()
		local plain = me()
		local f = me({ attackBonus = 4, spBonus = 6 })
		t.eq(f.attack, plain.attack + 4)
		t.eq(f.maxSp, plain.maxSp + 6)
		t.eq(f.sp, plain.sp + 6)
		f.canSwap = true
		local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
		t.ok(BattleResolver.swap(state, "me", Echoes.Fanfare, 5))
		local fresh = BattleResolver.partyMember("x", "x", Echoes.Fanfare, 5)
		t.eq(state.fighters.me.attack, fresh.attack + 4)
		t.eq(state.fighters.me.maxSp, fresh.maxSp + 6)
		t.eq(state.fighters.me.sp, fresh.maxSp + 6, "full SP stays full")
	end)

	t.test("Look Both Ways: weaknesses read nicely, nothing when there are none", function()
		local f = foe("e1")
		f.affinities = { Frost = "weak", Blaze = "weak", Volt = "resist" }
		t.eq(BattleResolver.weaknesses(f), "Blaze, Frost")
		f.affinities = { Volt = "resist" }
		t.eq(BattleResolver.weaknesses(f), nil)
		f.affinities = nil
		t.eq(BattleResolver.weaknesses(f), nil)
	end)

	t.test("Robot Buddy: a small extra hit after each real turn, not after a guard", function()
		local function robotHits(action)
			local f = me({ robotBuddy = 8 })
			f.speed = 99
			local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
			BattleResolver.submit(state, "me", action)
			local amount = nil
			for _, e in BattleResolver.resolve(state, lowRng) do
				if e.kind == "hit" and e.skill == "robot" then
					amount = e.amount
				end
			end
			return amount
		end
		t.eq(robotHits({ kind = "attack", target = "e1" }), 8)
		t.eq(robotHits({ kind = "guard" }), nil)
	end)

	t.test("Home Cooking: snacks restore 25% more", function()
		local Items = require("../src/shared/Data/Items")
		local function healed(perks)
			local f = me(perks)
			f.hp = 1
			f.speed = 99
			local state = BattleResolver.new({ f }, { foe("e1") }, { JuiceBox = 1 }, Items)
			BattleResolver.submit(state, "me", { kind = "item", item = "JuiceBox", target = "me" })
			for _, e in BattleResolver.resolve(state, lowRng) do
				if e.kind == "item" and e.target == "me" then
					return e.amount
				end
			end
			return 0
		end
		t.eq(healed({}), Items.JuiceBox.amount)
		t.eq(healed({ itemBoost = 25 }), math.floor(Items.JuiceBox.amount * 1.25))
	end)

	t.test("Rush boost: your share of Rush hits harder", function()
		local function rushTotal(perks)
			local f = me(perks)
			f.speed = 50
			local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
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
		local boosted = rushTotal({ rushBoost = 25 })
		t.ok(plain > 0)
		t.ok(boosted > plain, string.format("boosted %d vs plain %d", boosted, plain))
	end)

	t.test("timing boost: only on hits that nailed the timing tap", function()
		local function zapDamage(perks, tapped)
			local f = me(perks)
			f.speed = 50
			local state = BattleResolver.new({ f }, { foe("e1") }, {}, {})
			local zap = f.skills[1]
			t.ok(zap.timing, "Reverb's first skill has a timing tap")
			BattleResolver.submit(state, "me", { kind = "skill", skill = zap.id, target = "e1" })
			if tapped then
				t.ok(BattleResolver.markTiming(state, "me"))
			end
			for _, e in BattleResolver.resolve(state, lowRng) do
				if e.kind == "hit" and e.actor == "me" then
					return e.amount
				end
			end
			return 0
		end
		t.eq(zapDamage({ timingBoost = 50 }, false), zapDamage(nil, false), "no tap, no boost")
		t.ok(zapDamage({ timingBoost = 50 }, true) > zapDamage(nil, true), "tapped and boosted")
	end)

	t.test("XP and Marks bonuses round to whole numbers", function()
		t.eq(Loot.withBonus(20, nil), 20)
		t.eq(Loot.withBonus(20, 0), 20)
		t.eq(Loot.withBonus(20, 15), 23)
		t.eq(Loot.withBonus(7, 20), 8)
	end)

	t.test("drop bonus adds to the drop chance, never past 100", function()
		local function always(min, max)
			return if max == 100 then 30 else min
		end
		t.eq(#Loot.drops({ "Wallflower" }, Enemies, always), 0, "30 is over the normal 20")
		t.eq(#Loot.drops({ "Wallflower" }, Enemies, always, 10), 1, "20 + 10 = 30 drops")
		t.eq(#Loot.drops({ "LonelyJukebox" }, Enemies, lowRng, 50), 1)
	end)

	t.test("shop discount rounds and never hits 0", function()
		t.eq(Shop.discounted(25, nil), 25)
		t.eq(Shop.discounted(25, 20), 20)
		t.eq(Shop.discounted(35, 20), 28)
		t.eq(Shop.discounted(1, 50), 1)
		t.eq(Shop.prices({ { item = "JuiceBox", price = 50 } }, 20).JuiceBox, 40)
	end)

	t.test("quiz hint always points at a wrong answer", function()
		for seed = 1, 40 do
			local progress = { seed = seed, day = 1, answered = 0, right = 0 }
			for day = 1, 5 do
				progress.day = day
				for answered = 0, Quiz.QUESTIONS_PER_DAY - 1 do
					progress.answered = answered
					local q = Quiz.questionsFor(QuizQuestions, seed, day)[answered + 1]
					local hint = Quiz.hint(QuizQuestions, progress, day)
					t.ok(
						hint ~= nil and hint ~= q.answer and q.options[hint] ~= nil,
						"hint is a real wrong option"
					)
				end
				progress.answered = Quiz.QUESTIONS_PER_DAY
				t.eq(Quiz.hint(QuizQuestions, progress, day), nil, "no quiz, no hint")
			end
		end
	end)
end
