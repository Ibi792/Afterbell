local BattleFrame = require("../src/shared/Logic/BattleFrame")
local BattleStage = require("../src/shared/Logic/BattleStage")
local EnemyLooks = require("../src/shared/Data/EnemyLooks")
local Enemies = require("../src/shared/Data/Enemies")

-- For each world: its first three normal enemies, and its boss between two others.
local function lineups(): { { string } }
	local out = {}
	for _, w in { 1, 2, 3 } do
		local regular, boss = {}, nil
		for id, e in Enemies do
			if e.world == w then
				if e.boss then
					boss = id
				elseif not e.rare then
					table.insert(regular, id)
				end
			end
		end
		table.sort(regular)
		table.insert(out, { regular[1], regular[2], regular[3] })
		if boss then
			table.insert(out, { regular[4], boss, regular[5] })
		end
	end
	return out
end

-- Problems with seeing the enemies on every screen in BattleFrame.SCREENS. While a round plays out,
-- each enemy's middle must be in the clear. While picking (commands up), some of its upper body must be.
local function problems(): { string }
	local found = {}
	for _, ids in lineups() do
		local who = {}
		for _, id in ids do
			table.insert(who, { id = id, side = "enemy", big = Enemies[id].boss == true })
		end
		local spots = BattleStage.layout(who)
		for _, screen in BattleFrame.SCREENS do
			local shot = BattleStage.wide(screen.h)
			for _, picking in { false, true } do
				local boxes = BattleFrame.hud(screen.w, screen.h, #ids, 3, picking)
				for _, id in ids do
					local _, height = BattleStage.extent(EnemyLooks[id], BattleStage.scaleOf(Enemies[id]))
					local p = spots[id].pos
					local seen = false
					local why = ""
					for _, f in if picking then { 0.5, 0.7, 0.9 } else { 0.5 } do
						local x, y, front =
							BattleFrame.project(shot, { p[1], p[2] + height * f, p[3] }, screen.w, screen.h)
						local cover = if front
							then BattleFrame.coveredBy(boxes, x, y, screen.w, screen.h)
							else "behind"
						if cover == nil then
							seen = true
						else
							why = string.format("%s at %d,%d", cover, math.floor(x), math.floor(y))
						end
					end
					if not seen then
						table.insert(
							found,
							string.format(
								"%s hidden on the %s (%s, %s)",
								id,
								screen.name,
								if picking then "picking" else "playing",
								why
							)
						)
					end
				end
			end
		end
	end
	return found
end

return function(t)
	t.test("a point straight ahead lands in the middle of the screen", function()
		local shot = { from = { 0, 0, 10 }, at = { 0, 0, 0 }, fov = 60 }
		local x, y, front = BattleFrame.project(shot, { 0, 0, 0 }, 800, 400)
		t.ok(front)
		t.ok(math.abs(x - 400) < 0.01 and math.abs(y - 200) < 0.01, x .. "," .. y)
		local rx, uy = BattleFrame.project(shot, { 2, 2, 0 }, 800, 400)
		t.ok(rx > 400, "right is right")
		t.ok(uy < 200, "up is up")
		local _, _, behind = BattleFrame.project(shot, { 0, 0, 20 }, 800, 400)
		t.eq(behind, false)
	end)

	t.test("the HUD boxes match the battle screen", function()
		local boxes = BattleFrame.hud(844, 390, 3, 3, true)
		t.eq(#boxes, 4)
		t.eq(BattleFrame.coveredBy(boxes, 10, 10, 844, 390), "info")
		t.eq(BattleFrame.coveredBy(boxes, 800, 370, 844, 390), "commands")
		t.eq(BattleFrame.coveredBy(boxes, 30, 370, 844, 390), "crew")
		t.eq(BattleFrame.coveredBy(boxes, 800, 60, 844, 390), "enemy cards")
		t.eq(BattleFrame.coveredBy(boxes, 420, 160, 844, 390), nil)
		t.eq(BattleFrame.coveredBy(boxes, -1, 160, 844, 390), "off screen")
		t.eq(#BattleFrame.hud(844, 390, 3, 3, false), 3, "no commands while a round plays")
		t.ok(BattleFrame.compact(390) and not BattleFrame.compact(768))
		t.ok(BattleFrame.ACTION_HEIGHT >= 56, "big enough to tap")
	end)

	t.test("phones and tablets get their own camera", function()
		local phone, tablet = BattleStage.wide(390), BattleStage.wide(768)
		t.ok(phone.from[3] ~= tablet.from[3] or phone.at[2] ~= tablet.at[2])
		t.eq(BattleStage.wide().fov, BattleStage.WIDE.fov)
	end)

	t.test("every world's enemies show between the HUD boxes on phones and tablets", function()
		local found = problems()
		t.eq(#found, 0, table.concat(found, "; "))
	end)
end
