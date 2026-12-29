local Portrait = require("../src/shared/Logic/Portrait")
local Portraits = require("../src/shared/Data/Portraits")
local Classmates = require("../src/shared/Data/Classmates")
local Dialogue = require("../src/shared/Logic/Dialogue")

return function(t)
	t.test("every classmate has a drawn portrait that stays on the canvas in every mood", function()
		for id in Classmates do
			local def = Portraits[id]
			t.ok(def ~= nil, id .. " has a portrait")
			if def then
				local problems = Portrait.validate(def)
				t.eq(#problems, 0, id .. ": " .. table.concat(problems, "; "))
			end
		end
		t.eq(#Portrait.validate(Portrait.plain({ 200, 100, 50 })), 0, "plain portrait")
	end)

	t.test("story cast who have a drawing stay on the canvas in every mood", function()
		local StoryCast = require("../src/shared/Data/StoryCast")
		t.ok(Portraits.Hale ~= nil, "Ms. Hale is drawn")
		for id in StoryCast do
			local def = Portraits[id]
			if def then
				local problems = Portrait.validate(def)
				t.eq(#problems, 0, id .. ": " .. table.concat(problems, "; "))
			end
		end
	end)

	t.test("moods change the face, not the person", function()
		local normal = Portrait.build(Portraits.Juno, "normal")
		local shocked = Portrait.build(Portraits.Juno, "shocked")
		t.eq(#normal, #shocked)
		local differs = false
		for i = 1, #normal do
			if normal[i].h ~= shocked[i].h or normal[i].y ~= shocked[i].y then
				differs = true
			end
		end
		t.ok(differs)
		local unknown = Portrait.build(Portraits.Juno, "grumpy")
		t.eq(unknown[#unknown].w, normal[#normal].w, "unknown mood falls back to normal")
	end)

	t.test("worried brows tilt up in the middle, unlike angry ones", function()
		local shapes = Portrait.build(Portraits.Juno, "worried")
		local base = #shapes - 6 -- brows are the first face shapes after the head and front
		local left, right = shapes[base], shapes[base + 1]
		t.ok(left.rot < 0, "left brow's inner (right) end goes up")
		t.ok(right.rot > 0, "right brow's inner (left) end goes up")
	end)

	t.test("the speaker gets a portrait, the Narrator doesn't", function()
		t.eq(Portrait.forSpeaker(Portraits, "Narrator"), nil)
		t.eq(Portrait.forSpeaker(Portraits, "Juno"), Portraits.Juno)
		local plain = Portrait.forSpeaker(Portraits, "Rosa", { 1, 2, 3 })
		t.eq(plain.top[1], 1)
	end)

	t.test("Portrait and Dialogue agree on the moods", function()
		for _, mood in Portrait.MOODS do
			t.ok(Dialogue.MOODS[mood], mood)
			t.ok(Portrait.isMood(mood))
		end
		local count = 0
		for _ in Dialogue.MOODS do
			count += 1
		end
		t.eq(count, #Portrait.MOODS)
	end)

	t.test("the dialogue view carries the mood and marks silly options", function()
		local def = {
			id = "T",
			title = "T",
			cast = { "Juno" },
			start = "a",
			nodes = {
				a = {
					speaker = "Juno",
					mood = "smirk",
					lines = { "Hi." },
					options = { { text = "Hi" }, { text = "Bark", silly = true } },
				},
			},
		}
		local view = Dialogue.view(def, { dialogueId = "T", node = "a", done = false }, {})
		t.eq(view.mood, "smirk")
		t.eq(view.options[2].silly, true)
		t.eq(view.options[1].silly, false)
		def.nodes.a.mood = "furious"
		local problems = Dialogue.validate(def, Classmates)
		local found = false
		for _, p in problems do
			found = found or string.find(p, "unknown mood", 1, true) ~= nil
		end
		t.ok(found, "validator catches an unknown mood")
	end)

	t.test("uploaded portrait ids are for real people and real moods", function()
		local PortraitIds = require("../src/shared/Data/PortraitIds")
		local SideBonds = require("../src/shared/Data/SideBonds")
		for who, moods in PortraitIds do
			t.ok(Portraits[who] ~= nil or SideBonds[who] ~= nil, who .. " is a classmate or side Bond person")
			for mood, id in moods do
				t.ok(Portrait.isMood(mood), who .. " mood " .. tostring(mood))
				t.ok(type(id) == "number" and id > 0, who .. " " .. mood .. " id")
			end
		end
	end)
end
