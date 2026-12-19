local Calendar = require("../src/shared/Logic/Calendar")

return function(t)
	t.test("starts on day 1 morning", function()
		local s = Calendar.new()
		t.eq(s.day, 1)
		t.eq(s.block, "Morning")
		t.eq(Calendar.label(s), "Day 1 · Morning")
		local tired = table.clone(s)
		tired.fatigue = Calendar.TIRED_THRESHOLD
		t.eq(Calendar.label(tired), "Day 1 · Morning · Tired")
	end)

	t.test("advances through the three blocks then rolls to next day", function()
		local s = Calendar.new()
		s = Calendar.advance(s)
		t.eq(s.block, "AfterSchool")
		s = Calendar.advance(s)
		t.eq(s.block, "Evening")
		s = Calendar.advance(s)
		t.eq(s.day, 2)
		t.eq(s.block, "Morning")
	end)

	t.test("does not mutate the input state", function()
		local s = Calendar.new()
		Calendar.advance(s)
		t.eq(s.block, "Morning")
	end)

	t.test("Underside only in the evening, once per day", function()
		local s = Calendar.new()
		t.eq(Calendar.canEnterUnderside(s), false)
		s = Calendar.advance(Calendar.advance(s))
		t.eq(Calendar.canEnterUnderside(s), true)
		s = Calendar.enterUnderside(s)
		t.eq(Calendar.canEnterUnderside(s), false)
		s = Calendar.advance(s)
		t.eq(s.wentToUndersideToday, false, "resets overnight")
	end)

	t.test("fatigue builds per floor and partly recovers overnight", function()
		local s = Calendar.new()
		for _ = 1, 3 do
			s = Calendar.clearFloor(s)
		end
		t.eq(s.fatigue, 3)
		t.ok(Calendar.isTired(s))
		s = Calendar.advance(Calendar.advance(Calendar.advance(s)))
		t.eq(s.fatigue, 1)
		t.eq(Calendar.isTired(s), false)
	end)

	t.test("fatigue is capped, so one night off always clears Tired", function()
		local s = Calendar.new()
		for _ = 1, 20 do
			s = Calendar.clearFloor(s)
		end
		t.eq(s.fatigue, Calendar.FATIGUE_MAX)
		s.fatigue = 40 -- an old save from before the cap
		for _ = 1, 3 do
			s = Calendar.advance(s)
		end
		t.ok(Calendar.isTired(s), "still tired the next day")
		for _ = 1, 3 do
			s = Calendar.advance(s)
		end
		t.eq(Calendar.isTired(s), false, "rested after a night off")
	end)

	t.test("days keep going after day 5 and the Underside stays open", function()
		local s = Calendar.new()
		for _ = 1, 15 do
			s = Calendar.advance(s)
		end
		t.eq(s.day, 6)
		t.ok(Calendar.isPastSlice(s))
		for _ = 1, 3 * 10 + 2 do
			s = Calendar.advance(s)
		end
		t.eq(s.day, 16)
		t.eq(s.block, "Evening")
		t.ok(Calendar.canEnterUnderside(s))
		s = Calendar.enterUnderside(s)
		t.eq(Calendar.canEnterUnderside(s), false)
		s = Calendar.advance(s)
		t.eq(s.day, 17)
		t.eq(s.block, "Morning")
	end)

	t.test("day 5 itself is still a story day", function()
		local s = Calendar.new()
		for _ = 1, 12 do
			s = Calendar.advance(s)
		end
		t.eq(s.day, 5)
		t.eq(Calendar.isPastSlice(s), false)
	end)
end
