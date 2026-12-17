local fs = require("@lune/fs")

local SideBonds = require("../src/shared/Logic/SideBonds")
local Bonds = require("../src/shared/Logic/Bonds")
local Stats = require("../src/shared/Logic/Stats")
local Dialogue = require("../src/shared/Logic/Dialogue")
local Defs = require("../src/shared/Data/SideBonds")
local Classmates = require("../src/shared/Data/Classmates")
local HubLayout = require("../src/shared/Data/HubLayout")

local function loadDialogues()
	local all = {}
	for _, file in fs.readDir("src/shared/Data/Dialogue") do
		local name = string.match(file, "^(.+)%.luau$")
		if name then
			all[name] = require("../src/shared/Data/Dialogue/" .. name)
		end
	end
	return all
end

local function spotLabels()
	local out = {}
	for _, spot in HubLayout.spots do
		out[spot.label] = true
	end
	return out
end

local rosa = Defs.Rosa

local function ctx(overrides)
	local c = {
		rank = 1,
		flags = {},
		statRanks = { Style = 5, Nerve = 0, Heart = 0, Smarts = 0 },
		freeTime = true,
		day = 1,
	}
	for k, v in overrides or {} do
		c[k] = v
	end
	return c
end

local function seen(...)
	local flags = {}
	for _, scene in { ... } do
		flags[SideBonds.seenFlag(scene)] = true
	end
	return flags
end

-- Plays a dialogue to the end. `best` = always take the option with the most Rosa Bond, else the least.
-- Returns the Rosa Bond points it gave.
local function play(def, best)
	local step = Dialogue.begin(def, {})
	local total = step.bond.Rosa or 0
	local guard = 0
	while not step.session.done do
		guard += 1
		assert(guard < 50, "dialogue never ends: " .. def.id)
		local node = def.nodes[step.session.node]
		if node.options then
			local pickIndex, pickValue = 1, nil
			for i, option in node.options do
				local value = option.effects and option.effects.bond and option.effects.bond.Rosa or 0
				if pickValue == nil or (best and value > pickValue) or (not best and value < pickValue) then
					pickIndex, pickValue = i, value
				end
			end
			step = Dialogue.choose(def, step.session, step.flags, pickIndex)
		else
			step = Dialogue.continue(def, step.session, step.flags)
		end
		total += step.bond.Rosa or 0
	end
	return total
end

