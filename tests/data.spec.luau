local Echoes = require("../src/shared/Data/Echoes")
local Classmates = require("../src/shared/Data/Classmates")
local Elements = require("../src/shared/Logic/Elements")
local BattleResolver = require("../src/shared/Logic/BattleResolver")

return function(t)
	t.test("every Echo is well formed", function()
		for id, echo in Echoes do
			t.eq(echo.id, id, "id matches key")
			t.ok(Elements.isValid(echo.element), id .. " has a valid element")
			t.ok(#echo.skills >= 4, id .. " has at least 4 skills")
			local seen = {}
			for _, skill in echo.skills do
				t.ok(Elements.isValid(skill.element), id .. "." .. skill.id .. " element")
				t.ok(not seen[skill.id], id .. " duplicate skill " .. skill.id)
				seen[skill.id] = true
				t.ok(skill.spCost >= 0 and skill.power >= 0, id .. "." .. skill.id .. " numbers")
				if skill.effect ~= nil then
					t.ok(
						BattleResolver.EFFECTS[skill.effect] == true,
						id .. "." .. skill.id .. " effect is a working rule"
					)
					t.eq(skill.power, 0, id .. "." .. skill.id .. " effect skills do no damage")
				end
			end
		end
	end)

	t.test("every classmate points at an Echo they own", function()
		for id, mate in Classmates do
			local echo = Echoes[mate.echo]
			t.ok(echo ~= nil, id .. " echo exists")
			t.eq(echo.owner, id)
		end
	end)
end
