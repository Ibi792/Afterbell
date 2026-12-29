local fs = require("@lune/fs")

local Names = require("../src/shared/Logic/Names")
local Classmates = require("../src/shared/Data/Classmates")
local SideBonds = require("../src/shared/Data/SideBonds")
local StoryCast = require("../src/shared/Data/StoryCast")

return function(t)
	t.test("full names come from classmates and side Bonds", function()
		t.eq(Names.full("Juno", Classmates, SideBonds), "Juno Vale")
		t.eq(Names.full("Okafor", Classmates, SideBonds), "Ms. Okafor")
		t.eq(Names.full("Narrator", Classmates, SideBonds), "Narrator")
		t.eq(Names.full("Hale", Classmates, SideBonds, StoryCast), "Ms. Hale", "story cast too")
	end)

	t.test("short names are first names, but titles stay", function()
		local expected = {
			Juno = "Juno",
			Theo = "Theo",
			Priya = "Priya",
			Rosa = "Rosa",
			Pip = "Pip",
			Dex = "Dex",
			Okafor = "Ms. Okafor",
			Dale = "Coach Dale",
			Hollis = "Mr. Hollis",
			Lim = "Mrs. Lim",
			Joe = "Grandpa Joe",
		}
		for id, name in expected do
			t.eq(Names.short(id, Classmates, SideBonds), name)
		end
	end)

	t.test("nobody's short name is just a title", function()
		for _, people in { Classmates, SideBonds } do
			for id in people do
				local short = Names.short(id, Classmates, SideBonds)
				t.ok(string.find(short, id, 1, true), id .. " shows as '" .. short .. "'")
			end
		end
	end)

	t.test("every dialogue speaker is a real person or the Narrator", function()
		for _, file in fs.readDir("src/shared/Data/Dialogue") do
			local name = string.match(file, "^(.+)%.luau$")
			if name then
				for _, who in require("../src/shared/Data/Dialogue/" .. name).cast do
					t.ok(
						who == "Narrator"
							or Classmates[who] ~= nil
							or SideBonds[who] ~= nil
							or StoryCast[who] ~= nil,
						name .. " has unknown speaker " .. who
					)
				end
			end
		end
	end)
end
