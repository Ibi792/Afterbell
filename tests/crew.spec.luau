local Crew = require("../src/shared/Logic/Crew")
local BattleSeats = require("../src/shared/Logic/BattleSeats")
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Underside = require("../src/shared/Logic/Underside")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")
local FloorPieces = require("../src/shared/Data/FloorPieces")

local function seeded(seed)
	local s = seed
	return function(min, max)
		s = (s * 48271) % 2147483647
		return min + s % (max - min + 1)
	end
end

return function(t)
	t.test("invite, accept: the inviter hosts a crew of 2", function()
		local s = Crew.new()
		t.ok(Crew.invite(s, 1, 2, 0))
		t.eq(Crew.pendingFor(s, 2, 5).from, 1)
		t.ok(Crew.accept(s, 2, 5))
		local crew = Crew.get(s, 1)
		t.ok(crew ~= nil and crew == Crew.get(s, 2), "same crew")
		t.eq(crew.host, 1)
		t.eq(#crew.members, 2)
		t.eq(Crew.others(s, 1)[1], 2)
		t.eq(Crew.others(s, 2)[1], 1)
		t.eq(Crew.pendingFor(s, 2, 5), nil, "invite used up")
	end)

	t.test("invites that can't work are refused", function()
		local s = Crew.new()
		local ok, why = Crew.invite(s, 1, 1, 0)
		t.ok(not ok)
		t.eq(why, "self")
		Crew.invite(s, 1, 2, 0)
		Crew.accept(s, 2, 0)
		ok, why = Crew.invite(s, 3, 2, 0)
		t.eq(why, "taken", "already crewed up")
		ok, why = Crew.invite(s, 1, 3, 0)
		t.eq(why, "full", "a crew of 2 is full")
		t.ok(Crew.invite(s, 4, 5, 0))
		ok, why = Crew.invite(s, 6, 5, 1)
		t.eq(why, "busy", "someone else's invite is waiting")
		t.ok(Crew.invite(s, 4, 5, 2), "re-inviting the same person is fine")
	end)

	t.test("invites run out", function()
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		local ok, why = Crew.accept(s, 2, Crew.INVITE_SECONDS + 1)
		t.ok(not ok)
		t.eq(why, "expired")
		t.eq(Crew.get(s, 1), nil)
		t.ok(Crew.invite(s, 3, 2, Crew.INVITE_SECONDS + 2), "an old invite doesn't block new ones")
	end)

	t.test("no thanks clears the invite and says who sent it", function()
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		t.eq(Crew.decline(s, 2), 1)
		t.eq(Crew.pendingFor(s, 2, 0), nil)
		t.eq(Crew.decline(s, 2), nil)
	end)

	t.test("two players inviting each other just team up", function()
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		local ok, why = Crew.invite(s, 2, 1, 1)
		t.ok(ok)
		t.eq(why, "joined")
		t.eq(Crew.get(s, 1).host, 1, "whoever asked first hosts")
		t.eq(#Crew.get(s, 2).members, 2)
		t.eq(Crew.pendingFor(s, 1, 1), nil, "no leftover invite")
		t.eq(Crew.pendingFor(s, 2, 1), nil)
		-- An invite that ran out doesn't count as a yes.
		s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		ok, why = Crew.invite(s, 2, 1, Crew.INVITE_SECONDS + 1)
		t.ok(ok)
		t.eq(why, nil)
		t.eq(Crew.get(s, 1), nil)
	end)

	t.test("joining a crew clears invites that can't work any more", function()
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		Crew.invite(s, 1, 3, 0) -- 1 also asked 3
		Crew.invite(s, 4, 1, 0) -- and 4 asked 1
		Crew.invite(s, 5, 6, 0) -- nothing to do with them
		local ok, _, dropped = Crew.accept(s, 2, 1)
		t.ok(ok)
		t.eq(#dropped, 1)
		t.eq(dropped[1], 3, "3 gets told the crew filled up")
		t.eq(Crew.pendingFor(s, 3, 1), nil)
		t.eq(Crew.pendingFor(s, 1, 1), nil)
		t.eq(Crew.pendingFor(s, 6, 1).from, 5, "other invites stay")
	end)

	t.test("leaving breaks up a crew of 2 and drops invites", function()
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		Crew.accept(s, 2, 0)
		Crew.invite(s, 1, 3, 0) -- refused (full), so make a pending invite from 2's side instead
		local changed = Crew.leave(s, 2)
		t.eq(#changed, 2, "both need a fresh HUD")
		t.eq(Crew.get(s, 1), nil)
		t.eq(Crew.get(s, 2), nil)
		t.eq(#Crew.others(s, 1), 0)
		Crew.invite(s, 1, 4, 0)
		Crew.leave(s, 1)
		t.eq(Crew.pendingFor(s, 4, 0), nil, "an invite from someone who left is gone")
		t.eq(#Crew.leave(s, 9), 0, "leaving with no crew changes nothing")
	end)

	t.test("a bigger crew gets a new host when the host leaves", function()
		local old = Crew.MAX_SIZE
		Crew.MAX_SIZE = 3
		local s = Crew.new()
		Crew.invite(s, 1, 2, 0)
		Crew.accept(s, 2, 0)
		Crew.invite(s, 1, 3, 0)
		Crew.accept(s, 3, 0)
		Crew.leave(s, 1)
		local crew = Crew.get(s, 2)
		t.ok(crew ~= nil)
		t.eq(crew.host, 2)
		t.eq(#crew.members, 2)
		Crew.MAX_SIZE = old
	end)

	t.test("battle seats: each player picks for their own fighter, the host for classmates", function()
		local seats = BattleSeats.new()
		local host = BattleSeats.addPlayer(seats, 111)
		local guest = BattleSeats.addPlayer(seats, 222)
		BattleSeats.addHelper(seats, "Juno", 111)
		t.eq(host, "p111")
		t.eq(guest, "p222")
		t.ok(BattleSeats.controls(seats, 111, "p111"))
		t.ok(BattleSeats.controls(seats, 111, "Juno"))
		t.ok(not BattleSeats.controls(seats, 222, "p111"), "can't pick for the host")
		t.ok(not BattleSeats.controls(seats, 222, "Juno"))
		local waiting = { "p111", "p222", "Juno" }
		t.eq(table.concat(BattleSeats.waitingFor(seats, 111, waiting), ","), "p111,Juno")
		t.eq(table.concat(BattleSeats.waitingFor(seats, 222, waiting), ","), "p222")
		t.eq(#BattleSeats.unowned(seats, waiting), 0)
		BattleSeats.release(seats, 222)
		t.eq(table.concat(BattleSeats.unowned(seats, waiting), ","), "p222", "left the game: guards")
		t.ok(not pcall(BattleSeats.addPlayer, seats, 111), "no double seats")
	end)

	t.test("co-op: a 2-player fight with a classmate resolves, each player picking only their own", function()
		for seed = 1, 20 do
			local seats = BattleSeats.new()
			local host = BattleSeats.addPlayer(seats, 111)
			local guest = BattleSeats.addPlayer(seats, 222)
			BattleSeats.addHelper(seats, "Juno", 111)
			local s = BattleResolver.new({
				BattleResolver.partyMember(host, "Host", Echoes.Vandal, 1),
				BattleResolver.partyMember(guest, "Guest", Echoes.Tardy, 1),
				BattleResolver.partyMember("Juno", "Juno", Echoes.Mixtape, 1),
			}, {
				BattleResolver.enemy("e1", Enemies.PartyPopper),
				BattleResolver.enemy("e2", Enemies.PunchBowl),
				BattleResolver.enemy("e3", Enemies.SkipTrack),
			})
			local rng = seeded(seed)
			local acted = {}
			local rounds = 0
			while s.phase ~= "won" and s.phase ~= "lost" do
				rounds += 1
				t.ok(rounds < 60, "fight never ended")
				-- Each player only sees and picks for their own fighters, like the server sends them.
				for _, user in { 222, 111 } do
					for _, id in BattleSeats.waitingFor(seats, user, BattleResolver.waitingOn(s)) do
						t.ok(BattleSeats.controls(seats, user, id))
						local enemies = BattleResolver.livingEnemies(s)
						t.ok(BattleResolver.submit(s, id, { kind = "attack", target = enemies[#enemies] }))
					end
				end
				t.ok(BattleResolver.ready(s), "everyone picked, so the round can go")
				for _, e in BattleResolver.resolve(s, rng) do
					if e.kind == "hit" then
						acted[e.actor] = true
					end
				end
			end
			t.eq(s.phase, "won", "seed " .. seed)
			t.ok(acted[host] and acted[guest] and acted.Juno, "all three got their hits in")
		end
	end)

	t.test("co-op: a player who leaves mid-fight just guards and the fight carries on", function()
		local seats = BattleSeats.new()
		local host = BattleSeats.addPlayer(seats, 111)
		local guest = BattleSeats.addPlayer(seats, 222)
		local s = BattleResolver.new({
			BattleResolver.partyMember(host, "Host", Echoes.Vandal, 1),
			BattleResolver.partyMember(guest, "Guest", Echoes.Tardy, 1),
		}, { BattleResolver.enemy("e1", Enemies.Wallflower) })
		BattleSeats.release(seats, 222)
		local waiting = BattleResolver.waitingOn(s)
		for _, id in BattleSeats.unowned(seats, waiting) do
			BattleResolver.submit(s, id, { kind = "guard" }) -- what CombatService does for them
		end
		BattleResolver.submit(s, host, { kind = "attack", target = "e1" })
		t.ok(BattleResolver.ready(s))
		local events = BattleResolver.resolve(s, seeded(3))
		local guarded = false
		for _, e in events do
			if e.kind == "guard" and e.actor == guest then
				guarded = true
			end
		end
		t.ok(guarded)
	end)

	t.test("co-op runs size the groups for the whole crew", function()
		local solo = Underside.new(21, 1, Enemies, FloorPieces.World1, 1)
		local duo = Underside.new(21, 1, Enemies, FloorPieces.World1, 2)
		local most = 0
		for _, g in Underside.livingGroups(duo) do
			most = math.max(most, #g.enemies)
		end
		for _, g in Underside.livingGroups(solo) do
			t.eq(#g.enemies, 1)
		end
		t.ok(most <= 2)
		t.eq(duo.partySize, 2)
	end)
end
