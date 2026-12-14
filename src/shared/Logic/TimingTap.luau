--!strict
-- The optional timing tap: some Echo skills show a shrinking ring after you pick them.
-- Tap when it lines up and that skill hits 20% harder. Missing (or not tapping) is the same as a
-- normal hit, so it's never worse to try. Pure logic: CombatService passes in the clock.
--
-- How the server checks it (phones lag, so it's loose):
--   - The client starts the ring the moment it sends the pick. The server opens the ring when the pick
--     arrives. Both trips (pick and tap) cross the same network, so most of the lag cancels out.
--   - A tap counts if it lands between RING_SECONDS - EARLY and RING_SECONDS + LATE + LAG after the pick.
--   - One ring per fighter per pick window. Re-picking doesn't give you another try, and spamming taps
--     does nothing: the first tap closes the ring, hit or miss.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local CombatMath = if script then require(script.Parent.CombatMath) else require("./CombatMath")

local TimingTap = {}

TimingTap.RING_SECONDS = 0.9 -- how long the ring takes to shrink onto the target
TimingTap.EARLY = 0.2 -- how early a tap still counts
TimingTap.LATE = 0.2 -- how late a tap still counts
TimingTap.LAG = 0.25 -- extra room for a laggy phone
TimingTap.BONUS = CombatMath.TIMING_BONUS -- 1.2
-- After this long the ring is over (a miss) and the round can go on without a tap.
TimingTap.WINDOW_END = TimingTap.RING_SECONDS + TimingTap.LATE + TimingTap.LAG

export type Verdict = "early" | "hit" | "late"
export type Ring = { openedAt: number, done: boolean, hit: boolean }
export type Rings = { [string]: Ring } -- fighter id -> this pick window's ring

function TimingTap.new(): Rings
	return {}
end

-- Seconds between the pick arriving and the tap arriving -> early, hit or late.
function TimingTap.judge(elapsed: number): Verdict
	if elapsed < TimingTap.RING_SECONDS - TimingTap.EARLY then
		return "early"
	end
	if elapsed > TimingTap.WINDOW_END then
		return "late"
	end
	return "hit"
end

-- Opens a ring for this fighter. False if they already had one this pick window.
function TimingTap.open(rings: Rings, actorId: string, now: number): boolean
	if rings[actorId] ~= nil then
		return false
	end
	rings[actorId] = { openedAt = now, done = false, hit = false }
	return true
end

-- A tap arrived. Returns true for a hit, false for a miss, nil if there was no open ring to tap.
-- Either way the ring closes, so only the first tap counts.
function TimingTap.tap(rings: Rings, actorId: string, now: number): boolean?
	local ring = rings[actorId]
	if ring == nil or ring.done then
		return nil
	end
	ring.done = true
	ring.hit = TimingTap.judge(now - ring.openedAt) == "hit"
	return ring.hit
end

-- Is any ring still waiting for its tap? The round holds off resolving until none are.
function TimingTap.waiting(rings: Rings, now: number): boolean
	for _, ring in rings do
		if not ring.done and now - ring.openedAt <= TimingTap.WINDOW_END then
			return true
		end
	end
	return false
end

-- Damage multiplier for a hit. Never below 1, so a miss is never worse than not trying.
function TimingTap.multiplier(timingHit: boolean?): number
	return if timingHit then TimingTap.BONUS else 1
end

return TimingTap
