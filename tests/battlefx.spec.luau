local ElementFx = require("../src/shared/Logic/ElementFx")
local EnemyIdle = require("../src/shared/Logic/EnemyIdle")
local BattlePace = require("../src/shared/Logic/BattlePace")
local Elements = require("../src/shared/Logic/Elements")
local EnemyIdles = require("../src/shared/Data/EnemyIdles")
local EnemyLooks = require("../src/shared/Data/EnemyLooks")
local Enemies = require("../src/shared/Data/Enemies")

local function mag(v: { number }): number
	return math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
end

return function(t)
	t.test("every element has its own effect, and each fits in a hit's time on screen", function()
		local all = table.clone(Elements.List)
		table.insert(all, "Physical")
		for _, element in all do
			t.ok(ElementFx.has(element), element)
			for _, big in { false, true } do
				local bits = ElementFx.bits(element, big)
				t.ok(#bits >= 4, element .. " has bits")
				t.ok(ElementFx.duration(bits) <= ElementFx.MAX_SECONDS, element .. " is quick")
				t.ok(ElementFx.MAX_SECONDS <= BattlePace.EVENT_SECONDS, "fits the pace")
				for _, b in bits do
					t.ok(#b.path >= 2, element .. " path")
					t.ok(b.tone == "main" or b.tone == "light" or b.tone == "dark", element .. " tone")
					t.ok(
						b.shape == "Ball" or b.shape == "Block" or b.shape == "Wedge" or b.shape == "Cylinder"
					)
					for _, n in b.size do
						t.ok(n > 0, element .. " size")
					end
					t.ok(b.grow > 0 and b.life > 0 and b.delay >= 0, element .. " timing")
				end
			end
		end
		t.eq(ElementFx.has("Sparkles"), false)
		t.ok(#ElementFx.bits("Sparkles", false) > 0, "unknown elements fall back to a plain hit")
	end)

	t.test("big hits get more bits", function()
		for _, element in Elements.List do
			t.ok(#ElementFx.bits(element, true) > #ElementFx.bits(element, false), element)
		end
	end)

	t.test("each element's shape does its own thing", function()
		-- Blaze rises.
		for _, b in ElementFx.bits("Blaze", false) do
			t.ok(b.path[#b.path][2] > b.path[1][2], "flames go up")
		end
		-- Frost shards are long and thin, and come in from outside.
		local shards = 0
		for _, b in ElementFx.bits("Frost", false) do
			if b.size[3] >= b.size[1] * 3 then
				shards += 1
				t.ok(mag(b.path[1]) > mag(b.path[#b.path]), "shards fly in")
			end
		end
		t.ok(shards >= 4, "frost has shards")
		-- Volt has a bolt coming down from above.
		local high = 0
		for _, b in ElementFx.bits("Volt", false) do
			if b.path[1][2] > 3 then
				high += 1
			end
		end
		t.ok(high >= 2, "a bolt from above")
		-- Gale swirls: long paths that go round.
		for _, b in ElementFx.bits("Gale", false) do
			t.ok(#b.path >= 4, "a swirl has turns")
			t.ok(b.path[#b.path][2] > b.path[1][2], "and rises")
		end
		-- Void pulls bits in to the middle, and opens something dark.
		local dark = false
		for _, b in ElementFx.bits("Void", false) do
			if b.tone == "dark" then
				dark = true
			elseif b.shape == "Ball" then
				t.ok(mag(b.path[#b.path]) < mag(b.path[1]), "sucked in")
			end
		end
		t.ok(dark, "a dark hole")
		-- Radiant rays shoot outward.
		local rays = 0
		for _, b in ElementFx.bits("Radiant", false) do
			if b.size[2] > 3 then
				rays += 1
				local a, z = b.path[1], b.path[#b.path]
				t.ok(a[1] * a[1] + a[2] * a[2] < z[1] * z[1] + z[2] * z[2], "rays go out")
			end
		end
		t.ok(rays >= 4, "radiant has rays")
	end)

	t.test("the Echo figure stands behind its user and towers over them", function()
		local top = 0
		for _, piece in ElementFx.echoFigure() do
			t.ok(piece.pos[3] > 0, piece.name .. " is behind the user")
			top = math.max(top, piece.pos[2] + piece.size[2] / 2)
		end
		t.ok(top > 8 and top < 14, "taller than a player, not huge")
		t.ok(ElementFx.callsEcho("pulse"))
		t.eq(ElementFx.callsEcho("attack"), false)
		t.eq(ElementFx.callsEcho("rush"), false)
		t.eq(ElementFx.callsEcho(nil), false)
	end)

	t.test("every enemy has idle moves that name real pieces", function()
		local problems = EnemyIdle.validate(EnemyIdles, EnemyLooks, Enemies)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("validate catches bad idle moves", function()
		local idles = table.clone(EnemyIdles)
		idles.PartyPopper = nil
		idles.Wallflower = { { part = "Tail", kind = "wiggle", around = "Nose" } }
		local text = table.concat(EnemyIdle.validate(idles, EnemyLooks, Enemies), "; ")
		t.ok(string.find(text, "No idle moves for PartyPopper", 1, true) ~= nil, text)
		t.ok(string.find(text, "isn't in the look: Tail", 1, true) ~= nil, text)
		t.ok(string.find(text, "around a piece that isn't in the look: Nose", 1, true) ~= nil, text)
		t.ok(string.find(text, "unknown kind: wiggle", 1, true) ~= nil, text)
	end)

	t.test("idle poses move the way their kind says", function()
		local spin = EnemyIdle.pose({ part = "Record", kind = "spin", speed = 1 }, 0.25)
		t.ok(math.abs(spin.angles[3] - 90) < 0.001, "a quarter turn in a quarter second")
		local sway = EnemyIdle.pose({ part = "Arm", kind = "sway", amount = 10, axis = "x" }, 0.25)
		t.ok(math.abs(sway.angles[1] - 10) < 0.001, "full swing at a quarter cycle")
		t.eq(sway.angles[3], 0)
		for step = 0, 40 do
			local s = EnemyIdle.pose({ part = "Arm", kind = "sway", amount = 10 }, step * 0.037)
			t.ok(math.abs(s.angles[3]) <= 10.001, "sway stays in range")
			local b = EnemyIdle.pose({ part = "Pom", kind = "bob" }, step * 0.037)
			t.ok(math.abs(b.offset[2]) <= EnemyIdle.KINDS.bob + 0.001, "bob stays in range")
			local tr = EnemyIdle.pose({ part = "Fold", kind = "tremble" }, step * 0.037, 0.3)
			t.ok(mag(tr.offset) <= EnemyIdle.KINDS.tremble * 1.2, "tremble stays small")
		end
		local on, off = 0, 0
		for step = 0, 99 do
			if EnemyIdle.pose({ part = "Bulb", kind = "blink" }, step / 100).hidden then
				off += 1
			else
				on += 1
			end
		end
		t.ok(on > off and off > 0, "blinks mostly on")
	end)
end
