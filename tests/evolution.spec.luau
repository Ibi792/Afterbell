local Evolution = require("../src/shared/Logic/Evolution")
local Bonds = require("../src/shared/Logic/Bonds")
local Classmates = require("../src/shared/Data/Classmates")
local Echoes = require("../src/shared/Data/Echoes")
local Hangouts = require("../src/shared/Data/Hangouts")

local TOP = Bonds.Thresholds[Bonds.SLICE_MAX_RANK]
local BELOW = Bonds.Thresholds[Bonds.SLICE_MAX_RANK - 1]

return function(t)
	t.test("evolved Echoes belong to the right classmate and grow out of their Echo", function()
		for id, mate in Classmates do
			if mate.evolvesTo then
				local evolved = Echoes[mate.evolvesTo]
				t.ok(evolved ~= nil, id .. " evolved Echo exists")
				t.eq(evolved.owner, id, id .. " owns the evolved form")
				t.eq(evolved.evolvesFrom, mate.echo, id .. " evolves from their Echo")
				t.eq(evolved.element, Echoes[mate.echo].element, id .. " keeps the element")
				t.eq(evolved.rule, Echoes[mate.echo].rule, id .. " keeps the rule")
				t.ok(#evolved.skills > #Echoes[mate.echo].skills, id .. " gets a new skill")
				t.ok(Hangouts[id] and Hangouts[id].breakthrough, id .. " has a breakthrough scene")
			end
		end
		t.eq(Classmates.Juno.evolvesTo, "SideB")
		t.eq(Classmates.Theo.evolvesTo, "Flow")
	end)

	t.test("ready needs the party, Bond 5 and no evolution yet", function()
		local juno = Classmates.Juno
		t.ok(Evolution.ready(juno, true, TOP, {}))
		t.ok(not Evolution.ready(juno, false, TOP, {}), "not in the party")
		t.ok(not Evolution.ready(juno, true, BELOW, {}), "Bond too low")
		t.ok(not Evolution.ready(juno, true, TOP, { [Evolution.flag("Juno")] = true }), "already evolved")
		t.ok(not Evolution.ready({ id = "X", echo = "Reverb" }, true, TOP, {}), "no evolved form")
	end)

	t.test("echoFor switches after the flag", function()
		local theo = Classmates.Theo
		t.eq(Evolution.echoFor(theo, {}), "Drip")
		t.eq(Evolution.echoFor(theo, { [Evolution.flag("Theo")] = true }), "Flow")
	end)

	t.test("encode and decode the Evolved attribute", function()
		local flags = { [Evolution.flag("Theo")] = true, [Evolution.flag("Juno")] = true, other = true }
		t.eq(Evolution.encode(Classmates, flags), "Juno,Theo")
		t.eq(Evolution.encode(Classmates, {}), "")
		local back = Evolution.decode("Juno,Theo")
		t.eq(Evolution.echoFor(Classmates.Juno, back), "SideB")
		t.eq(next(Evolution.decode(nil)), nil)
	end)
end
