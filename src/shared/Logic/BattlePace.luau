--!strict
-- How long the battle screen spends showing each event of a round. The client waits this long per event,
-- and the server adds the total to the pick timer, so everyone gets their full 30 seconds AFTER the
-- round has played out. Change the pace here and both sides stay in step.

local BattlePace = {}

BattlePace.EVENT_SECONDS = 0.55 -- a normal event (a hit, a heal, someone getting back up)
BattlePace.RUSH_SECONDS = 1.8 -- the Rush splash
BattlePace.AMBUSH_SECONDS = 1.6 -- the "got the jump" line

-- These aren't shown on their own, so they take no time.
local SILENT: { [string]: boolean } = { round = true, won = true, lost = true }

-- Seconds one event stays up. 0 means the screen skips it.
function BattlePace.seconds(kind: string): number
	if SILENT[kind] then
		return 0
	elseif kind == "rush" then
		return BattlePace.RUSH_SECONDS
	elseif kind == "ambush" then
		return BattlePace.AMBUSH_SECONDS
	end
	return BattlePace.EVENT_SECONDS
end

-- Seconds a whole list of events takes to play.
function BattlePace.total(events: { any }): number
	local sum = 0
	for _, e in events do
		sum += BattlePace.seconds(e.kind)
	end
	return sum
end

return BattlePace
