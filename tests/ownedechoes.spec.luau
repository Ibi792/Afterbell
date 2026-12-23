local OwnedEchoes = require("../src/shared/Logic/OwnedEchoes")
local EchoJoin = require("../src/shared/Logic/EchoJoin")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")
local EchoPick = require("../src/shared/Logic/EchoPick")

-- An rng that returns these numbers in order (clamped to the asked range).
local function scripted(values)
	local i = 0
	return function(min, max)
		i += 1
		return math.clamp(values[i] or min, min, max)
	end
end

return function(t)
	t.test("every world 1 and 2 enemy has exactly one Echo you can win", function()
		local count = 0
		for id, def in Enemies do
			if (def.world == 1 or def.world == 2) and not def.rare then
				local found = 0
				for _, echo in Echoes do
					if echo.joinsFrom == id then
						found += 1
					end
				end
				t.eq(found, 1, id)
				count += 1
			end
		end
		t.eq(count, 12)
	end)

	t.test("won Echoes point at real enemies, have no owner, and stay off the pick screen", function()
		for id, echo in Echoes do
			if echo.joinsFrom ~= nil then
				t.ok(Enemies[echo.joinsFrom] ~= nil, id .. " joinsFrom is a real enemy")
				t.eq(echo.owner, nil, id .. " has no classmate owner")
				t.ok(not EchoPick.isPickable(Echoes, id), id .. " is not a day 1 pick")
				t.ok(#echo.ruleText <= 100, id .. " rule text fits a card")
			end
		end
		t.eq(#EchoPick.choices(Echoes), 4)
	end)

	t.test("a new collection holds just the starter", function()
		local s = OwnedEchoes.new("Reverb")
		t.eq(s.active, "Reverb")
		t.eq(OwnedEchoes.count(s), 1)
		t.eq(OwnedEchoes.activeLevel(s).level, 1)
	end)

	t.test("won Echoes join at their enemy's level, once", function()
		local s = OwnedEchoes.new("Tardy")
		local s2, ok = OwnedEchoes.add(s, Echoes, "Refill", 3)
		t.ok(ok)
		t.eq(OwnedEchoes.count(s), 1, "old state untouched")
		t.eq(OwnedEchoes.count(s2), 2)
		t.eq(OwnedEchoes.levelOf(s2, "Refill").level, 3)
		t.eq(s2.active, "Tardy", "joining doesn't swap")
		local _, again = OwnedEchoes.add(s2, Echoes, "Refill", 3)
		t.ok(not again, "no duplicates")
		local _, fake = OwnedEchoes.add(s2, Echoes, "Nope", 1)
		t.ok(not fake, "unknown ids are refused")
	end)

	t.test("you can only swap to an Echo you own", function()
		local s = OwnedEchoes.add(OwnedEchoes.new("Vandal"), Echoes, "Wisp", 2)
		local s2, ok = OwnedEchoes.setActive(s, "Wisp")
		t.ok(ok)
		t.eq(s2.active, "Wisp")
		local s3, bad = OwnedEchoes.setActive(s2, "Fanfare")
		t.ok(not bad)
		t.eq(s3.active, "Wisp")
		local _, junk = OwnedEchoes.setActive(s2, 7)
		t.ok(not junk)
	end)

	t.test("the Echo in use gets full XP, the others get half", function()
		local s = OwnedEchoes.add(OwnedEchoes.new("Reverb"), Echoes, "Shuffle", 1)
		local s2, gains = OwnedEchoes.addXp(s, 35)
		t.eq(OwnedEchoes.levelOf(s2, "Reverb").level, 2, "35 XP levels the active one")
		t.eq(OwnedEchoes.levelOf(s2, "Reverb").xp, 5)
		t.eq(OwnedEchoes.levelOf(s2, "Shuffle").level, 1)
		t.eq(OwnedEchoes.levelOf(s2, "Shuffle").xp, 17, "half, rounded down")
		t.eq(gains.Reverb.to, 2)
		t.eq(gains.Shuffle.xp, 17)
		t.eq(OwnedEchoes.levelOf(s, "Reverb").xp, 0, "old state untouched")
	end)

	t.test("old saves without the section start from the pick and the old level", function()
		local s = OwnedEchoes.fromSave(nil, Echoes, "Bookmark", { level = 4, xp = 12 })
		t.eq(s.active, "Bookmark")
		t.eq(OwnedEchoes.count(s), 1)
		t.eq(OwnedEchoes.activeLevel(s).level, 4)
		t.eq(OwnedEchoes.activeLevel(s).xp, 12)
		t.eq(OwnedEchoes.fromSave(nil, Echoes, nil, nil), nil, "no pick yet = no collection")
	end)

	t.test("saves round trip and junk is cleaned", function()
		local s = OwnedEchoes.add(OwnedEchoes.new("Reverb"), Echoes, "Laurel", 2)
		s = OwnedEchoes.setActive(s, "Laurel")
		local back = OwnedEchoes.fromSave(OwnedEchoes.toSave(s), Echoes, "Reverb", nil)
		t.eq(back.active, "Laurel")
		t.eq(table.concat(back.order, ","), "Reverb,Laurel")
		t.eq(OwnedEchoes.levelOf(back, "Laurel").level, 2)

		local junk = OwnedEchoes.fromSave({
			active = "Mixtape",
			order = { "Reverb", "Mixtape", "Tardy", "Nope", 5, "Wisp", "Wisp" },
			levels = { Wisp = { level = 99, xp = -3 }, Reverb = "x" },
		}, Echoes, "Reverb", nil)
		t.eq(table.concat(junk.order, ","), "Reverb,Wisp", "only won Echoes, no repeats")
		t.eq(junk.active, "Reverb", "can't be using an Echo you don't own")
		t.eq(OwnedEchoes.levelOf(junk, "Wisp").level, 30, "level clamped to the cap")
		t.eq(OwnedEchoes.levelOf(junk, "Reverb").level, 1)
	end)

	t.test("roughly 1 in 4 wins gets an ask", function()
		local none = function()
			return false
		end
		t.eq(
			EchoJoin.roll({ "PartyPopper" }, none, false, Echoes, Enemies, scripted({ 26 })),
			nil,
			"26 misses"
		)
		local ask = EchoJoin.roll({ "PartyPopper" }, none, false, Echoes, Enemies, scripted({ 25, 1 }))
		t.eq(ask.echo, "Fanfare", "25 hits")
		t.eq(ask.level, Enemies.PartyPopper.level)

		local hits = 0
		local seed = 1
		local function lcg(min, max)
			seed = (seed * 1103515245 + 12345) % 2147483648
			return min + seed % (max - min + 1)
		end
		for _ = 1, 4000 do
			if EchoJoin.roll({ "Wallflower" }, none, false, Echoes, Enemies, lcg) then
				hits += 1
			end
		end
		t.ok(hits > 850 and hits < 1150, "about a quarter, got " .. hits)
	end)

	t.test("picks one of the defeated enemies and skips Echoes you have", function()
		local owns = function(id)
			return id == "Shuffle"
		end
		local ask = EchoJoin.roll(
			{ "SkipTrack", "GhostGuest", "GhostGuest" },
			owns,
			false,
			Echoes,
			Enemies,
			scripted({ 1, 2 })
		)
		t.eq(ask.echo, "Wisp", "Skip Track's Shuffle is owned, so only Ghost Guest is left")
		local all = function()
			return true
		end
		t.eq(EchoJoin.roll({ "SkipTrack" }, all, false, Echoes, Enemies, scripted({ 1, 1 })), nil)
		t.eq(
			EchoJoin.roll({ "Mystery" }, function()
				return false
			end, false, Echoes, Enemies, scripted({ 1, 1 })),
			nil,
			"unknown enemies give nothing"
		)
	end)

	t.test("the boss always asks on the first clear, then rolls like anyone", function()
		local none = function()
			return false
		end
		local ask = EchoJoin.roll({ "LonelyJukebox" }, none, true, Echoes, Enemies, scripted({ 100 }))
		t.eq(ask.echo, "Singalong")
		t.eq(ask.level, Enemies.LonelyJukebox.level)
		t.eq(EchoJoin.roll({ "LonelyJukebox" }, none, false, Echoes, Enemies, scripted({ 100 })), nil)
		local owned = function(id)
			return id == "Singalong"
		end
		t.eq(
			EchoJoin.roll({ "LonelyJukebox" }, owned, true, Echoes, Enemies, scripted({ 1, 1 })),
			nil,
			"already have it"
		)
	end)

	t.test("first boss clear is tracked per world and saved", function()
		local s = OwnedEchoes.new("Tardy")
		t.ok(not OwnedEchoes.hasClearedBoss(s, 1))
		local s2, first = OwnedEchoes.recordWin(s, { "PartyPopper", "Wallflower" }, Enemies)
		t.ok(not first, "normal fights aren't boss clears")
		t.ok(not OwnedEchoes.hasClearedBoss(s2, 1))
		local s3, first2 = OwnedEchoes.recordWin(s2, { "LonelyJukebox" }, Enemies)
		t.ok(first2, "first boss win")
		t.ok(OwnedEchoes.hasClearedBoss(s3, 1))
		t.ok(not OwnedEchoes.hasClearedBoss(s3, 2), "other worlds untouched")
		t.ok(not OwnedEchoes.hasClearedBoss(s2, 1), "old state untouched")
		local _, first3 = OwnedEchoes.recordWin(s3, { "LonelyJukebox" }, Enemies)
		t.ok(not first3, "second win isn't first")
		local _, unknown = OwnedEchoes.recordWin(s, { "Nope" }, Enemies)
		t.ok(not unknown, "unknown ids are ignored")

		local back = OwnedEchoes.fromSave(OwnedEchoes.toSave(s3), Echoes, "Tardy") :: any
		t.ok(OwnedEchoes.hasClearedBoss(back, 1), "survives a save")
		local junk = OwnedEchoes.fromSave(
			{ bossClears = { [1] = true, ["2"] = "yes", ["3"] = true } },
			Echoes,
			"Tardy"
		) :: any
		t.ok(not OwnedEchoes.hasClearedBoss(junk, 1), "number keys dropped")
		t.ok(not OwnedEchoes.hasClearedBoss(junk, 2), "non-true dropped")
		t.ok(OwnedEchoes.hasClearedBoss(junk, 3))
	end)

	t.test("a saved collection keeps its levels over the old single level", function()
		local s = OwnedEchoes.add(OwnedEchoes.new("Reverb"), Echoes, "Wisp", 3)
		s = OwnedEchoes.addXp(s, 35)
		s = OwnedEchoes.setActive(s, "Wisp")
		local back =
			OwnedEchoes.fromSave(OwnedEchoes.toSave(s), Echoes, "Reverb", { level = 9, xp = 0 }) :: any
		t.eq(OwnedEchoes.levelOf(back, "Reverb").level, 2, "section wins over the old level field")
		t.eq(back.active, "Wisp")
		t.eq(OwnedEchoes.count(back), 2)
	end)
end
