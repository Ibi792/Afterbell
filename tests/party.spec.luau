local Party = require("../src/shared/Logic/Party")
local Bonds = require("../src/shared/Logic/Bonds")
local Classmates = require("../src/shared/Data/Classmates")

return function(t)
	t.test("recruit only at the recruit rank, and only once", function()
		local party = Party.new()
		local atRank3 = Bonds.Thresholds[Bonds.RECRUIT_RANK]
		t.ok(not Party.canRecruit(party, "Juno", atRank3 - 1), "not yet")
		t.ok(Party.canRecruit(party, "Juno", atRank3), "rank 3")
		party = Party.add(party, "Juno")
		t.ok(Party.has(party, "Juno"))
		t.ok(not Party.canRecruit(party, "Juno", 999), "already in")
	end)

	t.test("add keeps join order, ignores repeats, and respects the max", function()
		local party = Party.add(Party.add(Party.new(), "Theo"), "Juno")
		t.eq(party[1], "Theo")
		t.eq(party[2], "Juno")
		t.eq(#Party.add(party, "Juno"), 2)
		local full = { "A", "B", "C" }
		t.eq(#Party.add(full, "D"), Party.MAX_MEMBERS)
		t.ok(not Party.canRecruit(full, "D", 999), "full party")
	end)

	t.test("add never changes the party passed in", function()
		local party = Party.new()
		Party.add(party, "Juno")
		t.eq(#party, 0)
	end)

	t.test("fromSave keeps real classmates only, once each", function()
		local party = Party.fromSave({ "Juno", "Nobody", "Juno", 7, "Theo" }, Classmates)
		t.eq(#party, 2)
		t.eq(party[1], "Juno")
		t.eq(party[2], "Theo")
		t.eq(#Party.fromSave("junk", Classmates), 0)
	end)

	t.test("attribute round trip", function()
		local party = { "Juno", "Theo" }
		t.eq(Party.toAttribute(party), "Juno,Theo")
		local back = Party.fromAttribute("Juno,Theo")
		t.eq(back[1], "Juno")
		t.eq(back[2], "Theo")
		t.eq(#Party.fromAttribute(""), 0)
		t.eq(#Party.fromAttribute(nil), 0)
	end)
	t.test("some recruits wait for a world boss", function()
		local Classmates = require("../src/shared/Data/Classmates")
		local never = function()
			return false
		end
		local always = function()
			return true
		end
		t.ok(Party.recruitUnlocked(Classmates.Juno, never), "Juno has no lock")
		t.ok(not Party.recruitUnlocked(Classmates.Priya, never), "Priya waits")
		t.ok(Party.recruitUnlocked(Classmates.Priya, always), "after the boss")
		t.ok(
			Party.recruitUnlocked(Classmates.Priya, function(world)
				return world == 1
			end),
			"world 1 boss is the one"
		)
	end)
end
