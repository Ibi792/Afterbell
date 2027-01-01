local fs = require("@lune/fs")

local Dialogue = require("../src/shared/Logic/Dialogue")
local Classmates = require("../src/shared/Data/Classmates")
local SideBondDefs = require("../src/shared/Data/SideBonds")
local StoryCast = require("../src/shared/Data/StoryCast")

-- Everyone who can get Bond points or speak: classmates and side Bonds.
local bondTargets = table.clone(Classmates) :: { [string]: any }
for id, def in SideBondDefs do
	bondTargets[id] = def
end

local DIALOGUE_DIR = "src/shared/Data/Dialogue"

local function loadAll()
	local all = {}
	for _, file in fs.readDir(DIALOGUE_DIR) do
		local name = string.match(file, "^(.+)%.luau$")
		if name then
			all[name] = require("../" .. DIALOGUE_DIR .. "/" .. name)
		end
	end
	return all
end

-- Small hand-made dialogue to test the runner without depending on real content.
local function sample(): any
	return {
		id = "Sample",
		title = "Sample",
		cast = { "Juno", "Narrator" },
		start = "a",
		starts = { { ifFlag = "seen", node = "again" } },
		nodes = {
			a = {
				speaker = "Juno",
				lines = { "Hi." },
				effects = { bond = { Juno = 1 } },
				options = {
					{ text = "Hello", next = "b", effects = { stats = { Heart = 1 }, bond = { Juno = 2 } } },
					{ text = "Bye", next = nil },
					{ text = "Secret", next = "b", ifFlag = "secret" },
				},
			},
			b = {
				speaker = "Narrator",
				lines = { "She waves." },
				next = "c",
			},
			c = {
				speaker = "Juno",
				lines = { "See ya." },
				effects = { setFlags = { "seen" } },
			},
			again = {
				speaker = "Juno",
				lines = { "Again?" },
			},
		},
	}
end

local function findProblem(problems, pattern)
	for _, p in problems do
		if string.find(p, pattern) then
			return true
		end
	end
	return false
end

