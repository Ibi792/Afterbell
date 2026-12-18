local EchoBook = require("../src/shared/Logic/EchoBook")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")

return function(t)
	t.test("encode and decode round-trip", function()
		local text = EchoBook.encode({ "Reverb", "Fanfare" }, { Reverb = 3, Fanfare = 2 })
		t.eq(text, "Reverb:3,Fanfare:2")
		local order, levels = EchoBook.decode(text)
		t.eq(#order, 2)
		t.eq(order[1], "Reverb")
		t.eq(order[2], "Fanfare")
		t.eq(levels.Reverb, 3)
		t.eq(levels.Fanfare, 2)
	end)

	t.test("decode shrugs off junk", function()
		local order = EchoBook.decode(nil)
		t.eq(#order, 0)
		order = EchoBook.decode("Reverb:3,,oops,Reverb:9,Wisp:x")
		t.eq(#order, 1, "only the first good Reverb")
	end)

	t.test("a fresh save: your pick, then a ??? page per winnable Echo", function()
		local winnable = 0
		for _, echo in Echoes do
			if echo.joinsFrom ~= nil then
				winnable += 1
			end
		end
		t.eq(winnable, 18, "6 per world")
		local pages = EchoBook.entries({ "Vandal" }, { Vandal = 1 }, "Vandal", Echoes, Enemies)
		t.eq(#pages, 1 + winnable)
		t.eq(pages[1].name, "Vandal")
		t.ok(pages[1].found and pages[1].active)
		for i = 2, #pages do
			t.eq(pages[i].name, "???")
			t.ok(not pages[i].found)
			t.ok(pages[i].hint ~= nil and #pages[i].hint > 0)
			t.eq(pages[i].ruleText, nil, "no spoilers")
		end
		local found, total = EchoBook.count(pages)
		t.eq(found, 1)
		t.eq(total, 1 + winnable)
	end)

	t.test("the other day 1 picks and classmates' Echoes stay out", function()
		local pages = EchoBook.entries({ "Reverb" }, { Reverb = 1 }, "Reverb", Echoes, Enemies)
		for _, page in pages do
			t.ok(
				page.id ~= "Bookmark" and page.id ~= "Tardy" and page.id ~= "Mixtape" and page.id ~= "Drip",
				page.id
			)
		end
	end)

	t.test("winnable pages go by enemy level, the newest world's boss last", function()
		local pages = EchoBook.entries({ "Reverb" }, { Reverb = 1 }, "Reverb", Echoes, Enemies)
		local last = 0
		for i = 2, #pages do
			local lv = Enemies[Echoes[pages[i].id].joinsFrom].level
			t.ok(lv >= last, "sorted")
			last = lv
		end
		t.eq(pages[#pages].id, "PerfectTen")
		t.ok(string.find(pages[#pages].hint :: string, "always") ~= nil, "boss hint")
	end)

	t.test("a won Echo shows its name, level and rule, and which one is active", function()
		local pages = EchoBook.entries(
			{ "Reverb", "Fanfare" },
			{ Reverb = 4, Fanfare = 2 },
			"Fanfare",
			Echoes,
			Enemies
		)
		local fanfare
		for _, page in pages do
			if page.id == "Fanfare" then
				fanfare = page
			end
		end
		t.ok(fanfare.found)
		t.eq(fanfare.name, "Fanfare")
		t.eq(fanfare.level, 2)
		t.eq(fanfare.ruleText, Echoes.Fanfare.ruleText)
		t.ok(fanfare.active)
		t.ok(not pages[1].active, "Reverb is benched")
		t.eq(EchoBook.count(pages), 2)
	end)

	t.test("hints read right for every kind of enemy name", function()
		t.eq(
			EchoBook.hint(Echoes.Singalong, Enemies),
			"Beat the Lonely Jukebox. It always asks the first time."
		)
		t.eq(EchoBook.hint(Echoes.Summit, Enemies), "Beat The Final Exam. It always asks the first time.")
		t.eq(EchoBook.hint(Echoes.Eureka, Enemies), "Beat a Pop Quiz. Sometimes it asks to join.")
		t.eq(EchoBook.hint(Echoes.Shush, Enemies), "Beat an Overdue Book. Sometimes it asks to join.")
	end)
end
