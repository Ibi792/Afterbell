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
			if max == Encounters.RARE_ODDS then
				return max -- not a rare slot
			end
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

	t.test("a rare slot brings the world's Collector, and only now and then", function()
		local ids = Encounters.roll(Enemies, 2, 3, function(min, _max)
			return min -- every slot rolls rare
		end)
		for _, id in ids do
			t.eq(id, "CollectorW2")
		end
		t.eq(#Encounters.rarePool(Enemies, 1), 1)
		t.eq(table.find(Encounters.pool(Enemies, 1), "CollectorW1"), nil, "not in the normal pool")
		local n, rare, total = 7, 0, 0
		local function lcg(min, max)
			n = (n * 1103515245 + 12345) % 2147483648
			return min + (n // 65536) % (max - min + 1) -- high bits: the low ones of an LCG repeat
		end
		for _ = 1, 600 do
			for _, id in Encounters.roll(Enemies, 1, 2, lcg) do
				total += 1
				if Enemies[id].rare then
					rare += 1
				end
			end
		end
		local share = rare / total
		t.ok(share > 0.03 and share < 0.15, "about 1 in " .. Encounters.RARE_ODDS .. ", got " .. share)
	end)

	t.test("the Silent City's Collectors come two at a time when there's room", function()
		t.ok(Enemies.CollectorW8.pair == true, "world 8 Collectors pair up")
		local first = true
		local function rareOnce(min, max)
			if max == Encounters.RARE_ODDS then
				local r = if first then min else max
				first = false
				return r
			end
			return min
		end
		local ids = Encounters.roll(Enemies, 8, 3, rareOnce)
		t.eq(#ids, 3, "still the size asked for")
		t.eq(ids[1], "CollectorW8")
		t.eq(ids[2], "CollectorW8", "its partner takes the next slot")
		t.ok(not Enemies[ids[3]].rare, "the last slot is a normal enemy")
		-- One slot only: no room for the partner, and nothing spills over.
		t.eq(#Encounters.roll(Enemies, 8, 1, function(min)
			return min
		end), 1)
		-- Other worlds' Collectors still come alone.
		for world = 1, 7 do
			for _, id in Encounters.rarePool(Enemies, world) do
				t.ok(not Enemies[id].pair, id .. " comes alone")
			end
		end
	end)
end