return function(t)
	-- Real dialogue files

	t.test("there is at least one dialogue file, including Juno's intro", function()
		local all = loadAll()
		t.ok(all.JunoIntro ~= nil, "JunoIntro exists")
	end)

	t.test("every dialogue file is valid (links, options, lengths, effects)", function()
		for name, def in loadAll() do
			local problems = Dialogue.validate(def, bondTargets)
			t.eq(#problems, 0, name .. " problems:\n    " .. table.concat(problems, "\n    "))
			t.eq(def.id, name, "id matches file name")
		end
	end)

	t.test("about 1 in 4 options is silly in every dialogue", function()
		for name, def in loadAll() do
			local share = Dialogue.sillyShare(def)
			local hasOptions = false
			for _, node in def.nodes do
				hasOptions = hasOptions or node.options ~= nil
			end
			-- Short "not yet" and chat talks have no choices at all, so they're skipped.
			t.ok(
				not hasOptions or share >= 0.15 and share <= 0.4,
				string.format("%s silly share %.2f", name, share)
			)
		end
	end)

	t.test("every speaker is a classmate, a side Bond, story cast or the narrator", function()
		for name, def in loadAll() do
			for _, who in def.cast do
				t.ok(
					bondTargets[who] ~= nil or StoryCast[who] ~= nil or who == "Narrator",
					name .. " cast " .. who
				)
			end
		end
	end)

	t.test("story cast never get Bond points and never clash with Bond people", function()
		for id, person in StoryCast do
			t.ok(bondTargets[id] == nil, id .. " isn't also a classmate or side Bond")
			t.ok(type(person.name) == "string" and person.name ~= "", id .. " has a name")
			t.eq(#person.color, 3, id .. " has a color")
		end
		for name, def in loadAll() do
			t.eq(
				#Dialogue.validate(def, bondTargets),
				0,
				name .. " validates without story cast as Bond targets"
			)
		end
	end)

	t.test("Juno's intro plays start to end and sets metJuno", function()
		local def = loadAll().JunoIntro
		local step = Dialogue.begin(def, {})
		t.eq(step.session.node, "hello")
		local totalBond = 0
		local guard = 0
		while not step.session.done do
			guard += 1
			t.ok(guard < 50, "conversation should end")
			local view = Dialogue.view(def, step.session, step.flags)
			local nextStep
			if #view.options > 0 then
				nextStep = Dialogue.choose(def, step.session, step.flags, view.options[1].index)
			else
				nextStep = Dialogue.continue(def, step.session, step.flags)
			end
			t.ok(nextStep ~= nil, "step allowed")
			step = nextStep
			totalBond += step.bond.Juno or 0
		end
		t.ok(step.flags.metJuno, "metJuno set")
		t.ok(totalBond > 0, "first talk raises Bond with Juno")
	end)

	t.test("talking to Juno again uses the short version with no gains", function()
		local def = loadAll().JunoIntro
		local step = Dialogue.begin(def, { metJuno = true })
		t.eq(step.session.node, "hiAgain")
		for _, option in Dialogue.view(def, step.session, step.flags).options do
			local after = Dialogue.choose(def, step.session, step.flags, option.index)
			t.ok(after ~= nil)
			t.eq(next(after.bond), nil, "no Bond on repeat")
			t.eq(next(after.stats), nil, "no stats on repeat")
		end
	end)

	-- Runner

	t.test("begin applies the start node's effects", function()
		local step = Dialogue.begin(sample(), {})
		t.eq(step.session.node, "a")
		t.eq(step.bond.Juno, 1)
		t.eq(step.session.done, false)
	end)

	t.test("starts rules pick a different opening when a flag is set", function()
		local step = Dialogue.begin(sample(), { seen = true })
		t.eq(step.session.node, "again")
	end)

	t.test("choosing adds the option's effects plus the next node's", function()
		local def = sample()
		local step = Dialogue.begin(def, {})
		local after = Dialogue.choose(def, step.session, step.flags, 1)
		t.eq(after.session.node, "b")
		t.eq(after.stats.Heart, 1)
		t.eq(after.bond.Juno, 2)
	end)

	t.test("an option with no next ends the conversation", function()
		local def = sample()
		local step = Dialogue.begin(def, {})
		local after = Dialogue.choose(def, step.session, step.flags, 2)
		t.ok(after.session.done)
		t.eq(Dialogue.choose(def, after.session, after.flags, 1), nil, "can't choose after the end")
	end)

	t.test("hidden options are not shown and can't be picked", function()
		local def = sample()
		local step = Dialogue.begin(def, {})
		t.eq(#Dialogue.view(def, step.session, step.flags).options, 2)
		local blocked, why = Dialogue.choose(def, step.session, step.flags, 3)
		t.eq(blocked, nil)
		t.ok(why ~= nil)
		local withSecret = Dialogue.view(def, step.session, { secret = true })
		t.eq(#withSecret.options, 3)
		t.eq(withSecret.options[3].index, 3)
	end)

	t.test("bad choices from a client are rejected", function()
		local def = sample()
		local step = Dialogue.begin(def, {})
		for _, bad in { 0, 4, 1.5, "1", nil, -1 } do
			t.eq(Dialogue.choose(def, step.session, step.flags, bad), nil, tostring(bad))
		end
		t.eq(Dialogue.continue(def, step.session, step.flags), nil, "can't skip past options")
	end)

	t.test("continue walks through nodes without options and ends at the last", function()
		local def = sample()
		local s = Dialogue.choose(def, Dialogue.begin(def, {}).session, {}, 1)
		s = Dialogue.continue(def, s.session, s.flags)
		t.eq(s.session.node, "c")
		t.ok(s.flags.seen, "flag set on entering c")
		t.ok(Dialogue.view(def, s.session, s.flags).isLast)
		s = Dialogue.continue(def, s.session, s.flags)
		t.ok(s.session.done)
	end)

	t.test("steps never change the flags passed in", function()
		local def = sample()
		local flags = {}
		local s = Dialogue.choose(def, Dialogue.begin(def, flags).session, flags, 1)
		Dialogue.continue(def, s.session, flags)
		t.eq(next(flags), nil)
	end)

	t.test("flagsFromSave keeps only clean true flags", function()
		local f = Dialogue.flagsFromSave({ metJuno = true, bad = "yes", ["has space"] = true, [3] = true })
		t.eq(f.metJuno, true)
		t.eq(f.bad, nil)
		t.eq(f["has space"], nil)
		t.eq(Dialogue.flagsFromSave(nil).metJuno, nil)
	end)

	-- Validator

	t.test("the sample is valid", function()
		local problems = Dialogue.validate(sample(), Classmates)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("validator catches a link to a missing node", function()
		local def = sample()
		def.nodes.b.next = "nowhere"
		t.ok(findProblem(Dialogue.validate(def, Classmates), "missing node 'nowhere'"))
	end)

	t.test("validator catches unreachable nodes and loops with no ending", function()
		local def = sample()
		def.nodes.lonely = { speaker = "Juno", lines = { "Anyone?" } }
		t.ok(findProblem(Dialogue.validate(def, Classmates), "never be reached"))

		local loop = sample()
		loop.nodes.b.next = "c"
		loop.nodes.c.next = "b"
		loop.nodes.a.options[2].next = "b"
		t.ok(findProblem(Dialogue.validate(loop, Classmates), "never reach an ending"))
	end)

	t.test("validator enforces 2 to 3 options and an always-shown one", function()
		local def = sample()
		def.nodes.a.options = { { text = "Only one" } }
		t.ok(findProblem(Dialogue.validate(def, Classmates), "needs 2 to 3 options"))

		local hidden = sample()
		for _, option in hidden.nodes.a.options do
			option.ifFlag = "secret"
		end
		t.ok(findProblem(Dialogue.validate(hidden, Classmates), "always shown"))
	end)

	t.test("validator catches bad effects, speakers and phone-unfriendly text", function()
		local def = sample()
		def.nodes.a.options[1].effects = { stats = { Luck = 1 }, bond = { Nobody = 2 } }
		def.nodes.b.speaker = "Stranger"
		def.nodes.c.lines = { string.rep("a", Dialogue.MAX_LINE_LENGTH + 1) }
		def.nodes.a.options[2].text = string.rep("b", Dialogue.MAX_OPTION_LENGTH + 1)
		def.nodes.a.effects = { bond = { Juno = 0 } }
		local problems = Dialogue.validate(def, Classmates)
		t.ok(findProblem(problems, "unknown stat 'Luck'"), "stat")
		t.ok(findProblem(problems, "unknown classmate 'Nobody'"), "bond target")
		t.ok(findProblem(problems, "not in the cast"), "speaker")
		t.ok(findProblem(problems, "too long for a phone"), "line length")
		t.ok(findProblem(problems, "too long for a button"), "option length")
		t.ok(findProblem(problems, "whole number above 0"), "points")
	end)
	t.test("nodes with ifFlag or ifNotFlag play only for the right flags, else pass on", function()
		local def: any = {
			id = "Skips",
			title = "Skips",
			cast = { "Juno", "Narrator" },
			start = "a",
			nodes = {
				a = { speaker = "Narrator", lines = { "Start." }, next = "b" },
				b = { speaker = "Juno", ifFlag = "loud", lines = { "HEY!" }, next = "c" },
				c = { speaker = "Juno", ifNotFlag = "loud", lines = { "hey." }, next = "d" },
				d = { speaker = "Narrator", lines = { "End." }, effects = { setFlags = { "done" } } },
			},
		}
		t.eq(#Dialogue.validate(def, Classmates), 0, "valid")
		local function walk(flags)
			local said = {}
			local step = Dialogue.begin(def, flags)
			while not step.session.done do
				table.insert(said, step.session.node)
				step = Dialogue.continue(def, step.session, step.flags) :: any
			end
			return table.concat(said, ","), step.flags
		end
		local quiet, quietFlags = walk({})
		t.eq(quiet, "a,c,d", "b is skipped without the flag")
		t.ok(quietFlags.done, "still reaches the end")
		t.eq((walk({ loud = true })), "a,b,d", "c is skipped with it")
		-- A skipped opening node passes on too.
		def.start = "b"
		t.eq((walk({})), "c,d", "a skipped start lands on the next node")
	end)

	t.test("a node that can be skipped needs a next", function()
		local def = sample()
		def.nodes.c.ifFlag = "maybe"
		t.ok(findProblem(Dialogue.validate(def, Classmates), "can be skipped"), "no next to skip to")
		local def2 = sample()
		def2.nodes.a.ifNotFlag = "maybe"
		t.ok(findProblem(Dialogue.validate(def2, Classmates), "can be skipped"), "options can't be skipped")
		local def3 = sample()
		def3.nodes.b.ifFlag = "bad flag!"
		t.ok(findProblem(Dialogue.validate(def3, Classmates), "bad flag name"), "flag names are checked")
	end)
end
