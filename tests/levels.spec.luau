local Levels = require("../src/shared/Logic/Levels")
local Enemies = require("../src/shared/Data/Enemies")
local Echoes = require("../src/shared/Data/Echoes")

return function(t)
	t.test("new players start at level 1 with no XP", function()
		local s = Levels.new()
		t.eq(s.level, 1)
		t.eq(s.xp, 0)
	end)

	t.test("the curve climbs and stops at the cap", function()
		t.eq(Levels.xpToNext(1), 30)
		t.eq(Levels.xpToNext(2), 55)
		for level = 1, Levels.CAP - 2 do
			t.ok(Levels.xpToNext(level + 1) > Levels.xpToNext(level), "climbs at " .. level)
		end
		t.eq(Levels.xpToNext(Levels.CAP), 0)
	end)

	t.test("XP below the next level just adds up", function()
		local s, gain = Levels.add(Levels.new(), 20)
		t.eq(s.level, 1)
		t.eq(s.xp, 20)
		t.eq(gain.xp, 20)
		t.eq(gain.from, 1)
		t.eq(gain.to, 1)
	end)

	t.test("hitting the mark levels up and carries the rest over", function()
		local s, gain = Levels.add({ level = 1, xp = 25 }, 10)
		t.eq(s.level, 2)
		t.eq(s.xp, 5)
		t.eq(gain.to, 2)
	end)

	t.test("one big win can give several levels", function()
		local s, gain = Levels.add(Levels.new(), 30 + 55 + 80 + 3) -- level 4 with 3 extra
		t.eq(s.level, 4)
		t.eq(s.xp, 3)
		t.eq(gain.from, 1)
		t.eq(gain.to, 4)
	end)

	t.test("nothing goes past the cap", function()
		local s = Levels.add(Levels.new(), 10 ^ 7)
		t.eq(s.level, Levels.CAP)
		t.eq(s.xp, 0)
		local again, gain = Levels.add(s, 500)
		t.eq(again.level, Levels.CAP)
		t.eq(again.xp, 0)
		t.eq(gain.to, Levels.CAP)
	end)

	t.test("bad XP amounts give nothing and don't change the input", function()
		local start = { level = 3, xp = 7 }
		for _, bad in { -50, 0 / 0, math.huge, "lots" :: any } do
			local s = Levels.add(start, bad)
			t.eq(s.level, 3)
			t.eq(s.xp, 7)
		end
		t.eq(start.xp, 7, "input untouched")
	end)

	t.test("saves are cleaned", function()
		t.eq(Levels.fromSave(nil).level, 1)
		t.eq(Levels.fromSave("junk").level, 1)
		local s = Levels.fromSave({ level = 4.9, xp = 12.5 })
		t.eq(s.level, 4)
		t.eq(s.xp, 12)
		t.eq(Levels.fromSave({ level = 999, xp = 40 }).level, Levels.CAP)
		t.eq(Levels.fromSave({ level = 999, xp = 40 }).xp, 0)
		t.eq(Levels.fromSave({ level = -3, xp = -9 }).level, 1)
		t.eq(Levels.fromSave({ level = -3, xp = -9 }).xp, 0)
		t.eq(
			Levels.fromSave({ level = 2, xp = 9999 }).xp,
			Levels.xpToNext(2) - 1,
			"XP stays under the next level"
		)
		t.eq(Levels.fromSave({ level = 0 / 0 }).level, 1)
	end)

	t.test("progress shows XP into the level and what's needed", function()
		local into, needed = Levels.progress({ level = 2, xp = 11 })
		t.eq(into, 11)
		t.eq(needed, 55)
	end)

	t.test("battle XP adds up every enemy, repeats included", function()
		t.eq(Levels.battleXp({ "PartyPopper", "PartyPopper" }, Enemies), Enemies.PartyPopper.xp * 2)
		t.eq(Levels.battleXp({ "LonelyJukebox" }, Enemies), Enemies.LonelyJukebox.xp)
		t.eq(Levels.battleXp({ "Nobody" }, Enemies), 0)
		t.eq(Levels.battleXp({}, Enemies), 0)
	end)

	t.test("every enemy gives some XP", function()
		for id, def in Enemies do
			t.ok(type(def.xp) == "number" and def.xp > 0, id)
		end
	end)

	t.test("level-ups name the skills they unlock", function()
		local reverb = Echoes.Reverb
		local names = Levels.newSkills(reverb, 1, 3)
		t.eq(#names, 1)
		t.eq(names[1], "Feedback")
		t.eq(#Levels.newSkills(reverb, 3, 3), 0, "no level-up, no new skill")
		t.eq(#Levels.newSkills(reverb, 1, 1), 0)
		t.eq(#Levels.newSkills(nil, 1, 5), 0)
	end)

	t.test("every Echo skill unlocks somewhere you can reach", function()
		for id, echo in Echoes do
			for _, skill in echo.skills do
				t.ok(skill.unlockLevel >= 1 and skill.unlockLevel <= Levels.CAP, id .. " " .. skill.id)
			end
		end
	end)

	t.test("a full slice of world 1 lands around level 9 to 12", function()
		-- Rough model: about 5 battle rooms per floor, 3 floors, plus the boss, with average enemies.
		local total, count = 0, 0
		for _, def in Enemies do
			if not def.boss and not def.rare and def.world == 1 then
				total += def.xp
				count += 1
			end
		end
		local avg = total / count
		local soloNight = 5 * (1 + 1.5 + 1.5) * avg + Enemies.LonelyJukebox.xp
		local partyNight = 5 * (1.5 + 2 + 2.5) * avg + Enemies.LonelyJukebox.xp
		local afterNight1 = Levels.add(Levels.new(), soloNight)
		t.ok(afterNight1.level >= 3 and afterNight1.level <= 5, "night 1 level " .. afterNight1.level)
		local slice = Levels.add(afterNight1, partyNight * 4)
		t.ok(slice.level >= 9 and slice.level <= 12, "slice end level " .. slice.level)
	end)
end
