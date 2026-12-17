local Wardrobe = require("../src/shared/Logic/Wardrobe")
local Outfits = require("../src/shared/Data/Outfits")
local SideBondDefs = require("../src/shared/Data/SideBonds")
local SideBonds = require("../src/shared/Logic/SideBonds")

return function(t)
	t.test("every outfit is well formed and comes from a real side Bond", function()
		local seen = {}
		for _, o in Outfits do
			t.ok(not seen[o.id], o.id .. " unique")
			seen[o.id] = true
			t.ok(SideBondDefs[o.from] ~= nil, o.id .. " from a real side Bond")
			t.ok(o.rank >= 1 and o.rank <= SideBonds.TOP_RANK, o.id .. " rank")
			t.ok(#o.name <= 24, o.id .. " name fits a card")
			t.ok(#o.blurb <= 90, o.id .. " blurb fits")
			t.eq(#o.color, 3)
			t.eq(#o.trim, 3)
		end
		for id in SideBondDefs do
			local has = false
			for _, o in Outfits do
				has = has or o.from == id
			end
			t.ok(has, id .. " gives an outfit")
		end
	end)

	t.test("unlocks follow side Bond ranks", function()
		t.eq(#Wardrobe.unlocked(Outfits, {}), 0)
		local rosa3 = Wardrobe.unlocked(Outfits, { Rosa = 3 })
		t.eq(#rosa3, 0, "Rosa's is rank 4")
		t.eq(Wardrobe.unlocked(Outfits, { Rosa = 4 })[1], "PaintSplatter")
		t.eq(
			#Wardrobe.unlocked(
				Outfits,
				{ Rosa = 5, Okafor = 5, Dale = 5, Pip = 5, Hollis = 5, Lim = 5, Joe = 5, Dex = 5 }
			),
			#Outfits
		)
	end)

	t.test("worn outfit is cleaned against what's unlocked", function()
		t.eq(Wardrobe.worn(Outfits, { Rosa = 4 }, "PaintSplatter"), "PaintSplatter")
		t.eq(Wardrobe.worn(Outfits, { Rosa = 3 }, "PaintSplatter"), nil, "not unlocked")
		t.eq(Wardrobe.worn(Outfits, { Rosa = 5 }, "Nope"), nil)
		t.eq(Wardrobe.worn(Outfits, { Rosa = 5 }, 7), nil)
	end)

	t.test("tap wears, swaps and takes off", function()
		local ranks = { Rosa = 4, Dale = 5 }
		local ok, now = Wardrobe.tap(Outfits, ranks, nil, "PaintSplatter")
		t.ok(ok)
		t.eq(now, "PaintSplatter")
		ok, now = Wardrobe.tap(Outfits, ranks, now, "TeamStripes")
		t.eq(now, "TeamStripes", "swaps")
		ok, now = Wardrobe.tap(Outfits, ranks, now, "TeamStripes")
		t.ok(ok)
		t.eq(now, nil, "tap again takes it off")
		ok, now = Wardrobe.tap(Outfits, ranks, "TeamStripes", "LibraryKnit")
		t.ok(not ok, "locked")
		t.eq(now, "TeamStripes", "unchanged")
	end)
end
