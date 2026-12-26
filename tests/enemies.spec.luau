local Worlds = require("../src/shared/Data/Worlds")
local Enemies = require("../src/shared/Data/Enemies")
local Elements = require("../src/shared/Logic/Elements")
local CombatMath = require("../src/shared/Logic/CombatMath")

local function positiveWhole(n)
	return type(n) == "number" and n > 0 and n == math.floor(n)
end

return function(t)
	t.test("world 1 has 5 enemy types and 1 boss", function()
		local count, bosses = 0, 0
		for _, enemy in Enemies do
			if enemy.world == 1 and not enemy.rare then
				if enemy.boss then
					bosses += 1
				else
					count += 1
				end
			end
		end
		t.eq(count, 5)
		t.eq(bosses, 1)
	end)

	t.test("every enemy is well formed", function()
		for id, enemy in Enemies do
			t.eq(enemy.id, id, "id matches key")
			t.ok(
				type(enemy.name) == "string" and #enemy.name > 0 and #enemy.name <= 20,
				id .. " name fits a phone"
			)
			t.ok(type(enemy.blurb) == "string" and #enemy.blurb <= 100, id .. " blurb")
			for _, field in { "world", "level", "hp", "attack", "defense", "speed", "xp", "marks" } do
				t.ok(positiveWhole(enemy[field]), id .. "." .. field .. " is a whole number above 0")
			end
		end
	end)

	t.test("affinities use real elements and every enemy has a weakness", function()
		for id, enemy in Enemies do
			local weak = 0
			for element, affinity in enemy.affinities do
				t.ok(Elements.isValid(element), id .. " affinity element " .. element)
				t.ok(Elements.Multiplier[affinity] ~= nil, id .. " affinity " .. tostring(affinity))
				t.ok(affinity ~= "normal", id .. " lists normal (leave it out instead)")
				if affinity == "weak" then
					weak += 1
				end
			end
			t.ok(weak >= 1, id .. " has a weakness")
		end
	end)

	t.test("every enemy has exactly 2 skills with unique ids", function()
		for id, enemy in Enemies do
			t.eq(#enemy.skills, 2, id .. " skill count")
			local seen = {}
			for _, skill in enemy.skills do
				t.ok(not seen[skill.id], id .. " repeats skill " .. skill.id)
				seen[skill.id] = true
				t.ok(Elements.isValid(skill.element), id .. "." .. skill.id .. " element")
				t.ok(positiveWhole(skill.power), id .. "." .. skill.id .. " power")
				t.ok(skill.target == "one" or skill.target == "all", id .. "." .. skill.id .. " target")
			end
		end
	end)

	t.test("hitting a weakness deals more damage and knocks down", function()
		local attacker = { id = "you", attack = 15, defense = 10, speed = 10, hp = 100, maxHp = 100 }
		for id, enemy in Enemies do
			local fighter = {
				id = id,
				attack = enemy.attack,
				defense = enemy.defense,
				speed = enemy.speed,
				hp = enemy.hp,
				maxHp = enemy.hp,
				affinities = enemy.affinities,
			}
			local weakElement
			for element, affinity in enemy.affinities do
				if affinity == "weak" then
					weakElement = element
				end
			end
			local weakHit = CombatMath.computeHit(attacker, fighter, { power = 40, element = weakElement })
			t.ok(weakHit.knockdown, id .. " knocked down by " .. weakElement)
			local normal = nil
			for _, element in Elements.List do
				if enemy.affinities[element] == nil then
					normal = element
					break
				end
			end
			local normalHit = CombatMath.computeHit(attacker, fighter, { power = 40, element = normal })
			t.ok(weakHit.damage > normalHit.damage, id .. " weak hit beats normal")
			t.ok(normalHit.damage > 0, id .. " takes damage")
		end
	end)

	t.test("world 1 weaknesses cover several elements", function()
		local covered = {}
		local n = 0
		for _, enemy in Enemies do
			for element, affinity in enemy.affinities do
				if affinity == "weak" and not covered[element] then
					covered[element] = true
					n += 1
				end
			end
		end
		t.ok(n >= 4, "at least 4 different weaknesses, got " .. n)
	end)
	t.test("world 2 has 5 enemy types and 1 boss, tougher than world 1", function()
		local normal, bosses, w1Max = 0, 0, 0
		for _, e in Enemies do
			if e.world == 1 then
				w1Max = math.max(w1Max, e.level)
			end
		end
		for id, e in Enemies do
			if e.world == 2 and not e.rare then
				if e.boss then
					bosses += 1
					t.eq(e.dropChance, 100, id .. " boss always drops")
				else
					normal += 1
				end
				t.ok(e.level > w1Max, id .. " is above world 1's levels")
			end
		end
		t.eq(normal, 5)
		t.eq(bosses, 1)
	end)

	t.test("world 2 weaknesses cover several elements", function()
		local seen, count = {}, 0
		for _, e in Enemies do
			if e.world == 2 then
				for element, kind in e.affinities do
					if kind == "weak" and not seen[element] then
						seen[element] = true
						count += 1
					end
				end
			end
		end
		t.ok(count >= 5, "at least 5 different weaknesses, got " .. count)
	end)
	t.test("world 3 has 5 enemy types and 1 boss, tougher than world 2", function()
		local normal, bosses, w2Max = 0, 0, 0
		for _, e in Enemies do
			if e.world == 2 then
				w2Max = math.max(w2Max, e.level)
			end
		end
		for id, e in Enemies do
			if e.world == 3 and not e.rare then
				if e.boss then
					bosses += 1
				else
					normal += 1
				end
				t.ok(e.level > w2Max, id .. " is above world 2's levels")
			end
		end
		t.eq(normal, 5)
		t.eq(bosses, 1)
	end)

	t.test("every world past 1 has 5 enemy types and 1 boss, tougher than the world before", function()
		for world = 2, #Worlds do
			local normal, bosses, prevMax = 0, 0, 0
			local weak = {}
			for _, e in Enemies do
				if e.world == world - 1 then
					prevMax = math.max(prevMax, e.level)
				end
			end
			for id, e in Enemies do
				if e.world == world and not e.rare then
					if e.boss then
						bosses += 1
						t.eq(e.dropChance, 100, id .. " boss always drops")
					else
						normal += 1
					end
					t.ok(e.level > prevMax, id .. " is above world " .. (world - 1) .. "'s levels")
					for element, kind in e.affinities do
						if kind == "weak" then
							weak[element] = true
						end
					end
				end
			end
			t.eq(normal, 5, "world " .. world .. " enemy types")
			t.eq(bosses, 1, "world " .. world .. " boss")
			local n = 0
			for _ in weak do
				n += 1
			end
			t.ok(n >= 5, "world " .. world .. " weaknesses cover at least 5 elements, got " .. n)
		end
	end)

	t.test(
		"each world has one rare Collector: no Echo, a weakness to Radiant, its world's level range",
		function()
			local Echoes = require("../src/shared/Data/Echoes")
			for world = 1, #Worlds do
				local rares = {}
				local lo, hi = math.huge, 0
				for id, e in Enemies do
					if e.world == world and e.rare then
						table.insert(rares, id)
					elseif e.world == world and not e.boss then
						lo = math.min(lo, e.level)
						hi = math.max(hi, e.level)
					end
				end
				t.eq(#rares, 1, "world " .. world .. " rare count")
				local c = Enemies[rares[1]]
				t.eq(c.name, "Collector")
				t.ok(not c.boss)
				t.eq(c.affinities.Radiant, "weak")
				t.ok(c.level >= lo and c.level <= hi, c.id .. " level in range")
				for _, echo in Echoes do
					t.ok(echo.joinsFrom ~= c.id, c.id .. " has no Echo")
				end
			end
		end
	)
end
