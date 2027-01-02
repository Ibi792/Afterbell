local Story = require("../src/shared/Logic/Story")
local Worlds = require("../src/shared/Data/Worlds")
local Classmates = require("../src/shared/Data/Classmates")
local SideBondDefs = require("../src/shared/Data/SideBonds")
local StoryCast = require("../src/shared/Data/StoryCast")
local Bonds = require("../src/shared/Logic/Bonds")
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

	t.test("every world is built from a real classmate, or a real townsperson for town worlds", function()
		for _, w in Worlds do
			-- Town worlds come from a side Bond person, or someone from the story cast (Ms. Hale).
			local real = if w.town
				then SideBondDefs[w.from] ~= nil or StoryCast[w.from] ~= nil
				else Classmates[w.from] ~= nil
			t.ok(real, w.name .. " from " .. tostring(w.from))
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
		t.ok(Story.anyLeft(seen), "Act 2 still waits")
		t.eq(Story.nextBeat(seen, true, { [3] = true }), nil)
		seen.storyArcade = true
		t.ok(Story.anyLeft(seen), "the arcade's comeback still waits")
		seen.storyArcadeBack = true
		t.ok(Story.anyLeft(seen), "the library scene still waits")
		seen.storyLibrary = true
		t.ok(Story.anyLeft(seen), "the library's comeback still waits")
		seen.storyLibraryBack = true
		t.ok(Story.anyLeft(seen), "the lake scene still waits")
		seen.storyLake = true
		t.ok(Story.anyLeft(seen), "Lakeday coming back still waits")
		seen.storyLakeBack = true
		t.ok(Story.anyLeft(seen), "Ms. Hale's scene still waits")
		seen.storyHale = true
		t.ok(Story.anyLeft(seen), "Ms. Hale coming back still waits")
		seen.storyHaleBack = true
		t.ok(Story.anyLeft(seen), "Act 3's opener still waits")
		seen.storyPale = true
		t.ok(Story.anyLeft(seen), "the rally scenes still wait")
		for _, beat in Story.BEATS do
			seen[beat.id] = true
		end
		t.ok(not Story.anyLeft(seen))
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
		t.ok(Story.anyLeft(seen), "the Act 2 opener waits for tomorrow")
	end)

	t.test("saves that already saw the Act 1 ending skip the in-between scenes", function()
		local seen = { storyHeardIt = true, storyBadge = true }
		local all = { [1] = true, [2] = true, [3] = true }
		t.eq(Story.nextBeat(seen, true, all), nil, "the story never runs backwards")
		seen.storyArcade = true
		t.ok(Story.anyLeft(seen), "the arcade lighting back up waits for world 4")
		seen.storyArcadeBack = true
		t.ok(Story.anyLeft(seen), "the library scene waits for the next day")
		seen.storyLibrary = true
		t.ok(Story.anyLeft(seen), "the library reopening waits for world 5")
		seen.storyLibraryBack = true
		t.ok(Story.anyLeft(seen), "the lake scene waits for the next day")
		seen.storyLake = true
		t.ok(Story.anyLeft(seen), "Lakeday coming back waits for world 6")
		seen.storyLakeBack = true
		t.ok(Story.anyLeft(seen), "Ms. Hale's scene waits for the next day")
		seen.storyHale = true
		t.ok(Story.anyLeft(seen), "Ms. Hale coming back waits for world 7")
		seen.storyHaleBack = true
		t.ok(Story.anyLeft(seen), "Act 3's opener waits for the next day")
		seen.storyPale = true
		t.ok(Story.anyLeft(seen), "the rally scenes wait for Bond ranks")
		for _, beat in Story.BEATS do
			if beat.after == "rally" then
				seen[beat.id] = true
			end
		end
		t.ok(Story.anyLeft(seen), "Saturday night waits for its button")
		seen.storySaturday = true
		t.ok(Story.anyLeft(seen), "the finale waits for world 8's boss")
		seen.storyFinale = true
		t.ok(not Story.anyLeft(seen), "the server can stop watching")
	end)

	t.test("in-between scenes keep to the house style", function()
		for _, id in
			{
				"AfterJukebox",
				"HalesMemo",
				"ArcadeGoesDark",
				"ArcadeLightsUp",
				"LibraryOnTheList",
				"LibraryReopens",
				"LakeGoesStill",
				"LakedayIsBack",
				"HalesHollow",
				"HaleComesBack",
				"OneQuietNight",
				"TheQuietDesk",
			}
		do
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
	t.test("Grandpa Joe and Pip grey out after the Jukebox scene, until their Bond hits rank 3", function()
		local before = { storyHeardIt = true }
		local after = { storyHeardIt = true, storyJukebox = true }
		for _, who in { "Joe", "Pip" } do
			t.ok(not Story.townGreyedOut(who, {}, {}), who .. " not grey on a new save")
			t.ok(not Story.townGreyedOut(who, before, {}), who .. " not grey before the Jukebox scene")
			t.ok(Story.townGreyedOut(who, after, {}), who .. " grey after it")
			t.ok(Story.townGreyedOut(who, after, { [who] = 2 }), who .. " still grey at rank 2")
			t.ok(not Story.townGreyedOut(who, after, { [who] = 3 }), who .. " back at rank 3")
			t.ok(not Story.townGreyedOut(who, after, { [who] = 5 }), who .. " stays back")
		end
		t.ok(Story.townGreyedOut("Joe", after, { Pip = 4 }), "only your Bond with them counts")
		t.ok(not Story.townGreyedOut("Rosa", after, {}), "everyone else keeps their color")
		t.ok(not Story.townGreyedOut("Hollis", after, {}), "Hollis waits for Act 2")
	end)

	t.test("saves that skipped the Jukebox scene still see the town grey", function()
		local seen = { storyHeardIt = true, storyBadge = true }
		t.ok(Story.happened("storyJukebox", seen))
		t.ok(Story.townGreyedOut("Joe", seen, {}))
		t.ok(Story.townGreyedOut("Pip", seen, { Pip = 1 }))
	end)

	t.test("a rank 1 Bond (no points yet) never brings anyone back", function()
		t.ok(Bonds.rankFor(0, Bonds.SLICE_MAX_RANK) < 3)
		for _, person in Story.TOWNSFOLK do
			t.ok(person.backAt == nil or person.backAt > Bonds.rankFor(0, Bonds.SLICE_MAX_RANK), person.id)
		end
	end)

	t.test("every townsperson is a real side Bond and waits on a real beat", function()
		for _, person in Story.TOWNSFOLK do
			t.ok(SideBondDefs[person.id] ~= nil, person.id .. " is a side Bond")
			t.ok(Story.hollowWorld(Worlds, person.id) == nil, person.id .. " is not a crewmate")
			local found = false
			for _, beat in Story.BEATS do
				found = found or beat.id == person.after
			end
			t.ok(found, person.id .. " waits on " .. person.after)
			t.ok((person.backAt == nil) ~= (person.backWorld == nil), person.id .. " has one way back")
			if person.backAt then
				t.ok(
					person.backAt >= 1 and person.backAt <= Bonds.SLICE_MAX_RANK,
					person.id .. " can come back in the slice"
				)
			end
		end
	end)

	t.test("StorySeen round-trips and lists beats in story order", function()
		t.eq(Story.encodeSeen({}), "")
		t.eq(
			Story.encodeSeen({ storyJukebox = true, storyHeardIt = true, junk = true }),
			"storyHeardIt,storyJukebox"
		)
		t.eq(
			Story.encodeSeen({ storyHeardIt = true, storyBadge = true }),
			"storyHeardIt,storyJukebox,storyMemo,storyBadge",
			"skipped beats count as happened"
		)
		local back = Story.decodeSeen("storyHeardIt,storyJukebox")
		t.ok(back.storyHeardIt and back.storyJukebox and not back.storyBadge)
		t.eq(next(Story.decodeSeen(nil)), nil)
		t.eq(next(Story.decodeSeen("")), nil)
	end)

	t.test("the Act 2 opener plays the day after the Act 1 ending, not the same day", function()
		local seen = { storyHeardIt = true, storyJukebox = true, storyMemo = true, storyBadge = true }
		local all = { [1] = true, [2] = true, [3] = true }
		t.eq(Story.nextBeat(seen, true, all), nil, "no clock, no Act 2")
		t.eq(Story.nextBeat(seen, true, all, { day = 9, seenOn = { storyBadge = 9 } }), nil, "same day")
		t.eq(Story.nextBeat(seen, true, all, { day = 9, seenOn = {} }), nil, "no day noted yet")
		local beat = Story.nextBeat(seen, true, all, { day = 10, seenOn = { storyBadge = 9 } })
		t.ok(beat ~= nil)
		t.eq(beat.id, "storyArcade")
		t.eq(beat.dialogue, "ArcadeGoesDark")
		t.eq(
			Story.nextBeat(seen, true, all, { day = 30, seenOn = { storyBadge = 9 } }).id,
			"storyArcade",
			"or later"
		)
		t.eq(
			Story.nextBeat(seen, false, all, { day = 10, seenOn = { storyBadge = 9 } }),
			nil,
			"needs an Echo"
		)
		seen.storyArcade = true
		t.eq(Story.nextBeat(seen, true, all, { day = 10, seenOn = { storyBadge = 9 } }), nil, "plays once")
		t.ok(Story.anyLeft(seen), "world 4's scene is still ahead")
	end)

	t.test("the Act 2 opener never jumps ahead of the Act 1 ending", function()
		local seen = { storyHeardIt = true, storyJukebox = true, storyMemo = true }
		local clock = { day = 50, seenOn = { storyHeardIt = 1 } }
		t.eq(Story.nextBeat(seen, true, { [1] = true, [2] = true }, clock), nil)
	end)

	t.test("nextDay beats wait on a real, earlier beat", function()
		for i, beat in Story.BEATS do
			if beat.after == "nextDay" then
				local found = false
				for j = 1, i - 1 do
					found = found or Story.BEATS[j].id == beat.beat
				end
				t.ok(found, beat.id .. " waits on an earlier beat " .. tostring(beat.beat))
			end
		end
	end)

	t.test("stamp notes today for beats that happened, and keeps older days", function()
		local seen = { storyHeardIt = true, storyBadge = true }
		local days, changed = Story.stamp(seen, { storyHeardIt = 2 }, 7)
		t.ok(changed)
		t.eq(days.storyHeardIt, 2, "keeps the old day")
		t.eq(days.storyBadge, 7)
		t.eq(days.storyJukebox, 7, "skipped beats count as happened")
		t.eq(days.storyArcade, nil, "not yet")
		local again, changedAgain = Story.stamp(seen, days, 8)
		t.ok(not changedAgain)
		t.eq(again.storyBadge, 7, "never moves forward")
	end)

	t.test("an old save that saw the badge before days were kept gets Act 2 the next day", function()
		local seen = { storyHeardIt = true, storyJukebox = true, storyMemo = true, storyBadge = true }
		local all = { [1] = true, [2] = true, [3] = true }
		local days = Story.stamp(seen, {}, 14)
		t.eq(Story.nextBeat(seen, true, all, { day = 14, seenOn = days }), nil)
		t.eq(Story.nextBeat(seen, true, all, { day = 15, seenOn = days }).id, "storyArcade")
	end)

	t.test("the story save section cleans bad days", function()
		t.eq(next(Story.fromSave(nil).seenOn), nil)
		t.eq(next(Story.fromSave({ seenOn = "x" }).seenOn), nil)
		local clean = Story.fromSave({
			seenOn = {
				storyBadge = 4,
				storyMemo = 0,
				storyJukebox = 2.5,
				storyHeardIt = "3",
				[5] = 2,
				nan = 0 / 0,
			},
		})
		t.eq(clean.seenOn.storyBadge, 4)
		t.eq(clean.seenOn.storyMemo, nil)
		t.eq(clean.seenOn.storyJukebox, nil)
		t.eq(clean.seenOn.storyHeardIt, nil)
		t.eq(clean.seenOn.nan, nil)
	end)

	t.test("Mr. Hollis greys out when Act 2 opens, until his world is cleared", function()
		local before = { storyHeardIt = true, storyBadge = true }
		local after = { storyHeardIt = true, storyBadge = true, storyArcade = true }
		t.ok(not Story.townGreyedOut("Hollis", before, {}, {}), "not before the arcade scene")
		t.ok(Story.townGreyedOut("Hollis", after, {}, {}), "grey after it")
		t.ok(Story.townGreyedOut("Hollis", after, { Hollis = 5 }, {}), "a maxed Bond alone doesn't do it")
		t.ok(Story.townGreyedOut("Hollis", after, {}, { [1] = true, [2] = true, [3] = true }))
		t.ok(not Story.townGreyedOut("Hollis", after, {}, { [4] = true }), "back once world 4 falls")
		t.ok(Story.townGreyedOut("Hollis", after, {}), "no cleared list means still grey")
		t.ok(Story.townGreyedOut("Joe", after, {}, { [4] = true }), "world 4 is only his")
	end)

	t.test("a townsperson's world is real and built from them, and never greys the crew", function()
		local waiting = {}
		for _, person in Story.TOWNSFOLK do
			if person.backWorld then
				local w = Worlds[person.backWorld]
				if w == nil then
					-- Only the next world to build may be missing (it's on the backlog), and only one person
					-- can be waiting on it.
					t.eq(person.backWorld, #Worlds + 1, person.id .. "'s world is the next one to build")
					t.ok(not waiting[person.backWorld], "one person per unbuilt world")
					waiting[person.backWorld] = true
				else
					t.eq(w.from, person.id, "built from " .. person.id)
					t.eq(w.town, true, w.name .. " is a town world")
				end
			end
		end
		for _, w in Worlds do
			if w.town then
				t.ok(
					SideBondDefs[w.from] ~= nil or StoryCast[w.from] ~= nil,
					w.name .. " comes from a side Bond person or the story cast"
				)
				t.eq(Story.hollowWorld(Worlds, w.from), nil, "no crew Hollow for " .. w.from)
			end
		end
		t.ok(not Story.greyedOut(Worlds, "Juno", { [1] = true }), "world 4 still up doesn't grey Juno")
	end)

	t.test("hubLook shows, hides and darkens by story", function()
		local none = Story.hubLook({}, {})
		t.ok(none.visible and not none.dark, "untagged parts never change")
		local sign = { showAfter = "storyArcade" }
		t.ok(not Story.hubLook(sign, {}).visible)
		t.ok(Story.hubLook(sign, { storyArcade = true }).visible)
		local lights = { darkAfter = "storyArcade" }
		t.ok(not Story.hubLook(lights, { storyBadge = true }).dark)
		local dark = Story.hubLook(lights, { storyArcade = true })
		t.ok(dark.dark and dark.visible)
	end)

	t.test("the arcade lights back up once Closing Time falls", function()
		local seen = { storyHeardIt = true, storyBadge = true, storyArcade = true }
		local lights = { darkAfter = "storyArcade", lightWorld = 4 }
		local sold = { showAfter = "storyArcade", lightWorld = 4 }
		t.ok(Story.hubLook(lights, seen, { [1] = true, [2] = true, [3] = true }).dark, "dark until world 4")
		t.ok(Story.hubLook(sold, seen, {}).visible, "SOLD banner up until world 4")
		local back = { [4] = true }
		local on = Story.hubLook(lights, seen, back)
		t.ok(on.visible and not on.dark, "lights back on")
		t.ok(not Story.hubLook(sold, seen, back).visible, "SOLD banner comes down")
		t.ok(Story.hubLook(lights, seen).dark, "no cleared list means still dark")
		-- A save that somehow cleared world 4 before the Act 2 opener: nothing changes on the arcade.
		local early = Story.hubLook(lights, { storyBadge = true }, back)
		t.ok(early.visible and not early.dark)
		t.ok(not Story.hubLook(sold, { storyBadge = true }, back).visible)

		local bleeps = { quietAfter = "storyArcade", lightWorld = 4 }
		t.ok(not Story.quiet(bleeps, { storyBadge = true }, {}), "bleeps play before Act 2")
		t.ok(Story.quiet(bleeps, seen, {}), "quiet in Act 2")
		t.ok(not Story.quiet(bleeps, seen, back), "bleeps back after world 4")
		t.ok(Story.quiet({ quietAfter = "storyArcade" }, seen, back), "spots without lightWorld stay quiet")
		t.ok(not Story.quiet({}, seen, back), "untagged spots never go quiet")
	end)

	t.test("Mr. Hollis's scene plays back in the hub after world 4", function()
		local seen = { storyHeardIt = true, storyBadge = true, storyArcade = true }
		local clock = { day = 20, seenOn = { storyBadge = 10, storyArcade = 11 } }
		t.eq(
			Story.nextBeat(seen, true, { [1] = true, [2] = true, [3] = true }, clock),
			nil,
			"waits for world 4"
		)
		local beat = Story.nextBeat(seen, true, { [1] = true, [2] = true, [3] = true, [4] = true }, clock)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyArcadeBack")
		t.eq((beat :: any).dialogue, "ArcadeLightsUp")
		local def = loadDialogue("ArcadeLightsUp")
		local flags = def.nodes["end"].effects.setFlags
		t.eq(flags[1], "storyArcadeBack", "the last node sets the beat's flag")
		t.ok(table.find(def.cast, "Hollis") ~= nil)
		seen.storyArcadeBack = true
		t.ok(not Story.townGreyedOut("Hollis", seen, {}, { [4] = true }), "Hollis has his color back")
	end)

	t.test("dim turns lights off: greyer and darker", function()
		local pink = Story.dim({ 255, 90, 170 })
		for i = 1, 3 do
			t.ok(pink[i] >= 0 and pink[i] <= 255)
		end
		t.ok(pink[1] < 255 * 0.5, "darker")
		t.ok(math.abs(pink[1] - pink[2]) < 165 * 0.5, "less color")
		t.eq(Story.dim({ 0, 0, 0 })[1], 0)
	end)

	t.test("story-tagged decor and ambience point at real beats", function()
		local Decor = require("../src/shared/Data/Decor")
		local Ambience = require("../src/shared/Data/Ambience")
		local ids = {}
		for _, beat in Story.BEATS do
			ids[beat.id] = true
		end
		local shown, darkened = 0, 0
		for _, p in Decor.placements do
			if p.showAfter then
				shown += 1
				t.ok(ids[p.showAfter], p.kit .. " showAfter " .. p.showAfter)
			end
			if p.darkAfter then
				darkened += 1
				t.ok(ids[p.darkAfter], p.kit .. " darkAfter " .. p.darkAfter)
			end
		end
		t.ok(shown >= 1 and darkened >= 1, "the arcade changes in Act 2")
		for _, spot in Ambience do
			if spot.quietAfter then
				t.ok(ids[spot.quietAfter], spot.sound .. " quietAfter " .. spot.quietAfter)
			end
		end
	end)

	t.test("the SOLD banner hangs on the arcade's front", function()
		local Decor = require("../src/shared/Data/Decor")
		local arcade, sold
		for _, p in Decor.placements do
			if p.kit == "ArcadeFront" then
				arcade = p
			elseif p.kit == "StillwaterSold" then
				sold = p
			end
		end
		t.ok(arcade ~= nil and sold ~= nil)
		t.eq(sold.x, arcade.x)
		t.eq(sold.z, arcade.z)
		t.eq(sold.zone, arcade.zone)
		t.eq(arcade.darkAfter, "storyArcade")
		t.eq(sold.showAfter, "storyArcade")
		t.eq(arcade.lightWorld, 4, "the arcade lights back up after The Dark Arcade")
		t.eq(sold.lightWorld, 4, "the SOLD banner comes down after The Dark Arcade")
	end)

	t.test("the library scene plays the day after the arcade lights back up", function()
		local seen = { storyHeardIt = true, storyBadge = true, storyArcade = true, storyArcadeBack = true }
		local all = { [1] = true, [2] = true, [3] = true, [4] = true }
		t.eq(Story.nextBeat(seen, true, all), nil, "no clock, no scene")
		t.eq(
			Story.nextBeat(seen, true, all, { day = 20, seenOn = { storyArcadeBack = 20 } }),
			nil,
			"not the same day"
		)
		local beat = Story.nextBeat(seen, true, all, { day = 21, seenOn = { storyArcadeBack = 20 } })
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyLibrary")
		t.eq((beat :: any).dialogue, "LibraryOnTheList")
		local def = loadDialogue("LibraryOnTheList")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyLibrary", "the last node sets the beat's flag")
		t.ok(table.find(def.cast, "Okafor") ~= nil)
		t.ok(table.find(def.cast, "Priya") ~= nil)
		-- A save stuck before world 4 never gets it, however many days go by.
		local early = { storyHeardIt = true, storyBadge = true, storyArcade = true }
		t.eq(
			Story.nextBeat(
				early,
				true,
				{ [1] = true, [2] = true, [3] = true },
				{ day = 99, seenOn = { storyArcade = 11 } }
			),
			nil
		)
		seen.storyLibrary = true
		t.eq(
			Story.nextBeat(seen, true, all, { day = 21, seenOn = { storyArcadeBack = 20 } }),
			nil,
			"plays once"
		)
	end)

	t.test("Ms. Okafor greys out after the library scene, until world 5 is cleared", function()
		local before = { storyHeardIt = true, storyBadge = true, storyArcade = true, storyArcadeBack = true }
		local after = table.clone(before)
		after.storyLibrary = true
		local four = { [1] = true, [2] = true, [3] = true, [4] = true }
		t.ok(not Story.townGreyedOut("Okafor", {}, {}, {}), "not on a new save")
		t.ok(not Story.townGreyedOut("Okafor", before, {}, four), "not before the scene")
		t.ok(Story.townGreyedOut("Okafor", after, {}, four), "grey after it")
		t.ok(Story.townGreyedOut("Okafor", after, { Okafor = 5 }, four), "a maxed Bond alone doesn't do it")
		t.ok(not Story.townGreyedOut("Okafor", after, {}, { [5] = true }), "back once world 5 falls")
		t.ok(not Story.townGreyedOut("Hollis", after, {}, four), "Hollis keeps his color")
	end)

	t.test("the closing sign stands by the book cart until world 5 falls", function()
		local Decor = require("../src/shared/Data/Decor")
		local cart, sign
		for _, p in Decor.placements do
			if p.kit == "BookCart" then
				cart = p
			elseif p.kit == "LibraryClosing" then
				sign = p
			end
		end
		t.ok(cart ~= nil and sign ~= nil)
		t.eq(sign.zone, cart.zone)
		t.ok(math.abs(sign.x - cart.x) < 8 and math.abs(sign.z - cart.z) < 3, "right next to the cart")
		t.eq(sign.showAfter, "storyLibrary")
		t.eq(sign.lightWorld, 5)
		local seen = { storyHeardIt = true, storyBadge = true, storyLibrary = true }
		t.ok(not Story.hubLook(sign, { storyBadge = true }, {}).visible, "not there before the scene")
		t.ok(Story.hubLook(sign, seen, { [4] = true }).visible, "there after it")
		t.ok(not Story.hubLook(sign, seen, { [5] = true }).visible, "gone after world 5")
	end)

	t.test("Ms. Okafor's scene plays back in the hub after world 5", function()
		local seen = { storyHeardIt = true, storyBadge = true, storyArcade = true, storyArcadeBack = true }
		seen.storyLibrary = true
		local clock = {
			day = 30,
			seenOn = { storyBadge = 10, storyArcade = 11, storyArcadeBack = 20, storyLibrary = 21 },
		}
		local four = { [1] = true, [2] = true, [3] = true, [4] = true }
		t.eq(Story.nextBeat(seen, true, four, clock), nil, "waits for world 5")
		local five = table.clone(four)
		five[5] = true
		local beat = Story.nextBeat(seen, true, five, clock)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyLibraryBack")
		t.eq((beat :: any).dialogue, "LibraryReopens")
		local def = loadDialogue("LibraryReopens")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyLibraryBack", "the last node sets the beat's flag")
		t.ok(table.find(def.cast, "Okafor") ~= nil)
		seen.storyLibraryBack = true
		t.eq(Story.nextBeat(seen, true, five, clock), nil, "plays once")
		t.ok(not Story.townGreyedOut("Okafor", seen, {}, five), "Ms. Okafor has her color back")
	end)
	t.test("the lake scene plays the day after the library reopens", function()
		local seen = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
		}
		local five = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }
		t.eq(Story.nextBeat(seen, true, five), nil, "no clock, no scene")
		t.eq(
			Story.nextBeat(seen, true, five, { day = 30, seenOn = { storyLibraryBack = 30 } }),
			nil,
			"not the same day"
		)
		local beat = Story.nextBeat(seen, true, five, { day = 31, seenOn = { storyLibraryBack = 30 } })
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyLake")
		t.eq((beat :: any).dialogue, "LakeGoesStill")
		local def = loadDialogue("LakeGoesStill")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyLake", "the last node sets the beat's flag")
		for _, who in { "Lim", "Okafor", "Juno" } do
			t.ok(table.find(def.cast, who) ~= nil, who .. " is in the scene")
		end
		-- A save stuck before world 5 never gets it, however many days go by.
		local early = table.clone(seen)
		early.storyLibraryBack = nil
		t.eq(
			Story.nextBeat(
				early,
				true,
				{ [1] = true, [2] = true, [3] = true, [4] = true },
				{ day = 99, seenOn = { storyLibrary = 21 } }
			),
			nil
		)
		seen.storyLake = true
		t.eq(
			Story.nextBeat(seen, true, five, { day = 31, seenOn = { storyLibraryBack = 30 } }),
			nil,
			"plays once"
		)
	end)

	t.test("Mrs. Lim greys out after the lake scene, until world 6 is cleared", function()
		local before = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
		}
		local after = table.clone(before)
		after.storyLake = true
		local five = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }
		t.ok(not Story.townGreyedOut("Lim", {}, {}, {}), "not on a new save")
		t.ok(not Story.townGreyedOut("Lim", before, {}, five), "not before the scene")
		t.ok(Story.townGreyedOut("Lim", after, {}, five), "grey after it")
		t.ok(Story.townGreyedOut("Lim", after, { Lim = 5 }, five), "a maxed Bond alone doesn't do it")
		local six = table.clone(five)
		six[6] = true
		t.ok(not Story.townGreyedOut("Lim", after, {}, six), "back once world 6 falls")
		t.ok(not Story.townGreyedOut("Okafor", after, {}, five), "Ms. Okafor keeps her color")
	end)

	t.test("the Lakeday sign stands by the lunch counter until world 6 falls", function()
		local Decor = require("../src/shared/Data/Decor")
		local counter, sign
		for _, p in Decor.placements do
			if p.kit == "LunchCounter" then
				counter = p
			elseif p.kit == "LakedayCancelled" then
				sign = p
			end
		end
		t.ok(counter ~= nil and sign ~= nil)
		t.eq(sign.zone, counter.zone)
		-- The counter is about 10 wide and the sign about 3, so it stands just past the counter's end.
		local dx = math.abs(sign.x - counter.x)
		t.ok(
			dx > 6.7 and dx < 11 and math.abs(sign.z - counter.z) < 3,
			"right next to the counter, not in it"
		)
		t.eq(sign.showAfter, "storyLake")
		t.eq(sign.lightWorld, 6)
		local seen = { storyHeardIt = true, storyBadge = true, storyLake = true }
		t.ok(not Story.hubLook(sign, { storyBadge = true }, {}).visible, "not there before the scene")
		t.ok(Story.hubLook(sign, seen, { [5] = true }).visible, "there after it")
		t.ok(not Story.hubLook(sign, seen, { [6] = true }).visible, "gone after world 6")
	end)

	t.test("Lakeday comes back in the hub after world 6", function()
		local seen = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
		}
		local clock = {
			day = 40,
			seenOn = {
				storyBadge = 10,
				storyArcade = 11,
				storyArcadeBack = 20,
				storyLibrary = 21,
				storyLibraryBack = 30,
				storyLake = 31,
			},
		}
		local five = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true }
		t.eq(Story.nextBeat(seen, true, five, clock), nil, "waits for world 6")
		local six = table.clone(five)
		six[6] = true
		local beat = Story.nextBeat(seen, true, six, clock)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyLakeBack")
		t.eq((beat :: any).dialogue, "LakedayIsBack")
		local def = loadDialogue("LakedayIsBack")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyLakeBack", "the last node sets the beat's flag")
		for _, who in { "Lim", "Okafor", "Juno" } do
			t.ok(table.find(def.cast, who) ~= nil, who .. " is in the scene")
		end
		seen.storyLakeBack = true
		t.eq(Story.nextBeat(seen, true, six, clock), nil, "plays once")
		t.ok(not Story.townGreyedOut("Lim", seen, {}, six), "Mrs. Lim has her color back")
	end)

	t.test("Ms. Hale's scene plays the day after Lakeday comes back", function()
		local seen = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
			storyLakeBack = true,
		}
		local six = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }
		t.eq(Story.nextBeat(seen, true, six), nil, "no clock, no scene")
		t.eq(
			Story.nextBeat(seen, true, six, { day = 40, seenOn = { storyLakeBack = 40 } }),
			nil,
			"not the same day"
		)
		local beat = Story.nextBeat(seen, true, six, { day = 41, seenOn = { storyLakeBack = 40 } })
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyHale")
		t.eq((beat :: any).dialogue, "HalesHollow")
		local def = loadDialogue("HalesHollow")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyHale", "the last node sets the beat's flag")
		t.ok(flagsSet(def).storyHale, "and only the end sets it")
		for _, who in { "Okafor", "Priya", "Rosa", "Hale" } do
			t.ok(table.find(def.cast, who) ~= nil, who .. " is in the scene")
		end
		-- A save that hasn't seen Lakeday come back gets that scene first, however many days go by.
		local early = table.clone(seen)
		early.storyLakeBack = nil
		local first = Story.nextBeat(early, true, six, { day = 99, seenOn = { storyLake = 31 } })
		t.eq((first :: any).id, "storyLakeBack", "Lakeday's comeback comes first")
		seen.storyHale = true
		t.eq(
			Story.nextBeat(seen, true, six, { day = 41, seenOn = { storyLakeBack = 40 } }),
			nil,
			"plays once"
		)
	end)

	t.test("Ms. Hale comes back in the hub after world 7", function()
		local seen = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
			storyLakeBack = true,
			storyHale = true,
		}
		local clock = { day = 50, seenOn = { storyLakeBack = 40, storyHale = 41 } }
		local six = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true }
		t.eq(Story.nextBeat(seen, true, six, clock), nil, "waits for world 7")
		local seven = table.clone(six)
		seven[7] = true
		local beat = Story.nextBeat(seen, true, seven, clock)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyHaleBack")
		t.eq((beat :: any).dialogue, "HaleComesBack")
		local def = loadDialogue("HaleComesBack")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyHaleBack", "the last node sets the beat's flag")
		t.ok(flagsSet(def).storyHaleBack, "and only the end sets it")
		for _, who in { "Hale", "Rosa", "Okafor", "Priya" } do
			t.ok(table.find(def.cast, who) ~= nil, who .. " is in the scene")
		end
		local named = false
		for _, node in def.nodes do
			for _, line in node.lines or {} do
				if string.find(line, "Augustin Pale", 1, true) then
					named = true
				end
			end
		end
		t.ok(named, "she says who A.P. is")
		-- A save that beat world 7 before seeing her Hollow scene gets that scene first.
		local early = table.clone(seen)
		early.storyHale = nil
		local first = Story.nextBeat(early, true, seven, clock)
		t.eq((first :: any).id, "storyHale", "the twist comes first")
		seen.storyHaleBack = true
		t.eq(Story.nextBeat(seen, true, seven, clock), nil, "plays once")
	end)

	t.test("Act 3 opens the day after Ms. Hale comes back", function()
		local seen = {
			storyHeardIt = true,
			storyBadge = true,
			storyArcade = true,
			storyArcadeBack = true,
			storyLibrary = true,
			storyLibraryBack = true,
			storyLake = true,
			storyLakeBack = true,
			storyHale = true,
			storyHaleBack = true,
		}
		local seven = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true }
		local sameDay = { day = 50, seenOn = { storyHale = 41, storyHaleBack = 50 } }
		t.eq(Story.nextBeat(seen, true, seven, sameDay), nil, "not the same day")
		local nextDay = { day = 51, seenOn = sameDay.seenOn }
		local beat = Story.nextBeat(seen, true, seven, nextDay)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "storyPale")
		t.eq((beat :: any).dialogue, "OneQuietNight")
		local def = loadDialogue("OneQuietNight")
		t.eq(def.nodes["end"].effects.setFlags[1], "storyPale", "the last node sets the beat's flag")
		t.ok(flagsSet(def).storyPale, "and only the end sets it")
		for _, who in { "Juno", "Priya", "Theo", "Okafor", "Hale" } do
			t.ok(table.find(def.cast, who) ~= nil, who .. " is in the scene")
		end
		-- Saves that beat world 7 but missed Ms. Hale coming back see that first.
		local early = table.clone(seen)
		early.storyHaleBack = nil
		local first = Story.nextBeat(early, true, seven, nextDay)
		t.eq((first :: any).id, "storyHaleBack", "Ms. Hale comes back first")
		seen.storyPale = true
		t.eq(Story.nextBeat(seen, true, seven, nextDay), nil, "plays once")
	end)

	t.test("the One Quiet Night banner shows after Act 3 opens", function()
		local tags = { showAfter = "storyPale" }
		t.ok(not Story.hubLook(tags, { storyHaleBack = true }, {}).visible, "not before")
		t.ok(Story.hubLook(tags, { storyHaleBack = true, storyPale = true }, {}).visible, "there after")
	end)

	-- Act 3, rallying the town.
	local act3 = {
		storyHeardIt = true,
		storyBadge = true,
		storyArcade = true,
		storyArcadeBack = true,
		storyLibrary = true,
		storyLibraryBack = true,
		storyLake = true,
		storyLakeBack = true,
		storyHale = true,
		storyHaleBack = true,
		storyPale = true,
	}
	local allWorlds = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true }

	t.test("every side Bond friend has exactly one rally scene", function()
		local count = 0
		for _, beat in Story.BEATS do
			if beat.after == "rally" then
				count += 1
				t.ok(SideBondDefs[beat.who] ~= nil, tostring(beat.who) .. " is a real side Bond")
				t.eq(Story.rallyBeat(beat.who), beat, "rallyBeat finds " .. beat.who)
				local def = loadDialogue(beat.dialogue)
				t.ok(table.find(def.cast, beat.who) ~= nil, beat.who .. " is in their own scene")
				t.eq(def.nodes["end"].effects.setFlags[1], beat.id, "the last node sets " .. beat.id)
			end
		end
		for id in SideBondDefs do
			t.ok(Story.rallyBeat(id) ~= nil, id .. " has a rally scene")
		end
		local friends = 0
		for _ in SideBondDefs do
			friends += 1
		end
		t.eq(count, friends, "one each")
	end)

	t.test("rally scenes come after One Quiet Night, never before", function()
		local paleAt = 0
		for i, beat in Story.BEATS do
			if beat.id == Story.RALLY_AFTER then
				paleAt = i
			elseif beat.after == "rally" then
				t.ok(paleAt > 0, beat.id .. " is listed after " .. Story.RALLY_AFTER)
			end
		end
		local before = table.clone(act3)
		before.storyPale = nil
		t.ok(not Story.canRally("Rosa", before, { Rosa = 5 }), "not before Act 3 opens")
		t.ok(Story.canRally("Rosa", act3, { Rosa = 3 }), "rank 3 after Act 3 opens")
		t.ok(not Story.canRally("Rosa", act3, { Rosa = 2 }), "rank 2 isn't enough")
		t.ok(not Story.canRally("Rosa", act3, {}), "no Bond, no rally")
		t.ok(not Story.canRally("Juno", act3, { Juno = 5 }), "crewmates aren't rallied, they're already in")
	end)

	t.test("a rally scene plays the day after One Quiet Night, for rank 3 friends only", function()
		local ranks = { Rosa = 2, Pip = 3, Dale = 1 }
		local sameDay = { day = 52, seenOn = { storyPale = 52 } }
		t.eq(Story.nextBeat(act3, true, allWorlds, sameDay, ranks), nil, "not the same day")
		local nextDay = { day = 53, seenOn = { storyPale = 52 } }
		local beat = Story.nextBeat(act3, true, allWorlds, nextDay, ranks)
		t.ok(beat ~= nil)
		t.eq((beat :: any).id, "rallyPip")
		t.eq((beat :: any).dialogue, "RallyPip")
		t.eq(Story.nextBeat(act3, true, allWorlds, nextDay, nil), nil, "without ranks nobody rallies")
		t.eq(Story.nextBeat(act3, true, allWorlds, nil, ranks), nil, "without the clock it waits")
	end)

	t.test("one rally scene a day", function()
		local ranks = { Rosa = 4, Pip = 3 }
		local seen = table.clone(act3)
		seen.rallyRosa = true
		local today = { day = 53, seenOn = { storyPale = 52, rallyRosa = 53 } }
		t.eq(Story.nextBeat(seen, true, allWorlds, today, ranks), nil, "Rosa said yes today, Pip waits")
		local tomorrow = { day = 54, seenOn = today.seenOn }
		t.eq((Story.nextBeat(seen, true, allWorlds, tomorrow, ranks) :: any).id, "rallyPip", "Pip tomorrow")
		seen.rallyPip = true
		t.eq(Story.nextBeat(seen, true, allWorlds, tomorrow, ranks), nil, "each plays once")
	end)

	t.test("a friend who reaches rank 3 later still gets their scene", function()
		local seen = table.clone(act3)
		local clock = { day = 60, seenOn = { storyPale = 52 } }
		t.eq(Story.nextBeat(seen, true, allWorlds, clock, { Dex = 2 }), nil, "Dex isn't ready")
		t.eq((Story.nextBeat(seen, true, allWorlds, clock, { Dex = 3 }) :: any).id, "rallyDex", "now he is")
		t.ok(Story.anyLeft(seen), "the server keeps watching while friends are left to rally")
	end)

	t.test("rallied lists who said yes, in story order", function()
		local ranks = { Rosa = 3, Pip = 5, Joe = 3, Dex = 2 }
		t.eq(#Story.rallied(act3, ranks), 0, "nobody before their scene")
		local seen = table.clone(act3)
		seen.rallyPip = true
		seen.rallyRosa = true
		seen.rallyJoe = true
		seen.rallyDex = true -- a stray flag with a low rank doesn't count
		local who = Story.rallied(seen, ranks)
		t.eq(#who, 3)
		t.eq(who[1], "Rosa")
		t.eq(who[2], "Pip")
		t.eq(who[3], "Joe")
		local early = table.clone(seen)
		early.storyPale = nil
		t.eq(#Story.rallied(early, ranks), 0, "nobody before Act 3")
	end)

	t.test("rally scenes show up in StorySeen so the hub can put up signs", function()
		local seen = table.clone(act3)
		seen.rallyLim = true
		local back = Story.decodeSeen(Story.encodeSeen(seen))
		t.ok(back.rallyLim, "rallyLim round-trips")
		t.eq(Story.rallied(back, { Lim = 3 })[1], "Lim")
	end)

	t.test("rally scenes have a real choice and one silly option", function()
		for _, beat in Story.BEATS do
			if beat.after == "rally" then
				local def = loadDialogue(beat.dialogue)
				local options, silly = 0, 0
				for _, node in def.nodes do
					for _, option in node.options or {} do
						options += 1
						if option.silly then
							silly += 1
						end
					end
				end
				t.ok(options >= 3, beat.dialogue .. " has choices")
				t.eq(silly, 1, beat.dialogue .. " has one silly option")
			end
		end
	end)

	local walkScenes = { "HalesHollow", "HaleComesBack", "OneQuietNight" }
	for _, beat in Story.BEATS do
		if beat.after == "rally" then
			table.insert(walkScenes, beat.dialogue)
		end
	end
	for _, sceneId in walkScenes do
		t.test("every path through " .. sceneId .. " reaches the end", function()
			local def = loadDialogue(sceneId)
			-- Walk every node from the start; each one must lead on to "end".
			local reached = {}
			local function walk(id)
				if reached[id] then
					return
				end
				reached[id] = true
				local node = def.nodes[id]
				if node.next then
					walk(node.next)
				end
				for _, option in node.options or {} do
					walk(option.next)
				end
			end
			walk(def.start)
			for id in def.nodes do
				t.ok(reached[id], id .. " can be reached")
			end
			t.ok(reached["end"], "the end can be reached")
		end)
	end
	-- Act 3, Saturday night.
	local saturdayDef = loadDialogue("SaturdayNight")

	-- Plays Saturday night start to end with these flags, always taking the first option.
	-- Returns the friends who shouted (in order), the crowd node that played, and the flags at the end.
	local function playSaturday(flags)
		local shouts, crowd = {}, nil
		local step = Dialogue.begin(saturdayDef, flags)
		local guard = 0
		while not step.session.done do
			guard += 1
			assert(guard < 200, "Saturday night never ends")
			local id = step.session.node
			local who = string.match(id, "^shout(%w+)$")
			if who then
				table.insert(shouts, who)
			elseif string.match(id, "^crowd") then
				assert(crowd == nil, "two crowd lines played: " .. tostring(crowd) .. " and " .. id)
				crowd = id
			end
			local node = saturdayDef.nodes[id]
			if node.options then
				local first = Dialogue.visibleOptions(node, step.flags)[1]
				step = Dialogue.choose(saturdayDef, step.session, step.flags, first.index) :: any
			else
				step = Dialogue.continue(saturdayDef, step.session, step.flags) :: any
			end
		end
		return shouts, crowd, step.flags
	end

	-- The flags the server sets right before the scene (StoryService.startSaturday).
	local function saturdayFlags(seen, ranks)
		local flags = table.clone(seen)
		for _, f in Story.shoutFlags(seen, ranks) do
			flags[f] = true
		end
		for _, f in Story.crowdFlags(#Story.rallied(seen, ranks)) do
			flags[f] = true
		end
		return flags
	end

	t.test("Saturday night is a real, valid scene", function()
		local bondTargets = table.clone(Classmates) :: { [string]: any }
		for id, def in SideBondDefs do
			bondTargets[id] = def
		end
		local problems = Dialogue.validate(saturdayDef, bondTargets)
		t.eq(#problems, 0, table.concat(problems, "; "))
		t.ok(flagsSet(saturdayDef)[Story.SATURDAY], "the scene sets " .. Story.SATURDAY)
		local beat
		for _, b in Story.BEATS do
			if b.id == Story.SATURDAY then
				beat = b
			end
		end
		t.ok(beat ~= nil, "it's a story beat")
		t.eq(beat.dialogue, "SaturdayNight")
		t.eq(beat.after, "ready")
	end)

	t.test("Saturday night never starts by itself", function()
		local seen = table.clone(act3)
		for _, beat in Story.BEATS do
			if beat.after == "rally" then
				seen[beat.id] = true
			end
		end
		local ranks = {}
		for id in SideBondDefs do
			ranks[id] = 5
		end
		local clock = { day = 99, seenOn = { storyPale = 52 } }
		t.eq(Story.nextBeat(seen, true, allWorlds, clock, ranks), nil, "nothing plays on its own")
		t.ok(Story.anyLeft(seen), "but the server keeps watching for the button")
	end)

	t.test("the I'M READY button shows in an Evening from the day after One Quiet Night", function()
		local sameDay = { day = 52, seenOn = { storyPale = 52 } }
		local nextDay = { day = 53, seenOn = { storyPale = 52 } }
		t.ok(not Story.saturdayOpen(act3, sameDay, "Evening"), "not the same day as the announcement")
		t.ok(Story.saturdayOpen(act3, nextDay, "Evening"), "the next Evening")
		t.ok(not Story.saturdayOpen(act3, nextDay, "Morning"), "Evenings only")
		t.ok(not Story.saturdayOpen(act3, nextDay, "AfterSchool"), "Evenings only")
		t.ok(not Story.saturdayOpen(act3, nil, "Evening"), "waits for the clock")
		local before = table.clone(act3)
		before.storyPale = nil
		t.ok(not Story.saturdayOpen(before, nextDay, "Evening"), "not before Act 3 opens")
		local done = table.clone(act3)
		done.storySaturday = true
		t.ok(not Story.saturdayOpen(done, nextDay, "Evening"), "plays once")
	end)

	t.test("every side Bond friend has a shout on Saturday, gated by their flag", function()
		for id in SideBondDefs do
			local node = saturdayDef.nodes["shout" .. id]
			t.ok(node ~= nil, id .. " has a shout node")
			t.eq(node.speaker, id, id .. " shouts their own line")
			t.eq(node.ifFlag, Story.shoutFlag(id), id .. "'s shout needs their flag")
			t.ok(table.find(saturdayDef.cast, id) ~= nil, id .. " is in the cast")
		end
	end)

	t.test("only friends who said yes shout, in story order", function()
		local ranks = { Rosa = 3, Pip = 5, Joe = 4, Dex = 2, Dale = 3 }
		local seen = table.clone(act3)
		seen.rallyJoe = true
		seen.rallyRosa = true
		seen.rallyPip = true
		seen.rallyDex = true -- low rank: a stray flag doesn't make Dex shout
		local flags = Story.shoutFlags(seen, ranks)
		t.eq(table.concat(flags, ","), "shoutRosa,shoutPip,shoutJoe")
		local shouts, crowd, final = playSaturday(saturdayFlags(seen, ranks))
		t.eq(
			table.concat(shouts, ","),
			table.concat(Story.rallied(seen, ranks), ","),
			"the shouts are the rallied"
		)
		t.eq(table.concat(shouts, ","), "Rosa,Pip,Joe")
		t.eq(crowd, "crowdSome", "three friends keep a good piece of the crowd in color")
		t.ok(final[Story.SATURDAY], "the scene marks itself seen")
	end)

	t.test("nobody rallied: nobody shouts and the small crowd line plays", function()
		local shouts, crowd, final = playSaturday(saturdayFlags(act3, {}))
		t.eq(#shouts, 0)
		t.eq(crowd, "crowdFew")
		t.ok(final[Story.SATURDAY])
	end)

	t.test("everyone rallied: every friend shouts and the whole lake stays loud", function()
		local seen = table.clone(act3)
		local ranks = {}
		for id in SideBondDefs do
			ranks[id] = 5
			seen[(Story.rallyBeat(id) :: any).id] = true
		end
		local shouts, crowd = playSaturday(saturdayFlags(seen, ranks))
		local friends = 0
		for _ in SideBondDefs do
			friends += 1
		end
		t.eq(#shouts, friends, "one shout each")
		t.eq(table.concat(shouts, ","), table.concat(Story.rallied(seen, ranks), ","), "in story order")
		t.eq(crowd, "crowdAll")
	end)

	t.test("crowd size goes by how many friends came", function()
		t.eq(Story.crowd(0), "few")
		t.eq(Story.crowd(Story.CROWD_SOME - 1), "few")
		t.eq(Story.crowd(Story.CROWD_SOME), "some")
		t.eq(Story.crowd(Story.CROWD_ALL - 1), "some")
		t.eq(Story.crowd(Story.CROWD_ALL), "all")
		t.eq(#Story.crowdFlags(0), 0)
		t.eq(table.concat(Story.crowdFlags(Story.CROWD_SOME), ","), "crowdSome")
		t.eq(table.concat(Story.crowdFlags(8), ","), "crowdSome,crowdAll")
	end)

	t.test("Saturday night has a real choice and about 1 in 4 silly", function()
		local share = Dialogue.sillyShare(saturdayDef)
		t.ok(share >= 0.15 and share <= 0.4, string.format("silly share %.2f", share))
	end)
	t.test("the finale plays back in the hub after The Quiet Architect falls, once", function()
		local seen = { storyHeardIt = true, storySaturday = true }
		local beat = Story.nextBeat(seen, true, { [8] = true })
		t.ok(beat and beat.id == "storyFinale", "plays after world 8")
		t.eq(beat.dialogue, "TheQuietDesk")
		t.ok(flagsSet(loadDialogue("TheQuietDesk")).storyFinale, "the scene sets its flag")
		seen.storyFinale = true
		t.eq(Story.nextBeat(seen, true, { [8] = true }), nil)
		local early = Story.nextBeat({ storyHeardIt = true, storySaturday = true }, true, { [7] = true })
		t.ok(early == nil or early.id ~= "storyFinale", "not before world 8 falls")
	end)

	t.test("the finale scene has no em dashes", function()
		local def = loadDialogue("TheQuietDesk")
		for id, node in def.nodes do
			for _, line in node.lines or {} do
				t.ok(not string.find(line, "\u{2014}"), id)
			end
			for _, option in node.options or {} do
				t.ok(not string.find(option.text, "\u{2014}"), id)
			end
		end
	end)
end
