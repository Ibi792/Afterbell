local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")
local Items = require("../src/shared/Data/Items")

-- Always picks the lowest choice, so enemy moves are predictable.
local function lowRng(min, _max)
	return min
end

-- A tiny seeded rng (LCG) so the long fights are random but repeatable.
local function seeded(seed)
	local s = seed
	return function(min, max)
		s = (s * 1103515245 + 12345) % 2147483648
		return min + s % (max - min + 1)
	end
end

local function dummy(id, side, overrides)
	local f = {
		id = id,
		name = id,
		side = side,
		hp = 100,
		maxHp = 100,
		sp = 20,
		maxSp = 20,
		attack = 50,
		defense = 50,
		speed = 10,
		affinities = nil,
		skills = {
			{ id = "zap", name = "Zap", element = "Volt", power = 40, spCost = 4, target = "one" },
			{ id = "wave", name = "Wave", element = "Volt", power = 20, spCost = 8, target = "all" },
			{ id = "mend", name = "Mend", element = "Radiant", power = 30, spCost = 5, target = "ally" },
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

local function kinds(events)
	local out = {}
	for _, e in events do
		table.insert(out, e.kind)
	end
	return table.concat(out, ",")
end

local function find(events, kind, actor)
	for _, e in events do
		if e.kind == kind and (actor == nil or e.actor == actor) then
			return e
		end
	end
	return nil
end

return function(t)
	t.test("a new battle waits on every living party member", function()
		local s = BattleResolver.new({ dummy("p1", "party"), dummy("p2", "party") }, { dummy("e1", "enemy") })
		t.eq(s.phase, "choosing")
		t.eq(#BattleResolver.waitingOn(s), 2)
		t.ok(BattleResolver.submit(s, "p1", { kind = "guard" }))
		t.eq(#BattleResolver.waitingOn(s), 1)
		t.ok(not BattleResolver.ready(s))
	end)

	t.test("submit refuses bad actions", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { sp = 3 }), dummy("p2", "party") },
			{ dummy("e1", "enemy") }
		)
		local function reason(actor, action)
			local ok, why = BattleResolver.submit(s, actor, action)
			t.ok(not ok, "should refuse")
			return why
		end
		t.eq(reason("e1", { kind = "guard" }), "not a fighter who can act")
		t.eq(reason("nobody", { kind = "guard" }), "not a fighter who can act")
		t.eq(reason("p1", "guard"), "bad action")
		t.eq(reason("p1", { kind = "dance" }), "bad action")
		t.eq(reason("p1", { kind = "attack", target = "p2" }), "pick an enemy")
		t.eq(reason("p1", { kind = "skill", skill = "nope", target = "e1" }), "unknown skill")
		t.eq(reason("p1", { kind = "skill", skill = "zap", target = "e1" }), "not enough SP")
		t.eq(reason("p2", { kind = "skill", skill = "mend", target = "e1" }), "pick an ally")
		t.ok(BattleResolver.submit(s, "p2", { kind = "skill", skill = "mend", target = "p1" }))
	end)

	t.test("timer ran out: nobody picked, so everyone guards", function()
		local s = BattleResolver.new({ dummy("p1", "party") }, { dummy("e1", "enemy") })
		local events = BattleResolver.resolve(s, lowRng)
		t.ok(find(events, "guard", "p1"), "p1 guarded")
		local hitP1 = find(events, "hit", "e1")
		t.ok(hitP1, "enemy still attacks")
		t.eq(hitP1.amount, 20, "guard halves Zap 40")
		t.eq(s.phase, "choosing")
		t.eq(s.round, 2)
	end)

	t.test("faster fighters act first, and a guard goes up before anyone moves", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 5 }) },
			{ dummy("e1", "enemy", { speed = 20 }) }
		)
		BattleResolver.submit(s, "p1", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(kinds(events), "round,guard,hit")
		t.eq(events[3].actor, "e1")
		t.eq(events[3].amount, 20)

		BattleResolver.submit(s, "p1", { kind = "attack", target = "e1" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(events[2].actor, "e1", "enemy is faster")
		t.eq(events[3].actor, "p1")
		t.eq(events[2].amount, 40, "no guard this round")
	end)

	t.test("skills cost SP; all-target skills hit every enemy", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }) },
			{ dummy("e1", "enemy"), dummy("e2", "enemy") }
		)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "wave" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.fighters.p1.sp, 12)
		t.eq(s.fighters.e1.hp, 80)
		t.eq(s.fighters.e2.hp, 80)
		t.ok(find(events, "hit", "p1"))
	end)

	t.test("healing an ally caps at max HP", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }), dummy("p2", "party", { hp = 90, speed = 30 }) },
			{ dummy("e1", "enemy", { attack = 1 }) }
		)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "mend", target = "p2" })
		BattleResolver.submit(s, "p2", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(find(events, "heal", "p1").amount, 10)
	end)

	t.test("weakness knocks down and gives One More, then the round carries on", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }), dummy("p2", "party", { speed = 1 }) },
			{
				dummy("e1", "enemy", { hp = 200, maxHp = 200, speed = 10, affinities = { Volt = "weak" } }),
				dummy("e2", "enemy", { hp = 200, maxHp = 200, speed = 5, affinities = { Volt = "weak" } }),
			}
		)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.submit(s, "p2", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "oneMore")
		t.eq(s.oneMoreActor, "p1")
		t.ok(s.fighters.e1.down)
		t.eq(events[#events].kind, "oneMore")
		t.eq(BattleResolver.waitingOn(s)[1], "p1")

		local ok, why = BattleResolver.submit(s, "p2", { kind = "attack", target = "e1" })
		t.ok(not ok and why == "not your One More")

		-- Knock the second one down too: another One More, and now everyone is down.
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e2" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "oneMore")
		t.ok(BattleResolver.canRush(s), "all enemies down")

		-- Hitting a downed enemy again: damage, but no more One More. Then the round finishes.
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "choosing")
		t.eq(s.round, 2)
		t.ok(find(events, "getUp", "e1"), "e1 gets up on its turn")
		t.ok(find(events, "getUp", "e2"), "e2 gets up on its turn")
		t.eq(s.fighters.p1.sp, 8, "3 Zaps")
	end)

	t.test("letting the One More time out just finishes the round", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }) },
			{ dummy("e1", "enemy", { affinities = { Volt = "weak" } }) }
		)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "oneMore")
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "choosing")
		t.eq(s.fighters.e1.hp, 40, "only the first Zap landed")
		t.ok(find(events, "getUp", "e1"))
	end)

	t.test("a guarding target isn't knocked down", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { affinities = { Volt = "weak" } }) },
			{ dummy("e1", "enemy", { speed = 30 }) }
		)
		BattleResolver.submit(s, "p1", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		local h = find(events, "hit", "e1")
		t.eq(h.affinity, "weak")
		t.eq(h.knockdown, false)
		t.ok(not s.fighters.p1.down)
	end)

	t.test("an enemy that hits a weakness acts again right away", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 1, hp = 200, maxHp = 200, affinities = { Volt = "weak" } }) },
			{ dummy("e1", "enemy", { speed = 30 }) }
		)
		BattleResolver.submit(s, "p1", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(kinds(events), "round,hit,oneMore,hit,getUp,hit")
		t.eq(s.fighters.p1.hp, 80, "two Zaps at 1.5x")
	end)

	t.test("a dead target is swapped for the next living one", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }), dummy("p2", "party", { speed = 20 }) },
			{ dummy("e1", "enemy", { hp = 10 }), dummy("e2", "enemy") }
		)
		BattleResolver.submit(s, "p1", { kind = "attack", target = "e1" })
		BattleResolver.submit(s, "p2", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		t.ok(find(events, "defeated"), "e1 defeated")
		local second = nil
		for _, e in events do
			if e.kind == "hit" and e.actor == "p2" then
				second = e
			end
		end
		t.eq(second.target, "e2")
	end)

	t.test("win and lose end the battle on the spot", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }) },
			{ dummy("e1", "enemy", { hp = 5 }) }
		)
		BattleResolver.submit(s, "p1", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "won")
		t.eq(events[#events].kind, "won")
		t.ok(find(events, "hit", "e1") == nil, "e1 never got to act")
		local ok = BattleResolver.submit(s, "p1", { kind = "guard" })
		t.ok(not ok, "no actions after the end")
		t.eq(#BattleResolver.resolve(s, lowRng), 0)

		local l = BattleResolver.new(
			{ dummy("p1", "party", { hp = 5 }) },
			{ dummy("e1", "enemy", { speed = 30 }) }
		)
		BattleResolver.resolve(l, lowRng)
		t.eq(l.phase, "lost")
	end)

	t.test("party members come from Echo data and unlock skills by level", function()
		local p = BattleResolver.partyMember("you", "You", Echoes.Tardy, 1)
		t.eq(p.side, "party")
		t.eq(#p.skills, 1, "only Chill at level 1 (Detention is a rule skill)")
		t.eq(p.skills[1].id, "chill")
		local later = BattleResolver.partyMember("you", "You", Echoes.Tardy, 9)
		t.eq(#later.skills, 3)
		t.ok(later.maxHp > p.maxHp)
	end)

	t.test("full fight: Juno (Mixtape) beats Party Popper and Wallflower", function()
		local juno = BattleResolver.partyMember("Juno", "Juno", Echoes.Mixtape, 3)
		local s = BattleResolver.new({ juno }, {
			BattleResolver.enemy("e1", Enemies.PartyPopper),
			BattleResolver.enemy("e2", Enemies.Wallflower),
		})
		local rng = seeded(7)
		local rounds = 0
		while s.phase ~= "won" and s.phase ~= "lost" do
			rounds += 1
			t.ok(rounds < 60, "fight never ended")
			local enemies = BattleResolver.livingEnemies(s)
			local me = s.fighters.Juno
			if me.sp >= 4 then
				BattleResolver.submit(s, "Juno", { kind = "skill", skill = "gust", target = enemies[1] })
			else
				BattleResolver.submit(s, "Juno", { kind = "attack", target = enemies[1] })
			end
			BattleResolver.resolve(s, rng)
		end
		t.eq(s.phase, "won")
		t.ok(s.fighters.Juno.hp > 0)
	end)

	t.test("fights always end, win or lose, for 100 seeds", function()
		for seed = 1, 100 do
			local rng = seeded(seed)
			local party = {
				BattleResolver.partyMember("you", "You", Echoes.Reverb, 1),
				BattleResolver.partyMember("Theo", "Theo", Echoes.Drip, 1),
			}
			local enemies = {}
			for i, id in { "PartyPopper", "SkipTrack", "GhostGuest", "PunchBowl" } do
				table.insert(enemies, BattleResolver.enemy("e" .. i, Enemies[id]))
			end
			local s = BattleResolver.new(party, enemies)
			local steps = 0
			while s.phase ~= "won" and s.phase ~= "lost" do
				steps += 1
				assert(steps < 300, "seed " .. seed .. " never ended")
				for _, id in BattleResolver.waitingOn(s) do
					local foes = BattleResolver.livingEnemies(s)
					local f = s.fighters[id]
					local pick = rng(1, 3)
					if pick == 1 then
						BattleResolver.submit(s, id, { kind = "guard" })
					elseif pick == 2 or f.sp < 4 then
						BattleResolver.submit(s, id, { kind = "attack", target = foes[rng(1, #foes)] })
					else
						BattleResolver.submit(
							s,
							id,
							{ kind = "skill", skill = f.skills[1].id, target = foes[1] }
						)
					end
				end
				BattleResolver.resolve(s, rng)
				for _, f in s.fighters do
					assert(f.hp >= 0 and f.hp <= f.maxHp, "hp out of range")
					assert(f.sp >= 0, "sp below 0")
				end
			end
		end
	end)

	t.test("items heal, restore SP, and get used up", function()
		local s = BattleResolver.new({
			dummy("p1", "party", { speed = 30, hp = 20, sp = 2 }),
			dummy("p2", "party", { speed = 30, hp = 50 }),
		}, { dummy("e1", "enemy", { attack = 1 }) }, { JuiceBox = 1, TrailMix = 1, FizzyPop = 1 }, Items)
		t.ok(BattleResolver.submit(s, "p1", { kind = "item", item = "JuiceBox", target = "p1" }))
		local ok, why = BattleResolver.submit(s, "p2", { kind = "item", item = "JuiceBox", target = "p1" })
		t.ok(not ok and why == "none left", "the last Juice Box is already spoken for")
		t.ok(BattleResolver.submit(s, "p2", { kind = "item", item = "TrailMix" }))
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.items.JuiceBox, nil, "used up")
		t.eq(s.items.TrailMix, nil)
		t.eq(s.items.FizzyPop, 1)
		local healed = 0
		for _, e in events do
			if e.kind == "item" then
				healed += 1
				t.eq(e.effect, "heal")
			end
		end
		t.eq(healed, 3, "Juice Box on p1, Trail Mix on both")
		t.ok(s.fighters.p1.hp >= 95, "p1 back near full (one tiny hit after the heals)")

		t.ok(BattleResolver.submit(s, "p1", { kind = "item", item = "FizzyPop", target = "p1" }))
		BattleResolver.submit(s, "p2", { kind = "guard" })
		BattleResolver.resolve(s, lowRng)
		t.eq(s.fighters.p1.sp, 14)
		t.eq(s.items.FizzyPop, nil)
	end)

	t.test("item checks: unknown, empty bag, wrong target", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party") },
			{ dummy("e1", "enemy") },
			{ JuiceBox = 1 },
			Items
		)
		local _, a = BattleResolver.submit(s, "p1", { kind = "item", item = "Nope", target = "p1" })
		t.eq(a, "unknown item")
		local _, b = BattleResolver.submit(s, "p1", { kind = "item", item = "FizzyPop", target = "p1" })
		t.eq(b, "none left")
		local _, c = BattleResolver.submit(s, "p1", { kind = "item", item = "JuiceBox", target = "e1" })
		t.eq(c, "pick an ally")
		local plain = BattleResolver.new({ dummy("p1", "party") }, { dummy("e1", "enemy") })
		local _, d = BattleResolver.submit(plain, "p1", { kind = "item", item = "JuiceBox", target = "p1" })
		t.eq(d, "unknown item", "no bag passed in")
	end)

	t.test("Rush: only on a One More with every enemy down", function()
		local function setup()
			return BattleResolver.new(
				{ dummy("p1", "party", { speed = 30 }), dummy("p2", "party", { speed = 1 }) },
				{
					dummy("e1", "enemy", {
						hp = 300,
						maxHp = 300,
						speed = 10,
						affinities = { Volt = "weak", Physical = "resist" },
					}),
					dummy(
						"e2",
						"enemy",
						{ hp = 300, maxHp = 300, speed = 5, affinities = { Volt = "weak" } }
					),
				}
			)
		end
		local s = setup()
		local _, why = BattleResolver.submit(s, "p1", { kind = "rush" })
		t.eq(why, "can't Rush now", "not in the choosing phase")
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.submit(s, "p2", { kind = "guard" })
		BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "oneMore")
		t.ok(not BattleResolver.canRush(s), "e2 is still up")
		local _, why2 = BattleResolver.submit(s, "p1", { kind = "rush" })
		t.eq(why2, "can't Rush now")

		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e2" })
		BattleResolver.resolve(s, lowRng)
		t.ok(BattleResolver.canRush(s))
		t.ok(BattleResolver.submit(s, "p1", { kind = "rush" }))
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(events[1].kind, "rush")
		t.eq(events[1].amount, 2, "both party members pile in")
		local rushHits = {}
		for _, e in events do
			if e.kind == "hit" and e.skill == "rush" then
				rushHits[e.target] = e.amount
			end
		end
		-- Even stats: 50 power each = 50 damage per member, 100 total. e1's Physical resist is ignored.
		t.eq(rushHits.e1, 100)
		t.eq(rushHits.e2, 100)
		t.eq(s.phase, "choosing", "no One More from a Rush, the round finishes")
		t.ok(not s.fighters.e1.down and not s.fighters.e2.down, "everyone scrambles back up")
	end)

	t.test("Rush can finish a fight", function()
		local s = BattleResolver.new(
			{ dummy("p1", "party", { speed = 30 }) },
			{ dummy("e1", "enemy", { hp = 80, maxHp = 80, affinities = { Volt = "weak" } }) }
		)
		BattleResolver.submit(s, "p1", { kind = "skill", skill = "zap", target = "e1" })
		BattleResolver.resolve(s, lowRng)
		t.ok(BattleResolver.submit(s, "p1", { kind = "rush" }))
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(s.phase, "won")
		t.eq(events[#events].kind, "won")
	end)
end
