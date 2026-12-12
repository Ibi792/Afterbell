local Encounters = require("../src/shared/Logic/Encounters")
local Enemies = require("../src/shared/Data/Enemies")

return function(t)
	t.test("world 1 pool has all 5 enemies, sorted", function()
		local pool = Encounters.pool(Enemies, 1)
		t.eq(#pool, 5)
		for i = 2, #pool do
			t.ok(pool[i - 1] < pool[i], "sorted")
		end
		t.eq(#Encounters.pool(Enemies, 99), 0)
	end)

	t.test("roll picks real enemies from the right world", function()
		local calls = 0
		local function rng(min, max)
			calls += 1
			return if calls == 1 then min else max
		end
		local ids = Encounters.roll(Enemies, 1, Encounters.PRACTICE_SIZE, rng)
		t.eq(#ids, 2)
		local pool = Encounters.pool(Enemies, 1)
		t.eq(ids[1], pool[1])
		t.eq(ids[2], pool[#pool])
		for _, id in ids do
			t.eq(Enemies[id].world, 1)
		end
	end)
end
