local fs = require("@lune/fs")
local Sounds = require("../src/shared/Data/Sounds")
local SoundIds = require("../src/shared/Data/SoundIds")
local SoundCues = require("../src/shared/Logic/SoundCues")
local Ambience = require("../src/shared/Data/Ambience")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")

return function(t)
	t.test("every sound has its file, and every file is a sound", function()
		local files = {}
		for name, def in Sounds do
			t.ok(fs.isFile("assets/sounds/" .. def.file), name .. " is missing " .. def.file)
			t.ok(def.volume > 0 and def.volume <= 1, name .. " volume")
			t.ok(def.group == "Effects" or def.group == "Music", name .. " group")
			files[def.file] = true
		end
		for _, file in fs.readDir("assets/sounds") do
			if string.match(file, "%.ogg$") or string.match(file, "%.mp3$") then
				t.ok(files[file], file .. " isn't in Data/Sounds")
			end
		end
	end)

	t.test("every sound the game asks for by name exists", function()
		local asked = 0
		for _, dir in { "src/client/Controllers", "src/server/Services" } do
			for _, file in fs.readDir(dir) do
				local text = fs.readFile(dir .. "/" .. file)
				for name in string.gmatch(text, 'SoundController%.play%("([%w_]+)"') do
					asked += 1
					t.ok(Sounds[name] ~= nil, file .. " plays unknown sound " .. name)
				end
				-- Underside notices: sendState(r, "...", nil, "gift")
				for name in string.gmatch(text, 'sendState%([^\n]-, "([%w_]+)"%)') do
					asked += 1
					t.ok(Sounds[name] ~= nil, file .. " sends unknown sound " .. name)
				end
			end
		end
		t.ok(asked >= 8, "found the play calls (" .. asked .. ")")
	end)

	t.test("uploaded ids belong to real sounds", function()
		for name, id in SoundIds do
			t.ok(Sounds[name] ~= nil, "id for unknown sound " .. name)
			t.ok(type(id) == "number" and id > 0, name .. " id")
		end
	end)

	t.test("the backlog's sound effects all exist", function()
		for _, name in
			{ "tap", "confirm", "back", "hit", "crit", "heal", "guard", "level_up", "rank_up", "win", "lose" }
		do
			t.ok(Sounds[name] and Sounds[name].group == "Effects", name)
		end
		t.ok(Sounds.quiz_right and Sounds.quiz_wrong, "quiz right and wrong")
	end)

	t.test("music picks the right loop, and every loop is a looped Music sound", function()
		t.eq(SoundCues.music(nil, false), "music_day")
		t.eq(SoundCues.music("boss", true, "music_underside"), "music_underside", "the intro's pick wins")
		t.eq(SoundCues.music(nil, false, "none"), "none")
		t.eq(SoundCues.music(nil, true, ""), "music_underside", "empty override is no override")
		t.eq(SoundCues.music(nil, true), "music_underside")
		t.eq(SoundCues.music("fight", true), "music_battle")
		t.eq(SoundCues.music("fight", false), "music_battle")
		t.eq(SoundCues.music("boss", true), "music_boss")
		for _, name in { "music_day", "music_underside", "music_battle", "music_boss" } do
			local def = Sounds[name]
			t.ok(def and def.group == "Music" and def.looped == true, name)
		end
		for name, def in Sounds do
			local ambience = string.sub(name, 1, 4) == "amb_"
			t.eq(
				def.group == "Music" or ambience,
				def.looped == true,
				name .. ": only music and ambience loop"
			)
		end
	end)

	t.test("hub ambience is quiet, looping and near the hub", function()
		t.ok(#Ambience >= 3)
		local kinds = {}
		for i, spot in Ambience do
			local def = Sounds[spot.sound]
			t.ok(def ~= nil, "ambience " .. i .. " unknown sound " .. spot.sound)
			t.ok(def.looped == true and def.group == "Effects", spot.sound .. " loops on Effects")
			t.ok(def.volume <= 0.4, spot.sound .. " stays quiet")
			t.ok(spot.range >= 10 and spot.range <= 120, "ambience " .. i .. " range")
			t.ok(
				math.abs(spot.pos[1]) < 256 and math.abs(spot.pos[3]) < 256,
				"ambience " .. i .. " is on the map"
			)
			kinds[spot.sound] = true
		end
		t.ok(kinds.amb_birds and kinds.amb_arcade and kinds.amb_wind, "birds, arcade and wind")
		-- The wind is on the rooftop, the arcade by the arcade.
		for _, spot in Ambience do
			local zone = HubBuilder.zoneAt(HubLayout, spot.pos[1], spot.pos[3])
			if spot.sound == "amb_wind" then
				t.ok(zone and zone.id == "Rooftop", "wind on the rooftop")
			elseif spot.sound == "amb_arcade" then
				t.ok(zone and zone.id == "Street", "arcade sound on the street")
			end
		end
	end)

	t.test("buttons pick tap, confirm or back", function()
		t.eq(SoundCues.forButton("CloseButton", "X"), "back")
		t.eq(SoundCues.forButton("Button", "Close"), "back")
		t.eq(SoundCues.forButton("Button", "Not now"), "back")
		t.eq(SoundCues.forButton("Button", "Buy Juice (5)"), "confirm")
		t.eq(SoundCues.forButton("Button", "Team up!"), "confirm")
		t.eq(SoundCues.forButton("Button", "Attack"), "tap")
		t.eq(SoundCues.forButton("Button", "Nothing"), "tap", "'no' only as a whole word")
		t.eq(SoundCues.forButton("Button", "Gold Star"), "tap", "'go' only as a whole word")
		t.eq(SoundCues.forButton("Button", "Attack", "crit"), "crit", "a button's own Sound attribute wins")
		t.eq(SoundCues.forButton("Feedback", "Book"), "tap", "'back' in a name, 'Book' isn't back")
	end)

	t.test("battle events pick their sounds", function()
		t.eq(SoundCues.forBattleEvent({ kind = "hit", amount = 10 }), "hit")
		t.eq(SoundCues.forBattleEvent({ kind = "hit", amount = 10, crit = true }), "crit")
		t.eq(SoundCues.forBattleEvent({ kind = "hit", amount = 10, affinity = "weak" }), "crit")
		t.eq(SoundCues.forBattleEvent({ kind = "hit", amount = 0, affinity = "null" }), "guard")
		t.eq(SoundCues.forBattleEvent({ kind = "heal", amount = 5 }), "heal")
		t.eq(SoundCues.forBattleEvent({ kind = "item", effect = "sp" }), "heal")
		t.eq(SoundCues.forBattleEvent({ kind = "guard" }), "guard")
		t.eq(SoundCues.forBattleEvent({ kind = "round" }), nil)
		t.eq(SoundCues.forBattleEnd(true), "win")
		t.eq(SoundCues.forBattleEnd(false), "lose")
		for _, name in { "hit", "crit", "heal", "guard", "win", "lose" } do
			t.ok(Sounds[name] ~= nil, name .. " is a real sound")
		end
	end)
end
