local BattlePace = require("../src/shared/Logic/BattlePace")
local BattleResolver = require("../src/shared/Logic/BattleResolver")
local Echoes = require("../src/shared/Data/Echoes")
local Enemies = require("../src/shared/Data/Enemies")

return function(t)
	t.test("nothing to show takes no time", function()
		t.eq(BattlePace.total({}), 0)
		t.eq(BattlePace.total({ { kind = "round" }, { kind = "won" }, { kind = "lost" } }), 0)
	end)

	t.test("every shown event adds its own time", function()
		local total = BattlePace.total({
			{ kind = "round" },
			{ kind = "ambush" },
			{ kind = "hit" },
			{ kind = "rush" },
			{ kind = "defeated" },
		})
		local want = BattlePace.AMBUSH_SECONDS + BattlePace.RUSH_SECONDS + 2 * BattlePace.EVENT_SECONDS
		t.ok(math.abs(total - want) < 1e-9)
	end)

	t.test("a real round takes time to play, so the pick timer has to wait for it", function()
		local party = { BattleResolver.partyMember("p1", "You", Echoes.Reverb, 1) }
		local enemies = { BattleResolver.enemy("e1", Enemies.Wallflower) }
		local state = BattleResolver.new(party, enemies)
		BattleResolver.submit(state, "p1", { kind = "guard" })
		local events = BattleResolver.resolve(state, function(min)
			return min
		end)
		t.eq(state.phase, "choosing")
		t.ok(BattlePace.total(events) >= 2 * BattlePace.EVENT_SECONDS)
	end)
end
