local Inventory = require("../src/shared/Logic/Inventory")
local Items = require("../src/shared/Data/Items")

return function(t)
	t.test("every item is well formed and fits a phone card", function()
		for id, item in Items do
			t.eq(item.id, id, "id matches key")
			t.ok(item.effect == "heal" or item.effect == "sp", id .. " effect")
			t.ok(item.target == "ally" or item.target == "party", id .. " target")
			t.ok(item.amount > 0 and item.maxStack >= 1, id .. " numbers")
			t.ok(#item.name <= 16, id .. " name fits a button")
			t.ok(#item.blurb <= 80, id .. " blurb fits")
		end
	end)

	t.test("starter kit only has real items", function()
		for id, count in Inventory.STARTER do
			t.ok(Items[id] ~= nil, id)
			t.ok(count >= 1 and count <= Items[id].maxStack, id .. " count")
		end
	end)

	t.test("new saves get the starter kit, an empty bag stays empty", function()
		local fresh = Inventory.fromSave(nil, Items)
		t.eq(Inventory.count(fresh, "JuiceBox"), Inventory.STARTER.JuiceBox)
		fresh.JuiceBox = 0
		t.eq(Inventory.STARTER.JuiceBox, 3, "starter isn't changed by edits")
		local empty = Inventory.fromSave({}, Items)
		t.eq(next(empty), nil)
	end)

	t.test("saved bags are cleaned", function()
		local bag =
			Inventory.fromSave({ JuiceBox = 2.7, Nope = 4, FizzyPop = -1, TrailMix = 99, [5] = 1 }, Items)
		t.eq(bag.JuiceBox, 2)
		t.eq(bag.Nope, nil)
		t.eq(bag.FizzyPop, nil)
		t.eq(bag.TrailMix, Items.TrailMix.maxStack)
		t.eq(next(Inventory.fromSave("junk", Items)), nil)
	end)

	t.test("fitting lists only the snacks there's room for", function()
		t.eq(table.concat(Inventory.fitting({}, Items), ","), "FizzyPop,JuiceBox,TrailMix")
		local bag = { JuiceBox = Items.JuiceBox.maxStack, TrailMix = Items.TrailMix.maxStack - 1 }
		t.eq(table.concat(Inventory.fitting(bag, Items), ","), "FizzyPop,TrailMix")
		local full = {}
		for id, item in Items do
			full[id] = item.maxStack
		end
		t.eq(#Inventory.fitting(full, Items), 0)
	end)

	t.test("add caps at the stack size, takeOne removes", function()
		local bag, added = Inventory.add({}, Items, "JuiceBox", 20)
		t.eq(added, Items.JuiceBox.maxStack)
		local _, none = Inventory.add(bag, Items, "Nope", 1)
		t.eq(none, 0)
		local one = { FizzyPop = 1 }
		local after = Inventory.takeOne(one, "FizzyPop")
		t.ok(after ~= nil and after.FizzyPop == nil)
		t.eq(one.FizzyPop, 1, "original untouched")
		t.eq(Inventory.takeOne({}, "FizzyPop"), nil)
	end)
end
