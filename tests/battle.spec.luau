local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")
local Items = require("../src/shared/Data/Items")
local CombatMath = require("../src/shared/Logic/CombatMath")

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
		t.eq(p.rule, "delayTurn")
		t.eq(#p.skills, 2, "Chill and Detention at level 1")
		t.eq(p.skills[1].id, "chill")
		t.eq(p.skills[2].id, "detention")
		t.eq(p.skills[2].effect, "delayTurn")
		local later = BattleResolver.partyMember("you", "You", Echoes.Tardy, 9)
		t.eq(#later.skills, 4)
		local reverb = BattleResolver.partyMember("you", "You", Echoes.Reverb, 9)
		t.eq(#reverb.skills, 4, "Encore is in now that Reverb's rule works")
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
	-- Echo rules -------------------------------------------------------------

	local function order(events, ids)
		-- The order these fighters first show up as actors in the events.
		local seen, out = {}, {}
		for _, e in events do
			if e.actor and ids[e.actor] and not seen[e.actor] then
				seen[e.actor] = true
				table.insert(out, e.actor)
			end
		end
		return table.concat(out, ",")
	end

	local function tardy(speed)
		local p = BattleResolver.partyMember("you", "You", Echoes.Tardy, 1)
		p.speed = speed
		p.hp, p.maxHp = 999, 999 -- tough enough to outlast the dummies
		return p
	end

	local everyone = { you = true, e1 = true, e2 = true }

	t.test("Tardy: Detention sends an enemy that hasn't moved yet to the back of this round", function()
		local s = BattleResolver.new({ tardy(30) }, {
			dummy("e1", "enemy", { speed = 20, hp = 999, maxHp = 999 }),
			dummy("e2", "enemy", { speed = 10, hp = 999, maxHp = 999 }),
		})
		local spBefore = s.fighters.you.sp
		t.ok(BattleResolver.submit(s, "you", { kind = "skill", skill = "detention", target = "e1" }))
		local events = BattleResolver.resolve(s, lowRng)
		local d = find(events, "delay", "you")
		t.ok(d ~= nil, "delay event")
		t.eq(d.target, "e1")
		t.eq(d.effect, "now")
		t.eq(order(events, everyone), "you,e2,e1", "e1 went last instead of second")
		t.eq(s.fighters.e1.hp, 999, "Detention does no damage")
		t.eq(s.fighters.you.sp, spBefore - 6, "costs SP")
		t.ok(not s.fighters.e1.delayed, "nothing carries into next round")

		-- Next round is back to normal.
		BattleResolver.submit(s, "you", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(order(events, everyone), "you,e1,e2")
	end)

	t.test("Tardy: Detention on an enemy that already moved makes it go last next round", function()
		local s = BattleResolver.new({ tardy(5) }, {
			dummy("e1", "enemy", { speed = 20, hp = 999, maxHp = 999 }),
			dummy("e2", "enemy", { speed = 10, hp = 999, maxHp = 999 }),
		})
		BattleResolver.submit(s, "you", { kind = "skill", skill = "detention", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(find(events, "delay", "you").effect, "next")
		t.ok(s.fighters.e1.delayed, "marked for next round")

		BattleResolver.submit(s, "you", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(order(events, { e1 = true, e2 = true }), "e2,e1", "e1 waits behind e2")
		local lastE2, lastE1 = 0, 0
		for i, e in events do
			if e.kind == "hit" and e.actor == "e1" then
				lastE1 = i
			end
			if e.kind == "hit" and e.actor == "e2" then
				lastE2 = i
			end
		end
		t.ok(lastE1 > lastE2, "e1 hit after e2")
		t.ok(not s.fighters.e1.delayed, "only for one round")

		BattleResolver.submit(s, "you", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		t.eq(order(events, { e1 = true, e2 = true }), "e1,e2", "back to normal")
	end)

	t.test("Tardy: an enemy already last this round goes last next round instead", function()
		local s = BattleResolver.new({ tardy(30) }, {
			dummy("e1", "enemy", { speed = 20, hp = 999, maxHp = 999 }),
			dummy("e2", "enemy", { speed = 10, hp = 999, maxHp = 999 }),
		})
		BattleResolver.submit(s, "you", { kind = "skill", skill = "detention", target = "e2" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(find(events, "delay", "you").effect, "next")
		t.ok(s.fighters.e2.delayed)
	end)

	t.test("Tardy: two delayed enemies keep their usual order at the back", function()
		local s = BattleResolver.new({ tardy(5) }, {
			dummy("e1", "enemy", { speed = 20, hp = 999, maxHp = 999 }),
			dummy("e2", "enemy", { speed = 15, hp = 999, maxHp = 999 }),
		})
		s.fighters.e1.delayed = true
		s.fighters.e2.delayed = true
		BattleResolver.submit(s, "you", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(order(events, everyone), "you,e1,e2")
	end)

	local function vandalFight(enemySpeed, echo)
		local p = BattleResolver.partyMember("you", "You", echo or Echoes.Vandal, 1)
		p.speed = 10
		local s = BattleResolver.new(
			{ p },
			{ dummy("e1", "enemy", { speed = enemySpeed, hp = 999, maxHp = 999 }) }
		)
		BattleResolver.submit(s, "you", { kind = "attack", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		for _, e in events do
			if e.kind == "hit" and e.actor == "you" then
				return e
			end
		end
		error("no hit from you")
	end

	t.test("Vandal: double damage on enemies who already acted this round", function()
		local slowFoe = vandalFight(1) -- you go first, e1 hasn't acted
		local fastFoe = vandalFight(20) -- e1 goes first
		t.ok(not slowFoe.punish, "no bonus before they act")
		t.ok(fastFoe.punish, "bonus after they act")
		t.ok(math.abs(fastFoe.amount - slowFoe.amount * 2) <= 1, "about double")
	end)

	t.test("Vandal's bonus is only Vandal's", function()
		local tardyHit = vandalFight(20, Echoes.Tardy)
		local tardyFirst = vandalFight(1, Echoes.Tardy)
		t.ok(not tardyHit.punish)
		t.eq(tardyHit.amount, tardyFirst.amount)
	end)

	local function drip(speed, level)
		local p = BattleResolver.partyMember("Theo", "Theo", Echoes.Drip, level or 3)
		p.speed = speed
		p.hp, p.maxHp = 999, 999
		p.sp, p.maxSp = 999, 999
		return p
	end

	local function tough(id, speed)
		return dummy(id, "enemy", { speed = speed, hp = 9999, maxHp = 9999 })
	end

	local function hitsBy(events, actor)
		local out = {}
		for _, e in events do
			if e.kind == "hit" and e.actor == actor then
				table.insert(out, e)
			end
		end
		return out
	end

	t.test("Drip: moving before every enemy gives a Style stack, up to 3", function()
		local s = BattleResolver.new({ drip(30) }, { tough("e1", 10), tough("e2", 5) })
		t.eq(s.fighters.Theo.style, 0)
		for round = 1, 4 do
			BattleResolver.submit(s, "Theo", { kind = "attack", target = "e1" })
			local events = BattleResolver.resolve(s, lowRng)
			local st = find(events, "style", "Theo")
			if round <= 3 then
				t.ok(st ~= nil, "stack in round " .. round)
				t.eq(st.amount, round)
			else
				t.ok(st == nil, "no event once full")
			end
		end
		t.eq(s.fighters.Theo.style, BattleResolver.STYLE_MAX, "capped, and Attack doesn't spend it")
	end)

	t.test("Drip: no stack when an enemy moves first, or when guarding", function()
		local slow = BattleResolver.new({ drip(10) }, { tough("e1", 20), tough("e2", 5) })
		BattleResolver.submit(slow, "Theo", { kind = "attack", target = "e1" })
		t.ok(find(BattleResolver.resolve(slow, lowRng), "style") == nil, "e1 went first")
		t.eq(slow.fighters.Theo.style, 0)

		local guard = BattleResolver.new({ drip(30) }, { tough("e1", 10) })
		BattleResolver.submit(guard, "Theo", { kind = "guard" })
		t.ok(find(BattleResolver.resolve(guard, lowRng), "style") == nil, "guarding isn't a move")
		t.eq(guard.fighters.Theo.style, 0)
	end)

	t.test("Drip: at 3 stacks the next skill crits, knocks down, and spends the stacks", function()
		local plain = BattleResolver.new({ drip(30) }, { tough("e1", 10) })
		BattleResolver.submit(plain, "Theo", { kind = "skill", skill = "flex", target = "e1" })
		local normal = hitsBy(BattleResolver.resolve(plain, lowRng), "Theo")[1]
		t.ok(not normal.crit, "no crit without stacks")

		local s = BattleResolver.new({ drip(30) }, { tough("e1", 10) })
		s.fighters.Theo.style = BattleResolver.STYLE_MAX
		BattleResolver.submit(s, "Theo", { kind = "skill", skill = "flex", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		local h = hitsBy(events, "Theo")[1]
		t.ok(h.crit, "crit flag on the hit")
		t.ok(h.knockdown, "crit knocks down")
		t.ok(math.abs(h.amount - normal.amount * 1.5) <= 1, "about 1.5x damage")
		t.eq(s.phase, "oneMore", "fresh knockdown gives One More")
		-- Still moved before the enemy, so the spent stacks start refilling right away.
		t.eq(find(events, "style", "Theo").amount, 1)
		t.eq(s.fighters.Theo.style, 1)

		-- The One More skill is a normal hit again.
		BattleResolver.submit(s, "Theo", { kind = "skill", skill = "flex", target = "e1" })
		t.ok(not hitsBy(BattleResolver.resolve(s, lowRng), "Theo")[1].crit)
	end)

	t.test("Drip: an all-target skill crits every enemy it hits", function()
		local s = BattleResolver.new({ drip(30) }, { tough("e1", 10), tough("e2", 5) })
		s.fighters.Theo.style = BattleResolver.STYLE_MAX
		BattleResolver.submit(s, "Theo", { kind = "skill", skill = "coldfront" })
		local hits = hitsBy(BattleResolver.resolve(s, lowRng), "Theo")
		t.eq(#hits, 2)
		for _, h in hits do
			t.ok(h.crit and h.knockdown, h.target .. " crit and down")
		end
	end)

	t.test("Flow: a stack for moving before at least one enemy", function()
		local function flow(speed)
			local p = BattleResolver.partyMember("Theo", "Theo", Echoes.Flow, 3)
			p.speed = speed
			p.hp, p.maxHp = 999, 999
			return p
		end
		-- Between the two enemies: Drip gets nothing, Flow gets a stack.
		local d = BattleResolver.new({ drip(10) }, { tough("e1", 20), tough("e2", 5) })
		BattleResolver.submit(d, "Theo", { kind = "attack", target = "e1" })
		t.ok(find(BattleResolver.resolve(d, lowRng), "style") == nil, "Drip needs to beat everyone")
		local f = BattleResolver.new({ flow(10) }, { tough("e1", 20), tough("e2", 5) })
		BattleResolver.submit(f, "Theo", { kind = "attack", target = "e1" })
		t.ok(find(BattleResolver.resolve(f, lowRng), "style", "Theo") ~= nil, "Flow beat e2")
		t.eq(f.fighters.Theo.style, 1)
		-- Slower than every enemy: still nothing.
		local slow = BattleResolver.new({ flow(1) }, { tough("e1", 20), tough("e2", 5) })
		BattleResolver.submit(slow, "Theo", { kind = "attack", target = "e1" })
		t.ok(find(BattleResolver.resolve(slow, lowRng), "style") == nil, "last to move")
	end)

	t.test("Overtime: guarding builds Rest, the next skill spends it for more damage", function()
		local function priya()
			local p = BattleResolver.partyMember("Priya", "Priya", Echoes.Overtime, 3)
			p.speed = 30
			p.hp, p.maxHp = 999, 999
			p.sp, p.maxSp = 999, 999
			return p
		end
		local plain = BattleResolver.new({ priya() }, { tough("e1", 10) })
		BattleResolver.submit(plain, "Priya", { kind = "skill", skill = "clipboard", target = "e1" })
		local normal = hitsBy(BattleResolver.resolve(plain, lowRng), "Priya")[1].amount

		local s = BattleResolver.new({ priya() }, { tough("e1", 10) })
		for round = 1, 4 do
			BattleResolver.submit(s, "Priya", { kind = "guard" })
			local rest = find(BattleResolver.resolve(s, lowRng), "rest", "Priya")
			if round <= BattleResolver.REST_MAX then
				t.eq(rest.amount, round, "stack in round " .. round)
			else
				t.ok(rest == nil, "capped")
			end
		end
		t.eq(s.fighters.Priya.rest, BattleResolver.REST_MAX)
		BattleResolver.submit(s, "Priya", { kind = "attack", target = "e1" })
		BattleResolver.resolve(s, lowRng)
		t.eq(s.fighters.Priya.rest, BattleResolver.REST_MAX, "plain Attack doesn't spend Rest")
		BattleResolver.submit(s, "Priya", { kind = "skill", skill = "clipboard", target = "e1" })
		local rested = hitsBy(BattleResolver.resolve(s, lowRng), "Priya")[1].amount
		t.ok(rested > normal * 2, string.format("rested %d vs normal %d", rested, normal))
		t.eq(s.fighters.Priya.rest, 0, "spent")
		t.eq(s.fighters.Priya.restPower, nil, "boost doesn't linger")
	end)

	t.test("Day Off: guarding also heals a tenth of max HP, and it knows Recess", function()
		local function healsBy(events, actor)
			local out = {}
			for _, e in events do
				if e.kind == "heal" and e.actor == actor then
					table.insert(out, e)
				end
			end
			return out
		end
		local p = BattleResolver.partyMember("Priya", "Priya", Echoes.DayOff, 3)
		p.speed = 30
		p.hp, p.maxHp = 100, 200
		local s = BattleResolver.new({ p }, { tough("e1", 10) })
		BattleResolver.submit(s, "Priya", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.ok(find(events, "rest", "Priya") ~= nil, "still builds Rest")
		t.eq(healsBy(events, "Priya")[1].amount, 20)
		local knows = false
		for _, skill in s.fighters.Priya.skills do
			knows = knows or skill.id == "recess"
		end
		t.ok(knows, "knows Recess")
		-- Overtime doesn't heal.
		local o = BattleResolver.partyMember("Priya", "Priya", Echoes.Overtime, 3)
		o.speed = 30
		o.hp, o.maxHp = 100, 200
		local s2 = BattleResolver.new({ o }, { tough("e1", 10) })
		BattleResolver.submit(s2, "Priya", { kind = "guard" })
		t.eq(#healsBy(BattleResolver.resolve(s2, lowRng), "Priya"), 0)
	end)

	t.test("Rest is only Overtime's", function()
		local s = BattleResolver.new({ drip(30) }, { tough("e1", 10) })
		BattleResolver.submit(s, "Theo", { kind = "guard" })
		t.ok(find(BattleResolver.resolve(s, lowRng), "rest") == nil)
	end)

	t.test("Style is only Drip's", function()
		local p = BattleResolver.partyMember("you", "You", Echoes.Vandal, 1)
		p.speed = 30
		local s = BattleResolver.new({ p }, { tough("e1", 10) })
		BattleResolver.submit(s, "you", { kind = "attack", target = "e1" })
		t.ok(find(BattleResolver.resolve(s, lowRng), "style") == nil)
	end)

	local function reverb(speed)
		local p = BattleResolver.partyMember("you", "You", Echoes.Reverb, 1)
		p.speed = speed
		p.hp, p.maxHp = 999, 999
		return p
	end

	t.test("Reverb: Encore with nothing to repeat fizzles and gives the SP back", function()
		local s = BattleResolver.new({ reverb(30) }, { tough("e1", 10) })
		local sp = s.fighters.you.sp
		t.ok(BattleResolver.submit(s, "you", { kind = "skill", skill = "encore", target = "e1" }))
		local events = BattleResolver.resolve(s, lowRng)
		local e = find(events, "encore", "you")
		t.ok(e ~= nil, "encore event")
		t.eq(e.effect, "fizzle")
		t.eq(#hitsBy(events, "you"), 0)
		t.eq(s.fighters.you.sp, sp, "refunded")
	end)

	t.test("Reverb: Encore throws an enemy's last skill back at half power", function()
		local s = BattleResolver.new({ reverb(1) }, { tough("e1", 20), tough("e2", 15) })
		local sp = s.fighters.you.sp
		BattleResolver.submit(s, "you", { kind = "skill", skill = "encore", target = "e2" })
		local events = BattleResolver.resolve(s, lowRng) -- both enemies use Zap (power 40) first
		local e = find(events, "encore", "you")
		t.eq(e.effect, nil)
		t.eq(e.skillName, "Zap")
		local h = hitsBy(events, "you")
		t.eq(#h, 1)
		t.eq(h[1].target, "e2", "aimed where Reverb picked")
		local expected =
			CombatMath.computeHit(s.fighters.you, s.fighters.e2, { power = 20, element = "Volt" })
		t.eq(h[1].amount, expected.damage, "half of Zap's power")
		t.eq(s.fighters.you.sp, sp - 10, "costs 10 SP")
	end)

	t.test("Reverb: repeating an all-target skill hits every enemy", function()
		local waver = dummy("e1", "enemy", { speed = 20, hp = 9999, maxHp = 9999 })
		waver.skills = { { id = "wave", name = "Wave", element = "Volt", power = 20, target = "all" } }
		local s = BattleResolver.new({ reverb(1) }, { waver, tough("e2", 15) })
		s.fighters.e2.skills = waver.skills
		BattleResolver.submit(s, "you", { kind = "skill", skill = "encore", target = "e1" })
		t.eq(#hitsBy(BattleResolver.resolve(s, lowRng), "you"), 2)
	end)

	t.test("Reverb: repeating a heal patches up the most hurt ally; plain Attack isn't repeatable", function()
		local medic = dummy("b", "party", { speed = 30, hp = 90, maxHp = 100 })
		local you = reverb(20)
		you.hp, you.maxHp = 40, 110
		local s = BattleResolver.new({ medic, you }, { tough("e1", 1) })
		BattleResolver.submit(s, "b", { kind = "skill", skill = "mend", target = "b" })
		BattleResolver.submit(s, "you", { kind = "skill", skill = "encore", target = "e1" })
		local events = BattleResolver.resolve(s, lowRng)
		local heal
		for _, e in events do
			if e.kind == "heal" and e.actor == "you" then
				heal = e
			end
		end
		t.ok(heal ~= nil, "Encore healed")
		t.eq(heal.target, "you", "you were the most hurt")
		t.eq(heal.amount, 15, "half of Mend's 30")

		local s2 = BattleResolver.new({ dummy("b", "party", { speed = 30 }), reverb(20) }, { tough("e1", 1) })
		BattleResolver.submit(s2, "b", { kind = "attack", target = "e1" })
		BattleResolver.submit(s2, "you", { kind = "skill", skill = "encore", target = "e1" })
		t.eq(find(BattleResolver.resolve(s2, lowRng), "encore", "you").effect, "fizzle")
	end)

	local function bookmark(speed)
		local p = BattleResolver.partyMember("you", "You", Echoes.Bookmark, 1)
		p.speed = speed
		return p
	end

	local function rewindOf(events, target)
		for _, e in events do
			if e.kind == "rewind" and e.target == target then
				return e
			end
		end
		return nil
	end

	t.test("Bookmark: Dog-ear marks HP, and damage taken after it is undone at round end", function()
		local s = BattleResolver.new({ bookmark(30) }, { tough("e1", 10) })
		s.fighters.you.hp = 100
		local sp = s.fighters.you.sp
		t.ok(BattleResolver.submit(s, "you", { kind = "skill", skill = "dogear", target = "you" }))
		local events = BattleResolver.resolve(s, lowRng)
		local mark = find(events, "mark", "you")
		t.ok(mark ~= nil)
		t.eq(mark.amount, 100)
		local hurt = find(events, "hit", "e1")
		t.ok(hurt ~= nil and hurt.target == "you", "e1 hit you after the mark")
		local r = rewindOf(events, "you")
		t.ok(r ~= nil, "rewind event")
		t.eq(r.amount, hurt.amount)
		t.eq(r.actor, "you")
		t.eq(s.fighters.you.hp, 100, "back to the mark")
		t.eq(s.fighters.you.sp, sp - 8)
		t.eq(s.fighters.you.bookmarkHp, nil, "mark is used up")

		-- Next round there's no mark, so damage sticks.
		BattleResolver.submit(s, "you", { kind = "guard" })
		events = BattleResolver.resolve(s, lowRng)
		t.ok(rewindOf(events, "you") == nil)
		t.ok(s.fighters.you.hp < 100)
	end)

	t.test("Bookmark: marking after the hit saves nothing, and it never rewinds downward", function()
		local late = BattleResolver.new({ bookmark(1) }, { tough("e1", 10) })
		BattleResolver.submit(late, "you", { kind = "skill", skill = "dogear", target = "you" })
		local hpAfterHit
		local events = BattleResolver.resolve(late, lowRng)
		hpAfterHit = late.fighters.you.hp
		t.ok(rewindOf(events, "you") == nil)
		t.eq(find(events, "mark", "you").amount, hpAfterHit)

		-- A medic heals you above the mark: you keep the extra HP.
		local medic = dummy("b", "party", { speed = 5, hp = 999, maxHp = 999 })
		local you = bookmark(30)
		you.hp = 50
		local s = BattleResolver.new({ medic, you }, { tough("e1", 10) })
		BattleResolver.submit(s, "you", { kind = "skill", skill = "dogear", target = "you" })
		BattleResolver.submit(s, "b", { kind = "skill", skill = "mend", target = "you" })
		events = BattleResolver.resolve(s, lowRng)
		t.ok(rewindOf(events, "you") == nil)
		t.eq(s.fighters.you.hp, 80)
	end)

	t.test("Bookmark: a marked ally who gets knocked out comes back at the marked HP", function()
		local buddy = dummy("b", "party", { speed = 5, hp = 40, maxHp = 100, defense = 1 })
		local brute = dummy("e1", "enemy", { speed = 20, hp = 9999, maxHp = 9999, attack = 999 })
		local s = BattleResolver.new({ buddy, bookmark(30) }, { brute })
		BattleResolver.submit(s, "you", { kind = "skill", skill = "dogear", target = "b" })
		BattleResolver.submit(s, "b", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng)
		t.ok(find(events, "defeated") ~= nil, "b went down")
		local r = rewindOf(events, "b")
		t.ok(r ~= nil)
		t.eq(r.amount, 40)
		t.eq(s.fighters.b.hp, 40)
		t.eq(s.phase, "choosing")
		t.eq(#BattleResolver.livingParty(s), 2)
	end)

	local function juno(speed)
		local p = BattleResolver.partyMember("Juno", "Juno", Echoes.Mixtape, 1)
		p.speed = speed
		p.hp, p.maxHp = 100, 300
		return p
	end

	local function healsBy(events, actor)
		local out = {}
		for _, e in events do
			if e.kind == "heal" and e.actor == actor then
				table.insert(out, e)
			end
		end
		return out
	end

	t.test("Mixtape: BPM with nothing recorded fizzles and gives the SP back", function()
		-- A party skill doesn't count: Mixtape only records enemies.
		local s = BattleResolver.new({ dummy("b", "party", { speed = 40 }), juno(30) }, { tough("e1", 10) })
		local sp = s.fighters.Juno.sp
		BattleResolver.submit(s, "b", { kind = "skill", skill = "zap", target = "e1" })
		t.ok(BattleResolver.submit(s, "Juno", { kind = "skill", skill = "bpm", target = "Juno" }))
		local events = BattleResolver.resolve(s, lowRng)
		t.eq(find(events, "remix", "Juno").effect, "fizzle")
		t.eq(#healsBy(events, "Juno"), 0)
		t.eq(s.fighters.Juno.sp, sp)
	end)

	t.test("Mixtape: BPM turns the last enemy hit into that much healing", function()
		local s = BattleResolver.new({ juno(1) }, { tough("e1", 20) })
		local sp = s.fighters.Juno.sp
		BattleResolver.submit(s, "Juno", { kind = "skill", skill = "bpm", target = "Juno" })
		local events = BattleResolver.resolve(s, lowRng)
		local h = find(events, "hit", "e1")
		local r = find(events, "remix", "Juno")
		t.eq(r.effect, nil)
		t.eq(r.skillName, "Zap")
		local heals = healsBy(events, "Juno")
		t.eq(#heals, 1)
		t.eq(heals[1].amount, h.amount, "same size as the hit")
		t.eq(s.fighters.Juno.hp, 100, "undid it")
		t.eq(s.fighters.Juno.sp, sp - 6)
		t.eq(s.lastEnemyHit.amount, h.amount)
	end)

	t.test("Side B: BPM heals 1.5x the recording and costs 4 SP", function()
		local p = BattleResolver.partyMember("Juno", "Juno", Echoes.SideB, 1)
		p.speed = 1
		p.hp, p.maxHp = 100, 300
		local s = BattleResolver.new({ p }, { tough("e1", 20) })
		local sp = s.fighters.Juno.sp
		BattleResolver.submit(s, "Juno", { kind = "skill", skill = "bpm", target = "Juno" })
		local events = BattleResolver.resolve(s, lowRng)
		local h = find(events, "hit", "e1")
		local heals = healsBy(events, "Juno")
		t.eq(heals[1].amount, math.floor(h.amount * 1.5 + 0.5))
		t.eq(s.fighters.Juno.sp, sp - 4)
		local names = {}
		for _, skill in s.fighters.Juno.skills do
			names[skill.id] = true
		end
		t.ok(names.longwayhome, "knows Long Way Home")
	end)

	t.test("Mixtape: a recorded all-target hit heals the whole party", function()
		local waver = dummy("e1", "enemy", { speed = 20, hp = 9999, maxHp = 9999 })
		waver.skills = { { id = "wave", name = "Wave", element = "Volt", power = 20, target = "all" } }
		local buddy = dummy("b", "party", { speed = 5, hp = 50, maxHp = 300 })
		local s = BattleResolver.new({ buddy, juno(1) }, { waver })
		BattleResolver.submit(s, "b", { kind = "guard" })
		BattleResolver.submit(s, "Juno", { kind = "skill", skill = "bpm", target = "Juno" })
		local events = BattleResolver.resolve(s, lowRng)
		local heals = healsBy(events, "Juno")
		t.eq(#heals, 2, "both healed")
		t.eq(heals[1].amount, s.lastEnemyHit.amount)
		t.eq(heals[2].amount, s.lastEnemyHit.amount)
		t.eq(s.lastEnemyHit.target, "all")
	end)

	t.test("guarding gives a little SP back, never past the max", function()
		local s = BattleResolver.new(
			{ dummy("a", "party", { sp = 5 }), dummy("b", "party", { sp = 19 }), dummy("c", "party") },
			{ dummy("e1", "enemy") },
			{},
			{}
		)
		BattleResolver.submit(s, "a", { kind = "guard" })
		BattleResolver.submit(s, "b", { kind = "guard" })
		local events = BattleResolver.resolve(s, lowRng) -- c ran out of time, so it guards too
		t.eq(s.fighters.a.sp, 5 + BattleResolver.GUARD_SP)
		t.eq(s.fighters.b.sp, 20, "capped")
		t.eq(find(events, "guardSp", "a").amount, BattleResolver.GUARD_SP)
		t.eq(find(events, "guardSp", "b").amount, 1)
		t.eq(find(events, "guardSp", "c"), nil, "already full, nothing to show")
	end)

	t.test("previewOrder: fastest first, delayed at the back, Snooze last, the fallen left out", function()
		local s = BattleResolver.new({
			dummy("slow", "party", { speed = 5 }),
			dummy("fast", "party", { speed = 30 }),
			dummy("sleepy", "party", { speed = 50, rule = "snooze" }),
		}, {
			dummy("e1", "enemy", { speed = 20 }),
			dummy("late", "enemy", { speed = 40, delayed = true }),
			dummy("gone", "enemy", { speed = 99, hp = 0 }),
		})
		t.eq(table.concat(BattleResolver.previewOrder(s), ","), "fast,e1,slow,late,sleepy")
	end)

	t.test("Collectors are marked rare for the battle screen", function()
		t.eq(BattleResolver.enemy("c", Enemies.CollectorW1).rare, true)
		t.eq(BattleResolver.enemy("p", Enemies.PartyPopper).rare, false)
	end)
end