return function(t)
	t.test("side Bond data is valid", function()
		local problems = SideBonds.validate(Defs, loadDialogues(), Stats.Names, spotLabels(), Classmates)
		t.eq(#problems, 0, table.concat(problems, "\n    "))
	end)

	t.test("Rosa has a perk at every rank from 2 to the top, and never romance", function()
		for r = 2, SideBonds.TOP_RANK do
			t.ok(rosa.perks[r] ~= nil, "perk at rank " .. r)
		end
		t.eq(SideBonds.TOP_RANK, Bonds.SLICE_MAX_RANK)
	end)

	t.test("schedule rotates and has days off", function()
		t.eq(SideBonds.spotFor(rosa, 1), "Art corner")
		t.eq(SideBonds.spotFor(rosa, 2), "Courtyard")
		t.eq(SideBonds.spotFor(rosa, 3), nil)
		t.eq(SideBonds.spotFor(rosa, 4), "Art corner")
	end)

	t.test("Rosa is never at the same spot as a classmate on the same day", function()
		local Hangouts = require("../src/shared/Logic/Hangouts")
		for day = 1, 30 do
			local spot = SideBonds.spotFor(rosa, day)
			if spot then
				for id, mate in Classmates do
					t.ok(Hangouts.spotFor(mate.hangouts, day) ~= spot, string.format("day %d: %s", day, id))
				end
			end
		end
	end)

	t.test("free time is After school, or an Evening without the Underside", function()
		t.ok(SideBonds.isFreeTime("AfterSchool", false))
		t.ok(SideBonds.isFreeTime("AfterSchool", true))
		t.ok(SideBonds.isFreeTime("Evening", false))
		t.ok(not SideBonds.isFreeTime("Evening", true))
		t.ok(not SideBonds.isFreeTime("Morning", false))
	end)

	t.test("outside free time: just the chat, no time used", function()
		local pick = SideBonds.pick(rosa, ctx({ freeTime = false }))
		t.eq(pick.dialogue, "RosaChat")
		t.eq(pick.isHangout, false)
	end)

	t.test("can't meet her until Style 1", function()
		local pick = SideBonds.pick(rosa, ctx({ statRanks = { Style = 0 } }))
		t.eq(pick.dialogue, "RosaNotYet")
		t.eq(pick.isHangout, false)
		t.ok(pick.held)
		pick = SideBonds.pick(rosa, ctx({ statRanks = { Style = 1 } }))
		t.eq(pick.dialogue, "RosaIntro")
		t.ok(pick.isHangout)
	end)

	t.test("story beats play once per rank, then casual hangouts until the next rank", function()
		local flags = seen("RosaIntro")
		t.eq(SideBonds.pick(rosa, ctx({ rank = 1, flags = flags })).dialogue, "RosaRank1")
		flags = seen("RosaIntro", "RosaRank1")
		local pick = SideBonds.pick(rosa, ctx({ rank = 1, flags = flags, day = 1 }))
		t.eq(pick.dialogue, "RosaDoodleDuel")
		t.ok(pick.isHangout)
		t.eq(SideBonds.pick(rosa, ctx({ rank = 1, flags = flags, day = 2 })).dialogue, "RosaSwatches")
		t.eq(SideBonds.pick(rosa, ctx({ rank = 2, flags = flags })).dialogue, "RosaRank2")
	end)

	t.test("rank 3 waits for Style 2", function()
		local flags = seen("RosaIntro", "RosaRank1", "RosaRank2")
		local pick = SideBonds.pick(rosa, ctx({ rank = 3, flags = flags, statRanks = { Style = 1 } }))
		t.eq(pick.dialogue, "RosaSketchbookShy")
		t.eq(pick.isHangout, false)
		pick = SideBonds.pick(rosa, ctx({ rank = 3, flags = flags, statRanks = { Style = 2 } }))
		t.eq(pick.dialogue, "RosaRank3")
	end)

	t.test("the finale plays at the top rank, then casual hangouts", function()
		local flags = seen("RosaIntro", "RosaRank1", "RosaRank2", "RosaRank3", "RosaRank4")
		t.ok(SideBonds.finaleDue(rosa, 5, flags))
		t.ok(not SideBonds.finaleDue(rosa, 4, flags))
		t.eq(SideBonds.pick(rosa, ctx({ rank = 5, flags = flags })).dialogue, "RosaFinale")
		flags[SideBonds.seenFlag("RosaFinale")] = true
		t.ok(not SideBonds.finaleDue(rosa, 5, flags))
		t.eq(SideBonds.pick(rosa, ctx({ rank = 5, flags = flags, day = 2 })).dialogue, "RosaSwatches")
	end)

	t.test("perks unlock by rank", function()
		t.eq(#SideBonds.perksAt(rosa, 1), 0)
		t.eq(#SideBonds.perksAt(rosa, 3), 2)
		t.ok(not SideBonds.hasPerk(Defs, { Rosa = 2 }, "colorTheory"))
		t.ok(SideBonds.hasPerk(Defs, { Rosa = 3 }, "colorTheory"))
		t.ok(SideBonds.hasPerk(Defs, { Rosa = 5 }, "masterpiece"))
		t.ok(not SideBonds.hasPerk(Defs, {}, "freshEyes"))
		t.eq(SideBonds.title(Defs, { Rosa = 3 }), nil)
		t.eq(SideBonds.title(Defs, { Rosa = 4 }), "Rosa's Muse")
	end)

	t.test("the whole story is reachable, best or worst replies", function()
		local dialogues = loadDialogues()
		for _, best in { true, false } do
			local points, flags, day, hangouts = 0, {}, 1, 0
			local finaleSeen = false
			while not finaleSeen do
				hangouts += 1
				assert(hangouts < 40, "never finished")
				local rank = Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
				local pick = SideBonds.pick(rosa, ctx({ rank = rank, flags = flags, day = day }))
				t.ok(pick.isHangout, "Style 5 never gets held")
				points = Bonds.add(points, play(dialogues[pick.dialogue], best), 0)
				flags[SideBonds.seenFlag(pick.dialogue)] = true
				finaleSeen = pick.dialogue == rosa.finale
				local after = Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
				if not finaleSeen and SideBonds.finaleDue(rosa, after, flags) then
					play(dialogues[rosa.finale], best)
					flags[SideBonds.seenFlag(rosa.finale)] = true
					finaleSeen = true
				end
				day += 1
			end
			-- Persona-ish pacing: a handful of hangouts with good replies, more with poor ones.
			if best then
				t.ok(hangouts >= 6 and hangouts <= 9, "best replies took " .. hangouts .. " hangouts")
			else
				t.ok(hangouts <= 15, "worst replies took " .. hangouts .. " hangouts")
			end
		end
	end)

	t.test("validate catches broken data", function()
		local broken = table.clone(rosa)
		broken.story = { "RosaRank1", "Nope" }
		broken.schedule = { false, "Moon" }
		broken.gates = { { atRank = 0, stat = "Luck", need = 1, dialogue = "RosaNotYet" } }
		broken.perks = { [2] = { id = "flying", name = "Fly", text = "Fly" } }
		local problems = table.concat(
			SideBonds.validate({ Rosa = broken }, loadDialogues(), Stats.Names, spotLabels(), Classmates),
			"\n"
		)
		t.ok(string.find(problems, "story beats") ~= nil, "beat count")
		t.ok(string.find(problems, "'Nope' is missing") ~= nil, "missing scene")
		t.ok(string.find(problems, "'Moon' isn't in the hub") ~= nil, "spot")
		t.ok(string.find(problems, "unknown stat 'Luck'") ~= nil, "stat")
		t.ok(string.find(problems, "'flying' isn't one the game knows") ~= nil, "perk")
		local clash = SideBonds.validate(
			{ Juno = table.clone(rosa) },
			loadDialogues(),
			Stats.Names,
			spotLabels(),
			Classmates
		)
		t.ok(string.find(table.concat(clash, "\n"), "also a classmate") ~= nil, "classmate clash")
	end)
end
