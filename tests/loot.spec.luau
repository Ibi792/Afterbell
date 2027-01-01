local Loot = require("../src/shared/Logic/Loot")
local Wallet = require("../src/shared/Logic/Wallet")
local Shop = require("../src/shared/Logic/Shop")
local Enemies = require("../src/shared/Data/Enemies")
local Items = require("../src/shared/Data/Items")
local GearData = require("../src/shared/Data/Gear")
local ShopData = require("../src/shared/Data/Shop")

-- An rng that hands back these numbers in order (then repeats the last).
local function seq(...)
	local list = { ... }
	local i = 0
	return function(min, max)
		i += 1
		local v = list[math.min(i, #list)]
		assert(v >= min and v <= max, "rng value out of range")
		return v
	end
end

return function(t)
	t.test("Marks add up from every enemy beaten", function()
		t.eq(
			Loot.marks({ "PartyPopper", "PartyPopper", "Wallflower" }, Enemies),
			5 + 5 + Enemies.Wallflower.marks
		)
		t.eq(Loot.marks({}, Enemies), 0)
		t.eq(Loot.marks({ "NotAnEnemy" }, Enemies), 0)
	end)

	t.test("drops roll once per enemy at the drop chance", function()
		-- 20 or under drops, 21 and up doesn't.
		t.eq(#Loot.drops({ "Wallflower" }, Enemies, seq(20, 1)), 1)
		t.eq(#Loot.drops({ "Wallflower" }, Enemies, seq(21)), 0)
		local two = Loot.drops({ "PartyPopper", "PartyPopper" }, Enemies, seq(1, 2, 1, 1))
		t.eq(#two, 2)
		t.eq(two[1], "FizzyPop")
		t.eq(two[2], "JuiceBox")
	end)

	t.test("the boss always drops", function()
		local d = Loot.drops({ "LonelyJukebox" }, Enemies, seq(100, 1))
		t.eq(#d, 1)
		t.eq(d[1], "TrailMix")
	end)

	t.test("drops over many fights land near the chance", function()
		math.randomseed(7)
		local function r(min, max)
			return math.random(min, max)
		end
		local got = 0
		for _ = 1, 2000 do
			got += #Loot.drops({ "SkipTrack" }, Enemies, r)
		end
		t.ok(got > 300 and got < 500, "about 1 in 5, got " .. got)
	end)

	t.test("wallet adds, spends and cleans", function()
		t.eq(Wallet.fromSave(nil), 0)
		t.eq(Wallet.fromSave(-5), 0)
		t.eq(Wallet.fromSave("lots"), 0)
		t.eq(Wallet.fromSave(12.7), 12)
		t.eq(Wallet.fromSave(0 / 0), 0)
		t.eq(Wallet.add(10, 5), 15)
		t.eq(Wallet.add(10, -5), 10)
		t.eq(Wallet.add(Wallet.MAX, 5), Wallet.MAX)
		t.eq(Wallet.spend(10, 4), 6)
		t.eq(Wallet.spend(10, 10), 0)
		t.eq(Wallet.spend(3, 4), nil)
		t.eq(Wallet.spend(10, -1), nil)
	end)

	t.test("buying a snack", function()
		local prices = Shop.prices(ShopData)
		local ok, marks, bag, why = Shop.buy(100, { JuiceBox = 1 }, "JuiceBox", prices, Items)
		t.ok(ok)
		t.eq(why, nil)
		t.eq(marks, 100 - prices.JuiceBox)
		t.eq(bag.JuiceBox, 2)
	end)

	t.test("can't buy without enough Marks, with a full bag, or something not sold", function()
		local prices = Shop.prices(ShopData)
		local before = { JuiceBox = 1 }
		local ok, marks, bag, why = Shop.buy(prices.JuiceBox - 1, before, "JuiceBox", prices, Items)
		t.eq(ok, false)
		t.eq(why, "not enough Marks")
		t.eq(marks, prices.JuiceBox - 1)
		t.eq(bag, before)
		ok, marks, _, why = Shop.buy(999, { JuiceBox = Items.JuiceBox.maxStack }, "JuiceBox", prices, Items)
		t.eq(ok, false)
		t.eq(why, "bag full")
		t.eq(marks, 999, "Marks kept")
		ok, _, _, why = Shop.buy(999, {}, "Pizza", prices, Items)
		t.eq(ok, false)
		t.eq(why, "not for sale")
	end)

	t.test("data: every drop and every shop listing is a real item", function()
		for id, enemy in Enemies do
			if enemy.drops then
				t.ok(#enemy.drops > 0, id .. " drops list isn't empty")
				for _, item in enemy.drops do
					t.ok(Items[item] ~= nil, id .. " drops a real item: " .. tostring(item))
				end
			end
			if enemy.dropChance then
				t.ok(enemy.dropChance > 0 and enemy.dropChance <= 100, id .. " dropChance is a percent")
			end
			if enemy.boss then
				t.eq(enemy.dropChance, 100, id .. " is a boss, so it always drops")
			end
		end
		local seen = {}
		for _, listing in ShopData do
			t.ok(Items[listing.item] ~= nil, "shop sells a real item: " .. tostring(listing.item))
			t.ok(not seen[listing.item], "listed once: " .. listing.item)
			seen[listing.item] = true
			t.ok(listing.price > 0 and listing.price == math.floor(listing.price), listing.item .. " price")
		end
		for id in Items do
			t.ok(seen[id], id .. " is sold at the machine")
		end
	end)
	t.test("gear: the roll decides, and only unowned common pieces drop", function()
		local none = function()
			return false
		end
		local hit = function(min, _max)
			return min
		end
		local miss = function(_min, max)
			return max
		end
		local id = Loot.gear(GearData, none, false, hit)
		t.ok(id ~= nil, "a low roll drops gear")
		t.ok(not GearData[id :: string].rare, "normal fights never drop rare gear")
		t.eq(Loot.gear(GearData, none, false, miss), nil, "a high roll drops nothing")
		local all = function()
			return true
		end
		t.eq(Loot.gear(GearData, all, false, hit), nil, "nothing left to drop")
		for _ = 1, 50 do
			local got = Loot.gear(
				GearData,
				function(gid)
					return gid == "FoamBat"
				end,
				false,
				function(min, max)
					return if max == 100 then 1 else math.random(min, max)
				end
			)
			t.ok(got ~= "FoamBat", "never drops what you own")
		end
	end)

	t.test("gear: the first boss clear always gives a rare piece", function()
		local none = function()
			return false
		end
		local miss = function(_min, max)
			return max
		end
		local id = Loot.gear(GearData, none, true, miss)
		t.ok(id ~= nil and GearData[id].rare, "rare piece even on a bad roll")
		local rares = function(gid)
			return GearData[gid].rare
		end
		t.eq(Loot.gear(GearData, rares, true, miss), nil, "all rares owned falls back to the normal roll")
	end)

	t.test("gear: the boss's world is found, normal fights have none", function()
		t.eq(Loot.bossWorld({ "LonelyJukebox" }, Enemies), 1)
		t.eq(Loot.bossWorld({ "TheCritic" }, Enemies), 3)
		t.eq(Loot.bossWorld({ "PartyPopper", "NotAnEnemy" }, Enemies), nil)
	end)

	t.test("gear: the Golden Mic only comes from The Critic, and always does", function()
		local function owning(list: { string })
			return function(id)
				return table.find(list, id) ~= nil
			end
		end
		local miss = function(_min, max)
			return max
		end
		-- Every possible roll on worlds 1 and 2 first clears.
		for world = 1, 2 do
			for pick = 1, 10 do
				local id = Loot.gear(GearData, owning({}), true, function(min, max)
					return math.clamp(pick, min, max)
				end, world)
				t.ok(id == "Megaphone" or id == "GoldStar", "world " .. world .. " gave " .. tostring(id))
			end
		end
		t.eq(Loot.gear(GearData, owning({}), true, miss, 3), "GoldenMic", "first clear")
		t.eq(
			Loot.gear(GearData, owning({ "Megaphone", "GoldStar" }), false, miss, 3),
			"GoldenMic",
			"beat The Critic before but never got it"
		)
		t.eq(Loot.gear(GearData, owning({ "GoldenMic" }), false, miss, 3), nil, "only once")
		t.ok(
			Loot.gear(GearData, owning({ "GoldenMic" }), true, miss, 3) ~= "GoldenMic",
			"already had it: a first clear still gives another rare"
		)
		t.eq(Loot.gear(GearData, owning({}), false, miss, nil), nil, "never from a normal fight")
	end)

	t.test("gear: every boss has a rare piece to give, in any order", function()
		for _, order in
			{
				{ 1, 2, 3, 4, 5, 6, 7, 8 },
				{ 3, 8, 1, 7, 6, 5, 2, 4 },
				{ 5, 4, 1, 6, 7, 3, 8, 2 },
				{ 8, 7, 6, 4, 5, 3, 2, 1 },
			}
		do
			local owned: { [string]: boolean } = {}
			for _, world in order do
				local id = Loot.gear(GearData, function(gid)
					return owned[gid] == true
				end, true, math.random, world)
				t.ok(id ~= nil and GearData[id].rare, "world " .. world .. " gives a rare piece")
				owned[id :: string] = true
			end
			t.ok(
				owned.GoldenMic
					and owned.Megaphone
					and owned.GoldStar
					and owned.FirstToken
					and owned.BrassBookend
					and owned.GrandmasLadle
					and owned.ArtClubPin
					and owned.QuietCityCompass,
				"all eight in the end"
			)
		end
	end)

	t.test("gear: The Big Hush always gives the Brass Bookend first", function()
		local id = Loot.gear(GearData, function()
			return false
		end, true, math.random, 5)
		t.eq(id, "BrassBookend")
	end)

	t.test("gear: Last Lakeday always gives Grandma's Ladle first", function()
		local id = Loot.gear(GearData, function()
			return false
		end, true, math.random, 6)
		t.eq(id, "GrandmasLadle")
	end)

	t.test("gear: Office Hours always gives the Art Club Pin first", function()
		local id = Loot.gear(GearData, function()
			return false
		end, true, math.random, 7)
		t.eq(id, "ArtClubPin")
	end)

	t.test("gear: The Quiet Architect always gives Pale's Compass first", function()
		local id = Loot.gear(GearData, function()
			return false
		end, true, math.random, 8)
		t.eq(id, "QuietCityCompass")
	end)

	t.test("gear: the chance is about 1 in 12", function()
		t.ok(Loot.GEAR_CHANCE >= 5 and Loot.GEAR_CHANCE <= 12)
	end)
end
