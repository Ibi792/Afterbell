local BattleStage = require("../src/shared/Logic/BattleStage")
local EnemyLooks = require("../src/shared/Data/EnemyLooks")
local BattleStages = require("../src/shared/Data/BattleStages")
local Enemies = require("../src/shared/Data/Enemies")
local Worlds = require("../src/shared/Data/Worlds")

return function(t)
	t.test("every enemy has a look that fits on the stage, and every world has a stage", function()
		local problems = BattleStage.validate(EnemyLooks, Enemies, BattleStages, Worlds)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("validate catches a missing look and a giant one", function()
		local looks = table.clone(EnemyLooks)
		looks.PartyPopper = nil
		looks.PopQuiz = { { name = "Huge", pos = { 0, 15, 0 }, size = { 30, 30, 1 }, color = { 1, 2, 3 } } }
		local problems = BattleStage.validate(looks, Enemies, BattleStages, Worlds)
		local text = table.concat(problems, "; ")
		t.ok(string.find(text, "No look for enemy PartyPopper", 1, true) ~= nil, text)
		t.ok(string.find(text, "PopQuiz is 42.0 wide", 1, true) ~= nil, text)
		t.ok(string.find(text, "PopQuiz is 42.0 tall", 1, true) ~= nil, text)
	end)

	t.test("row centers its slots", function()
		local xs = BattleStage.row({ 9, 9, 9 })
		t.eq(xs[1], -9)
		t.eq(xs[2], 0)
		t.eq(xs[3], 9)
		local one = BattleStage.row({ 20 })
		t.eq(one[1], 0)
	end)

	t.test("layout puts the crew in front facing the enemies", function()
		local spots = BattleStage.layout({
			{ id = "p1", side = "party" },
			{ id = "Juno", side = "party" },
			{ id = "e1", side = "enemy" },
			{ id = "e2", side = "enemy" },
			{ id = "e3", side = "enemy" },
		})
		local o = BattleStage.ORIGIN
		t.eq(spots.p1.pos[3], o[3] + BattleStage.PARTY_Z)
		t.eq(spots.e1.pos[3], o[3] + BattleStage.ENEMY_Z)
		t.eq(spots.p1.yaw, 180)
		t.eq(spots.e2.yaw, 0)
		t.ok(spots.p1.pos[1] < spots.Juno.pos[1], "party left to right")
		t.ok(spots.e1.pos[1] < spots.e2.pos[1] and spots.e2.pos[1] < spots.e3.pos[1], "enemies left to right")
		t.eq(spots.e2.pos[1], o[1], "middle enemy centered")
		t.eq(spots.p1.pos[2], o[2])
	end)

	t.test("a boss gets a wide slot", function()
		local spots =
			BattleStage.layout({ { id = "boss", side = "enemy", big = true }, { id = "e", side = "enemy" } })
		t.eq(spots.e.pos[1] - spots.boss.pos[1], (BattleStage.BIG_GAP + BattleStage.ENEMY_GAP) / 2)
	end)

	t.test("focus shot sits behind the actor and looks toward the target", function()
		local actor, target = { 0, 900, 10 }, { 0, 900, -6 }
		local shot = BattleStage.focus(actor, target)
		t.ok(shot.from[3] > actor[3], "camera behind the actor")
		t.ok(shot.from[2] > actor[2], "camera above")
		t.ok(shot.at[3] < actor[3] and shot.at[3] > target[3], "looks between them")
		local same = BattleStage.focus(actor, actor)
		t.ok(same.from[3] == same.from[3], "no NaN when actor hits itself")
		local wide = BattleStage.wide()
		t.ok(wide.from[3] > BattleStage.ORIGIN[3] + BattleStage.PARTY_Z, "wide shot is behind the crew")
	end)

	t.test("placing a look turns it to face the other way", function()
		local specs = BattleStage.place(EnemyLooks.PartyPopper, { 5, 900, 0 }, 180)
		t.eq(#specs, #EnemyLooks.PartyPopper)
		for _, s in specs do
			t.ok(s.pos[2] >= 900, "on the stage")
		end
	end)
end
