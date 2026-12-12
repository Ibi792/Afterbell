local EchoPick = require("../src/shared/Logic/EchoPick")
local Echoes = require("../src/shared/Data/Echoes")

return function(t)
	t.test("the 4 player Echoes are the choices, in a fixed order", function()
		local ids = EchoPick.choices(Echoes)
		t.eq(table.concat(ids, ","), "Bookmark,Reverb,Tardy,Vandal")
	end)

	t.test("classmate Echoes can't be picked", function()
		t.ok(not EchoPick.isPickable(Echoes, "Mixtape"))
		t.ok(not EchoPick.isPickable(Echoes, "Drip"))
		t.ok(not EchoPick.isPickable(Echoes, "Nope"))
		t.ok(not EchoPick.isPickable(Echoes, 5))
		t.ok(not EchoPick.isPickable(Echoes, nil))
		t.ok(EchoPick.isPickable(Echoes, "Tardy"))
	end)

	t.test("cards carry the text the pick screen needs, short enough for a phone", function()
		local cards = EchoPick.cards(Echoes)
		t.eq(#cards, 4)
		for _, card in cards do
			t.ok(#card.name > 0 and #card.element > 0, card.id)
			t.ok(#card.ruleText > 0 and #card.ruleText <= 100, card.id .. " rule text fits a card")
		end
	end)

	t.test("saved picks are cleaned", function()
		t.eq(EchoPick.fromSave("Vandal", Echoes), "Vandal")
		t.eq(EchoPick.fromSave(nil, Echoes), nil, "new save gets the pick screen")
		t.eq(EchoPick.fromSave("Mixtape", Echoes), nil, "classmate Echo in a save is thrown out")
		t.eq(EchoPick.fromSave({ "Reverb" }, Echoes), nil)
	end)
end
