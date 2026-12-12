local fs = require("@lune/fs")

local Hangouts = require("../src/shared/Logic/Hangouts")
local Dialogue = require("../src/shared/Logic/Dialogue")
local Bonds = require("../src/shared/Logic/Bonds")
local HangoutData = require("../src/shared/Data/Hangouts")
local Classmates = require("../src/shared/Data/Classmates")
local HubLayout = require("../src/shared/Data/HubLayout")

local DIALOGUE_DIR = "src/shared/Data/Dialogue"

local function loadDialogues()
	local all = {}
	for _, file in fs.readDir(DIALOGUE_DIR) do
		local name = string.match(file, "^(.+)%.luau$")
		if name then
			all[name] = require("../" .. DIALOGUE_DIR .. "/" .. name)
		end
	end
	return all
end

local function spotLabels()
	local labels = {}
	for _, spot in HubLayout.spots do
		labels[spot.label] = true
	end
	return labels
end

-- Plays a dialogue start to end, always picking the first visible option. Returns flags and Bond gained.
local function playThrough(def, flags)
	local step = Dialogue.begin(def, flags)
	local bond = {}
	local function add(s)
		for who, points in s.bond do
			bond[who] = (bond[who] or 0) + points
		end
	end
	add(step)
	local guard = 0
	while not step.session.done do
		guard += 1
		assert(guard < 100, "dialogue never ends")
		local view = Dialogue.view(def, step.session, step.flags)
		local nextStep
		if #view.options > 0 then
			nextStep = Dialogue.choose(def, step.session, step.flags, view.options[1].index)
		else
			nextStep = Dialogue.continue(def, step.session, step.flags)
		end
		step = nextStep
		add(step)
	end
	return step.flags, bond
end

return function(t)
	t.test("hangout data is valid", function()
		local problems = Hangouts.validate(HangoutData, Classmates, loadDialogues(), spotLabels())
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("Juno and Theo both have hangouts", function()
		t.ok(HangoutData.Juno ~= nil, "Juno")
		t.ok(HangoutData.Theo ~= nil, "Theo")
	end)

	t.test("validate catches missing dialogues and spots", function()
		local plans = { Juno = { chat = "Nope", metFlag = "metJuno", scenes = { "AlsoNope" } } }
		local problems = table.concat(Hangouts.validate(plans, Classmates, {}, {}), "\n")
		t.ok(string.find(problems, "chat dialogue"), "missing chat")
		t.ok(string.find(problems, "scene 'AlsoNope'"), "missing scene")
		t.ok(string.find(problems, "isn't in the hub"), "missing spot")
		local ghost = Hangouts.validate(
			{ Ghost = { chat = "x", metFlag = "m", scenes = {} } },
			Classmates,
			{},
			{}
		)
		t.ok(string.find(table.concat(ghost, "\n"), "not a classmate"), "unknown classmate")
	end)

	t.test("each chat sets its metFlag when played through", function()
		local dialogues = loadDialogues()
		for id, plan in HangoutData do
			local flags = playThrough(dialogues[plan.chat], {})
			t.ok(flags[plan.metFlag], id .. " chat sets " .. plan.metFlag)
		end
	end)

	t.test("classmates rotate through their spots by day", function()
		local spots = { "A", "B", "C" }
		t.eq(Hangouts.spotFor(spots, 1), "A")
		t.eq(Hangouts.spotFor(spots, 2), "B")
		t.eq(Hangouts.spotFor(spots, 3), "C")
		t.eq(Hangouts.spotFor(spots, 4), "A")
		t.eq(Hangouts.spotFor(spots, 0), "A", "bad day doesn't crash")
	end)

	t.test("outside After school, or before meeting, you get the chat", function()
		local plan = HangoutData.Juno
		t.eq(Hangouts.pick(plan, "Morning", { metJuno = true }).dialogue, "JunoIntro")
		t.eq(Hangouts.pick(plan, "Evening", { metJuno = true }).isHangout, false)
		local first = Hangouts.pick(plan, "AfterSchool", {})
		t.eq(first.dialogue, "JunoIntro", "meet her first")
		t.eq(first.isHangout, false, "meeting doesn't use the block")
	end)

	t.test("hangout scenes play in order, then the last one repeats", function()
		local plan = { chat = "Chat", metFlag = "met", scenes = { "S1", "S2" } }
		local flags = { met = true }
		local a = Hangouts.pick(plan, "AfterSchool", flags)
		t.eq(a.dialogue, "S1")
		t.ok(a.isHangout)
		flags[Hangouts.seenFlag("S1")] = true
		t.eq(Hangouts.pick(plan, "AfterSchool", flags).dialogue, "S2")
		flags[Hangouts.seenFlag("S2")] = true
		t.eq(Hangouts.pick(plan, "AfterSchool", flags).dialogue, "S2")
	end)

	t.test("seen flags are valid dialogue flag names", function()
		for _, plan in HangoutData do
			for _, scene in plan.scenes do
				local flag = Hangouts.seenFlag(scene)
				t.ok(Dialogue.flagsFromSave({ [flag] = true })[flag], flag)
			end
		end
	end)

	t.test("range check", function()
		t.ok(Hangouts.inRange(3, 0, 4))
		t.ok(Hangouts.inRange(0, 0, Hangouts.TALK_RANGE))
		t.ok(not Hangouts.inRange(Hangouts.TALK_RANGE, 1, 0))
	end)

	t.test("meeting plus every hangout scene gives each classmate a Bond rank up", function()
		local dialogues = loadDialogues()
		for id, plan in HangoutData do
			local flags, bond = playThrough(dialogues[plan.chat], {})
			local points = bond[id] or 0
			for _, scene in plan.scenes do
				local pick = Hangouts.pick(plan, "AfterSchool", flags)
				t.eq(pick.dialogue, scene)
				local gained
				flags, gained = playThrough(dialogues[pick.dialogue], flags)
				flags[Hangouts.seenFlag(scene)] = true
				t.ok((gained[id] or 0) >= 6, scene .. " gives real Bond")
				points += gained[id] or 0
			end
			t.ok(Bonds.rankFor(points) >= 2, id .. " reaches at least rank 2, got " .. points)
		end
	end)
end
