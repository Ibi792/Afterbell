local Gear = require("../src/shared/Logic/Gear")
local GearData = require("../src/shared/Data/Gear")
local SideBondDefs = require("../src/shared/Data/SideBonds")
local SideBonds = require("../src/shared/Logic/SideBonds")

local STATS = { attack = true, maxHp = true, maxSp = true, speed = true }

return function(t)
	t.test("every gear piece is well formed and fits a phone card", function()
		local weapons, charms = 0, 0
		for id, def in GearData do
			t.eq(def.id, id, "id matches key")
			t.ok(def.slot == "weapon" or def.slot == "charm", id .. " slot")
			t.ok(#def.name <= 16, id .. " name fits a button")
			t.ok(#def.blurb <= 80, id .. " blurb fits")
			t.ok(type(def.rare) == "boolean", id .. " rare")
			t.ok(def.price == nil or def.price > 0, id .. " price")
			t.ok(not (def.rare and def.price), id .. " rare gear isn't sold")
			local any = false
			for stat, amount in def.bonus do
				t.ok(STATS[stat], id .. " unknown stat " .. tostring(stat))
				t.ok(amount > 0, id .. " bonus is positive")
				any = true
			end
			t.ok(any, id .. " gives something")
			if def.slot == "weapon" then
				weapons += 1
			else
				charms += 1
			end
		end
		t.ok(weapons >= 2 and charms >= 2, "at least 2 of each slot")
	end)

	t.test("new and junk saves own nothing", function()
		local fresh = Gear.fromSave(nil, GearData)
		t.eq(next(fresh.owned), nil)
		t.eq(fresh.weapon, nil)
		t.eq(next(Gear.fromSave("junk", GearData).owned), nil)
	end)

	t.test("saves are cleaned", function()
		local state = Gear.fromSave({
			owned = { FoamBat = true, Nope = true, LuckyEraser = true, GiantRuler = "yes" },
			weapon = "GiantRuler", -- not owned
			charm = "FoamBat", -- wrong slot
		}, GearData)
		t.ok(Gear.owns(state, "FoamBat"))
		t.ok(Gear.owns(state, "LuckyEraser"))
		t.ok(not Gear.owns(state, "Nope"))
		t.ok(not Gear.owns(state, "GiantRuler"))
		t.eq(state.weapon, nil)
		t.eq(state.charm, nil)
		local good = Gear.fromSave({ owned = { FoamBat = true }, weapon = "FoamBat" }, GearData)
		t.eq(good.weapon, "FoamBat")
	end)

	t.test("give adds a piece once", function()
		local state, isNew = Gear.give(Gear.new(), GearData, "FoamBat")
		t.ok(isNew)
		local again, newAgain = Gear.give(state, GearData, "FoamBat")
		t.ok(not newAgain)
		t.eq(again, state)
		local _, unknown = Gear.give(state, GearData, "Nope")
		t.ok(not unknown)
	end)

	t.test("equip needs ownership and fills the right slot", function()
		local state = Gear.give(Gear.new(), GearData, "FoamBat")
		t.eq(Gear.equip(state, GearData, "GiantRuler"), nil, "not owned")
		t.eq(Gear.equip(state, GearData, "Nope"), nil, "unknown")
		local equipped = Gear.equip(state, GearData, "FoamBat")
		t.ok(equipped)
		t.eq((equipped :: any).weapon, "FoamBat")
		t.eq(state.weapon, nil, "original unchanged")
		local swapped = Gear.give(equipped :: any, GearData, "GiantRuler")
		swapped = Gear.equip(swapped, GearData, "GiantRuler") :: any
		t.eq(swapped.weapon, "GiantRuler", "replaces the old weapon")
		t.eq(Gear.unequip(swapped, "weapon").weapon, nil)
		t.eq(Gear.unequip(swapped, "hat").weapon, "GiantRuler")
	end)

	t.test("totals add both slots", function()
		t.eq(Gear.totals(Gear.new(), GearData).attack, 0)
		local state = Gear.give(Gear.new(), GearData, "BubbleWand")
		state = Gear.give(state, GearData, "GlowBracelet")
		state = Gear.equip(state, GearData, "BubbleWand") :: any
		state = Gear.equip(state, GearData, "GlowBracelet") :: any
		local totals = Gear.totals(state, GearData)
		t.eq(totals.attack, 3)
		t.eq(totals.maxSp, 10)
		t.eq(totals.maxHp, 0)
		t.eq(totals.speed, 0)
	end)

	t.test("toggle equips, then takes off", function()
		local state = Gear.give(Gear.new(), GearData, "FoamBat")
		t.eq(Gear.toggle(state, GearData, "GiantRuler"), nil, "not owned")
		local on = Gear.toggle(state, GearData, "FoamBat") :: any
		t.eq(on.weapon, "FoamBat")
		local off = Gear.toggle(on, GearData, "FoamBat") :: any
		t.eq(off.weapon, nil)
		t.ok(Gear.owns(off, "FoamBat"), "still owned")
	end)

	t.test("encode and decode the owned list", function()
		local state = Gear.give(Gear.new(), GearData, "LuckyEraser")
		state = Gear.give(state, GearData, "FoamBat")
		t.eq(Gear.encode(state), "FoamBat,LuckyEraser")
		t.eq(Gear.encode(Gear.new()), "")
		local back = Gear.decode("FoamBat,LuckyEraser")
		t.ok(back.FoamBat and back.LuckyEraser)
		t.eq(next(Gear.decode("")), nil)
		t.eq(next(Gear.decode(nil)), nil)
	end)

	t.test("the stand sells only priced, non-rare pieces, cheapest first", function()
		local list = Gear.forSale(GearData)
		t.ok(#list >= 2, "something to buy")
		for i, def in list do
			t.ok(def.price ~= nil and not def.rare, def.id)
			if i > 1 then
				t.ok(list[i - 1].price <= def.price, "sorted")
			end
		end
	end)

	t.test("buying at the stand", function()
		local ok, marks, state, reason = Gear.buy(100, Gear.new(), GearData, "FoamBat")
		t.ok(ok and reason == nil)
		t.eq(marks, 100 - (GearData.FoamBat.price :: number))
		t.ok(Gear.owns(state, "FoamBat"))
		local again = table.pack(Gear.buy(500, state, GearData, "FoamBat"))
		t.eq(again[1], false)
		t.eq(again[4], "owned")
		t.eq(again[2], 500, "Marks unchanged")
		t.eq(select(4, Gear.buy(5, Gear.new(), GearData, "FoamBat")), "not enough Marks")
		t.eq(select(4, Gear.buy(9999, Gear.new(), GearData, "Megaphone")), "not for sale")
		t.eq(select(4, Gear.buy(9999, Gear.new(), GearData, "Nope")), "not for sale")
	end)

	t.test("side Bond gifts are real gift pieces, and every gift piece has a giver", function()
		local given = {}
		for id, def in SideBondDefs do
			for rank, gearId in def.gifts or {} do
				local piece = GearData[gearId]
				t.ok(piece ~= nil, id .. " gives unknown gear " .. gearId)
				t.ok(piece.gift == true, gearId .. " is marked as a gift")
				t.ok(rank >= 1 and rank <= SideBonds.TOP_RANK, id .. " gift rank")
				t.ok(not given[gearId], gearId .. " is only given once")
				given[gearId] = true
			end
		end
		for id, def in GearData do
			if def.gift then
				t.ok(given[id], id .. " has someone who gives it")
				t.ok(def.price == nil and not def.rare, id .. " gifts aren't sold or boss drops")
			end
		end
	end)

	t.test("giftsAt lists gifts up to a rank", function()
		local rosa = SideBondDefs.Rosa
		t.eq(#SideBonds.giftsAt(rosa, 2), 0)
		t.eq(SideBonds.giftsAt(rosa, 3)[1], "RosasBrush")
		t.eq(#SideBonds.giftsAt(rosa, 5), 1)
		t.eq(#SideBonds.giftsAt({ perks = {} } :: any, 5), 0, "no gifts field is fine")
		t.eq(SideBonds.giftsAt(SideBondDefs.Hollis, 3)[1], "Joystick")
	end)

	t.test("gifts never drop and aren't sold", function()
		local onlyGiftsLeft = function(gid)
			return not GearData[gid].gift
		end
		local hit = function(min, _max)
			return min
		end
		t.eq(require("../src/shared/Logic/Loot").gear(GearData, onlyGiftsLeft, true, hit), nil)
		t.eq(select(4, Gear.buy(9999, Gear.new(), GearData, "RosasBrush")), "not for sale")
	end)

	t.test("save round trip", function()
		local state = Gear.give(Gear.new(), GearData, "LuckyEraser")
		state = Gear.equip(state, GearData, "LuckyEraser") :: any
		local back = Gear.fromSave(Gear.toSave(state), GearData)
		t.ok(Gear.owns(back, "LuckyEraser"))
		t.eq(back.charm, "LuckyEraser")
	end)
end
