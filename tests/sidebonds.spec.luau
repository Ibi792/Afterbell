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

-- Plays a dialogue to the end. `best` = always take the option with the most Bond for `who`, else the
-- least. Returns the Bond points it gave `who`.
local function play(def, best, who)
	local step = Dialogue.begin(def, {})
	local total = step.bond[who] or 0
	local guard = 0
	while not step.session.done do
		guard += 1
		assert(guard < 50, "dialogue never ends: " .. def.id)
		local node = def.nodes[step.session.node]
		if node.options then
			local pickIndex, pickValue = 1, nil
			for i, option in node.options do
				local value = option.effects and option.effects.bond and option.effects.bond[who] or 0
				if pickValue == nil or (best and value > pickValue) or (not best and value < pickValue) then
					pickIndex, pickValue = i, value
				end
			end
			step = Dialogue.choose(def, step.session, step.flags, pickIndex)
		else
			step = Dialogue.continue(def, step.session, step.flags)
		end
		total += step.bond[who] or 0
	end
	return total
end

return function(t)
	t.test("side Bond data is valid", function()
		local problems = SideBonds.validate(Defs, loadDialogues(), Stats.Names, spotLabels(), Classmates)
		t.eq(#problems, 0, table.concat(problems, "\n    "))
	end)

	t.test("everyone has a perk at every rank from 2 to the top", function()
		for id, def in Defs do
			for r = 2, SideBonds.TOP_RANK do
				t.ok(def.perks[r] ~= nil, id .. " perk at rank " .. r)
			end
		end
		t.eq(SideBonds.TOP_RANK, Bonds.SLICE_MAX_RANK)
	end)

	t.test("schedule rotates and has days off", function()
		t.eq(SideBonds.spotFor(rosa, 1), "Art corner")
		t.eq(SideBonds.spotFor(rosa, 2), "Courtyard")
		t.eq(SideBonds.spotFor(rosa, 3), nil)
		t.eq(SideBonds.spotFor(rosa, 4), "Art corner")
	end)

	t.test("nobody shares a spot with anyone else on the same day", function()
		local Hangouts = require("../src/shared/Logic/Hangouts")
		for day = 1, 60 do
			local taken = {}
			for id, mate in Classmates do
				taken[Hangouts.spotFor(mate.hangouts, day)] = id
			end
			for id, def in Defs do
				local spot = SideBonds.spotFor(def, day)
				if spot then
					t.ok(
						taken[spot] == nil,
						string.format("day %d: %s and %s at %s", day, id, tostring(taken[spot]), spot)
					)
					taken[spot] = id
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
		t.eq(SideBonds.total(Defs, { Rosa = 2 }, "spDiscount"), 0)
		t.eq(SideBonds.total(Defs, { Rosa = 3 }, "spDiscount"), 1)
		t.eq(SideBonds.total(Defs, { Rosa = 5 }, "rushBoost"), 25)
		t.eq(SideBonds.total(Defs, { Rosa = 5 }, "statBonus", "Style"), 1)
		t.eq(SideBonds.total(Defs, { Rosa = 5 }, "statBonus", "Smarts"), 0)
		t.eq(SideBonds.total(Defs, {}, "statBonus", "Style"), 0)
		t.ok(SideBonds.has(Defs, { Rosa = 4 }, "title"))
		t.eq(SideBonds.title(Defs, { Rosa = 3 }), nil)
		t.eq(SideBonds.title(Defs, { Rosa = 4 }), "Rosa's Muse")
	end)

	t.test("everyone's whole story is reachable, best or worst replies", function()
		local dialogues = loadDialogues()
		local maxed = { Style = 5, Nerve = 5, Heart = 5, Smarts = 5 }
		for who, def in Defs do
			for _, best in { true, false } do
				local points, flags, day, hangouts = 0, {}, 1, 0
				local finaleSeen = false
				while not finaleSeen do
					hangouts += 1
					assert(hangouts < 40, "never finished")
					local rank = Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
					local pick =
						SideBonds.pick(def, ctx({ rank = rank, flags = flags, day = day, statRanks = maxed }))
					t.ok(pick.isHangout, who .. ": maxed stats never get held")
					points = Bonds.add(points, play(dialogues[pick.dialogue], best, who), 0)
					flags[SideBonds.seenFlag(pick.dialogue)] = true
					finaleSeen = pick.dialogue == def.finale
					local after = Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
					if not finaleSeen and SideBonds.finaleDue(def, after, flags) then
						play(dialogues[def.finale], best, who)
						flags[SideBonds.seenFlag(def.finale)] = true
						finaleSeen = true
					end
					day += 1
				end
				-- Persona-ish pacing: a handful of hangouts with good replies, more with poor ones.
				if best then
					t.ok(
						hangouts >= 6 and hangouts <= 9,
						who .. " best replies took " .. hangouts .. " hangouts"
					)
				else
					t.ok(hangouts <= 15, who .. " worst replies took " .. hangouts .. " hangouts")
				end
			end
		end
	end)

	t.test("validate catches broken data", function()
		local broken = table.clone(rosa)
		broken.story = { "RosaRank1", "Nope" }
		broken.schedule = { false, "Moon" }
		broken.gates = { { atRank = 0, stat = "Luck", need = 1, dialogue = "RosaNotYet" } }
		broken.perks = { [2] = { id = "flying", name = "Fly", text = "Fly", kind = "flying" } }
		local problems = table.concat(
			SideBonds.validate({ Rosa = broken }, loadDialogues(), Stats.Names, spotLabels(), Classmates),
			"\n"
		)
		t.ok(string.find(problems, "story beats") ~= nil, "beat count")
		t.ok(string.find(problems, "'Nope' is missing") ~= nil, "missing scene")
		t.ok(string.find(problems, "'Moon' isn't in the hub") ~= nil, "spot")
		t.ok(string.find(problems, "unknown stat 'Luck'") ~= nil, "stat")
		t.ok(string.find(problems, "kind the game doesn't know") ~= nil, "perk kind")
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
