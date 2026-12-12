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

	t.test("practice always brings one enemy weak to your Echo", function()
		local Echoes = require("../src/shared/Data/Echoes")
		for _, id in { "Reverb", "Bookmark", "Vandal", "Tardy" } do
			local element = Echoes[id].element
			t.ok(#Encounters.weakTo(Enemies, 1, element) > 0, id .. " has something to hit in world 1")
			for seed = 1, 20 do
				local n = seed
				local function rng(min, max)
					n = (n * 1103515245 + 12345) % 2147483648
					return min + n % (max - min + 1)
				end
				local pair = Encounters.practice(Enemies, 1, element, rng)
				t.eq(#pair, 2)
				t.eq(
					Enemies[pair[1]].affinities[element],
					"weak",
					id .. " first enemy is weak to " .. element
				)
			end
		end
	end)

	t.test("practice twins show up, so a solo Rush is possible", function()
		local function always(min, _max)
			return min
		end
		local pair = Encounters.practice(Enemies, 1, "Volt", always)
		t.eq(pair[1], pair[2])
		t.eq(#Encounters.practice(Enemies, 1, "Nothing", always), 2, "falls back to random")
	end)
end
