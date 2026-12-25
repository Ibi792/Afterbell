local Story = require("../src/shared/Logic/Story")
local Worlds = require("../src/shared/Data/Worlds")
local Classmates = require("../src/shared/Data/Classmates")
local Dialogue = require("../src/shared/Logic/Dialogue")

local function loadDialogue(id)
	return require("../src/shared/Data/Dialogue/" .. id)
end

-- Every flag a dialogue can set, from any node or option.
local function flagsSet(def)
	local out = {}
	for _, node in def.nodes do
		for _, f in (node.effects and node.effects.setFlags) or {} do
			out[f] = true
		end
		for _, option in node.options or {} do
			for _, f in (option.effects and option.effects.setFlags) or {} do
				out[f] = true
			end
		end
	end
	return out
end

return function(t)
	t.test("cleared worlds round-trip through the attribute string", function()
		t.eq(Story.encodeCleared({}), "")
		t.eq(Story.encodeCleared({ [3] = true, [1] = true, [2] = false }), "1,3")
		local back = Story.decodeCleared("1,3")
		t.ok(back[1] and back[3] and not back[2])
		t.eq(next(Story.decodeCleared(nil)), nil)
		t.eq(next(Story.decodeCleared("")), nil)
		local junk = Story.decodeCleared("x,2,,y")
		t.ok(junk[2] and next(junk, 2) == nil)
	end)

	t.test("each crewmate is greyed out until their own Hollow falls", function()
		t.eq(Story.hollowWorld(Worlds, "Juno"), 1)
		t.eq(Story.hollowWorld(Worlds, "Priya"), 2)
		t.eq(Story.hollowWorld(Worlds, "Theo"), 3)
		t.eq(Story.hollowWorld(Worlds, "Rosa"), nil)
		t.ok(Story.greyedOut(Worlds, "Juno", {}))
		t.ok(not Story.greyedOut(Worlds, "Juno", { [1] = true }))
		t.ok(Story.greyedOut(Worlds, "Theo", { [1] = true, [2] = true }))
		t.ok(not Story.greyedOut(Worlds, "Theo", { [3] = true }))
		t.ok(not Story.greyedOut(Worlds, "Rosa", {}), "no Hollow, never grey")
	end)

	t.test("every world is built from a real classmate", function()
		for _, w in Worlds do
			t.ok(Classmates[w.from] ~= nil, w.name .. " from " .. tostring(w.from))
		end
	end)

	t.test("drain keeps brightness and takes color away", function()
		local red = Story.drain({ 255, 0, 0 }, 1)
		t.eq(red[1], red[2])
		t.eq(red[2], red[3])
		local none = Story.drain({ 200, 100, 50 }, 0)
		t.eq(none[1], 200)
		t.eq(none[3], 50)
		local part = Story.drain({ 200, 100, 50 })
		t.ok(part[1] < 200 and part[3] > 50, "moved toward grey")
		t.ok(part[1] > part[3], "still a little warm")
		local grey = Story.drain({ 120, 120, 120 })
		t.eq(grey[1], 120)
	end)

	t.test("the first beat plays once the Echo is picked, then never again", function()
		t.eq(Story.nextBeat({}, false), nil, "not before the pick")
		local beat = Story.nextBeat({}, true)
		t.ok(beat ~= nil)
		t.eq(beat.dialogue, "JunoHeardIt")
		t.eq(Story.nextBeat({ [beat.id] = true }, true), nil)
	end)

	t.test("every beat's dialogue exists, is valid, and sets the beat's flag", function()
		local seen = {}
		for _, beat in Story.BEATS do
			t.ok(not seen[beat.id], "unique id " .. beat.id)
			seen[beat.id] = true
			local def = loadDialogue(beat.dialogue)
			t.eq(def.id, beat.dialogue)
			local problems = Dialogue.validate(def, Classmates)
			t.eq(#problems, 0, table.concat(problems, "; "))
			t.ok(flagsSet(def)[beat.id], beat.dialogue .. " sets " .. beat.id)
		end
	end)

	t.test("the Act 1 ending waits for The Critic and for the first beat", function()
		local seen = { storyHeardIt = true, storyJukebox = true, storyMemo = true }
		t.eq(Story.nextBeat(seen, true, { [1] = true, [2] = true }), nil, "not before world 3")
		local beat = Story.nextBeat(seen, true, { [3] = true })
		t.ok(beat ~= nil)
		t.eq(beat.dialogue, "TheBadge")
		t.eq(Story.nextBeat({}, true, { [3] = true }).id, "storyHeardIt", "in order")
		t.ok(Story.anyLeft(seen))
		seen.storyBadge = true
		t.ok(not Story.anyLeft(seen))
		t.eq(Story.nextBeat(seen, true, { [3] = true }), nil)
	end)

	t.test("a scene plays after the first and second Hollows fall, in order", function()
		local seen = { storyHeardIt = true }
		t.eq(Story.nextBeat(seen, true, {}), nil, "nothing before a boss")
		local one = Story.nextBeat(seen, true, { [1] = true })
		t.ok(one ~= nil)
		t.eq(one.dialogue, "AfterJukebox")
		seen[one.id] = true
		t.eq(Story.nextBeat(seen, true, { [1] = true }), nil, "world 2's waits for its boss")
		local two = Story.nextBeat(seen, true, { [1] = true, [2] = true })
		t.ok(two ~= nil)
		t.eq(two.dialogue, "HalesMemo")
		seen[two.id] = true
		t.eq(Story.nextBeat(seen, true, { [1] = true, [2] = true }), nil)
	end)

	t.test("an old save with every world cleared gets the scenes in story order", function()
		local seen = {}
		local order = {}
		local all = { [1] = true, [2] = true, [3] = true }
		local beat = Story.nextBeat(seen, true, all)
		while beat do
			table.insert(order, beat.dialogue)
			seen[beat.id] = true
			beat = Story.nextBeat(seen, true, all)
		end
		t.eq(table.concat(order, ","), "JunoHeardIt,AfterJukebox,HalesMemo,TheBadge")
		t.ok(not Story.anyLeft(seen))
	end)

	t.test("saves that already saw the Act 1 ending skip the in-between scenes", function()
		local seen = { storyHeardIt = true, storyBadge = true }
		local all = { [1] = true, [2] = true, [3] = true }
		t.eq(Story.nextBeat(seen, true, all), nil, "the story never runs backwards")
		t.ok(not Story.anyLeft(seen), "the server can stop watching")
	end)

	t.test("in-between scenes keep to the house style", function()
		for _, id in { "AfterJukebox", "HalesMemo" } do
			local def = loadDialogue(id)
			local options, silly = 0, 0
			for _, node in def.nodes do
				for _, option in node.options or {} do
					options += 1
					if option.silly then
						silly += 1
					end
				end
			end
			t.ok(options >= 4, id .. " has real choices")
			t.ok(silly >= 1 and silly * 2 <= options, id .. " has a silly option, but not too many")
		end
	end)

	t.test("boss beats point at real worlds", function()
		for _, beat in Story.BEATS do
			if beat.after == "boss" then
				local found = false
				for _, w in Worlds do
					found = found or w.id == beat.world
				end
				t.ok(found, beat.id .. " world " .. tostring(beat.world))
			end
		end
	end)
end
