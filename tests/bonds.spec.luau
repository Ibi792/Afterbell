local Bonds = require("../src/shared/Logic/Bonds")

return function(t)
	t.test("rank thresholds", function()
		t.eq(Bonds.rankFor(0), 1)
		t.eq(Bonds.rankFor(9), 1)
		t.eq(Bonds.rankFor(10), 2)
		t.eq(Bonds.rankFor(25), 3)
		t.eq(Bonds.rankFor(9999), 10)
	end)

	t.test("slice caps rank at 5", function()
		t.eq(Bonds.rankFor(9999, Bonds.SLICE_MAX_RANK), 5)
	end)

	t.test("recruited at rank 3", function()
		t.eq(Bonds.isRecruited(24), false)
		t.ok(Bonds.isRecruited(25))
	end)

	t.test("Heart boosts gains", function()
		t.eq(Bonds.gain(10, 0), 10)
		t.eq(Bonds.gain(10, 5), 15)
	end)
end
