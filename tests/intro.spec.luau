local Intro = require("../src/shared/Logic/Intro")
local IntroData = require("../src/shared/Data/Intro")
local Sounds = require("../src/shared/Data/Sounds")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")

return function(t)
	t.test("the intro's shots are valid", function()
		local problems = Intro.validate(IntroData, Sounds)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("it runs 45 to 90 seconds and ends on the big question", function()
		local total = Intro.total(IntroData)
		t.ok(total >= 45 and total <= 90, "total " .. total)
		local last = IntroData[#IntroData]
		t.eq(last.screen, "spark")
		local found = false
		for _, cue in last.cues do
			found = found or (cue.text ~= nil and string.find(cue.text, "WATCHING", 1, true) ~= nil)
		end
		t.ok(found, "asks who you are")
	end)

	t.test("it opens on black with the school bell and has the Afterbell and the title", function()
		t.ok(IntroData[1].black)
		local sounds, title = {}, false
		for _, e in Intro.timeline(IntroData) do
			if e.sound then
				sounds[e.sound] = e.t
			end
			title = title or (e.style == "title" and e.text == "AFTERBELL")
		end
		t.ok(sounds.bell_school ~= nil and sounds.bell_school < 1, "school bell first")
		t.ok(sounds.bell_after ~= nil and sounds.bell_after > sounds.bell_school, "the Afterbell later")
		t.ok(title)
	end)

	t.test("only a player who still has to pick their Echo sees it", function()
		t.ok(Intro.shouldPlay(true))
		t.ok(not Intro.shouldPlay(false))
		t.ok(not Intro.shouldPlay(nil))
	end)

	t.test("the timeline is in time order and covers every cue", function()
		local events = Intro.timeline(IntroData)
		local cues, shots = 0, 0
		for _, shot in IntroData do
			for _, cue in shot.cues or {} do
				cues += (if cue.text then 1 else 0) + (if cue.sound then 1 else 0)
			end
		end
		for i, e in events do
			if i > 1 then
				t.ok(e.t >= events[i - 1].t, "sorted at " .. i)
			end
			if e.kind == "shot" then
				shots += 1
			end
		end
		t.eq(shots, #IntroData)
		t.eq(#events, cues + #IntroData)
	end)

	t.test("cameraAt eases from start to end", function()
		local cam = { from = { 0, 0, 0 }, to = { 10, 0, 0 }, at = { 0, 0, 5 } }
		local p0, a0 = Intro.cameraAt(cam, 0)
		local p1 = Intro.cameraAt(cam, 1)
		local ph = Intro.cameraAt(cam, 0.5)
		local pq = Intro.cameraAt(cam, 0.25)
		t.eq(p0[1], 0)
		t.eq(p1[1], 10)
		t.ok(math.abs(ph[1] - 5) < 1e-9)
		t.ok(pq[1] < 2.5, "slow start")
		t.eq(a0[3], 5)
		local still = Intro.cameraAt({ from = { 1, 2, 3 }, at = { 4, 5, 6 } }, 0.7)
		t.eq(still[2], 2)
	end)

	t.test("hub shots start and end in open air, not inside a wall or under a floor", function()
		local specs = HubBuilder.build(HubLayout)
		for _, shot in IntroData do
			local cam = shot.camera
			if cam then
				for _, p in { cam.from, cam.to } do
					if p then
						local zone = HubBuilder.zoneAt(HubLayout, p[1], p[3])
						if zone then
							local floor = HubBuilder.heightAt(zone, p[1], p[3])
							t.ok(p[2] > floor + 1, shot.id .. " above the floor")
						end
						for _, s in specs do
							if s.kind == "wall" then
								local inside = math.abs(p[1] - s.pos[1]) < s.size[1] / 2
									and math.abs(p[2] - s.pos[2]) < s.size[2] / 2
									and math.abs(p[3] - s.pos[3]) < s.size[3] / 2
								t.ok(not inside, shot.id .. " camera inside a wall")
							end
						end
					end
				end
			end
		end
	end)

	t.test("validate catches broken shots", function()
		local bad = {
			{ id = "a", duration = 0, cues = { { at = 5, text = "x", style = "huge" } } },
			{ id = "a", duration = 2, camera = { from = { 0, 5, 0 }, at = { 0, 5, 0 } }, music = "tap" },
			{ id = "c", duration = 1, screen = "moon", cues = { { at = 0, sound = "nope" }, { at = 0 } } },
		}
		local text = table.concat(Intro.validate(bad, Sounds), "\n")
		for _, want in
			{
				"outside",
				"id used twice",
				"duration above 0",
				"unknown text style",
				"isn't a music loop",
				"looks at itself",
				"unknown screen",
				"unknown sound",
				"no text and no sound",
				"first shot needs",
			}
		do
			t.ok(string.find(text, want, 1, true) ~= nil, "catches: " .. want)
		end
	end)
end
