--!strict
-- Bond ranks with classmates. Rank 3 wakes their Echo and recruits them.

local Bonds = {}

Bonds.MAX_RANK = 10
Bonds.SLICE_MAX_RANK = 5
Bonds.RECRUIT_RANK = 3
-- Points needed to reach each rank (index = rank). Rank 1 is free.
Bonds.Thresholds = { 0, 10, 25, 45, 70, 100, 135, 175, 220, 270 }
Bonds.HEART_BONUS_PER_POINT = 0.1 -- each Heart point adds 10% to Bond gains

function Bonds.rankFor(points: number, cap: number?): number
	local maxRank = cap or Bonds.MAX_RANK
	local rank = 1
	for r = 1, maxRank do
		if points >= Bonds.Thresholds[r] then
			rank = r
		end
	end
	return rank
end

function Bonds.gain(basePoints: number, heart: number): number
	return math.floor(basePoints * (1 + heart * Bonds.HEART_BONUS_PER_POINT) + 0.5)
end

-- Adds a Bond gain (with the Heart bonus) to current points, capped at the slice's max rank.
-- Returns the new points and whether the rank went up.
function Bonds.add(current: number, basePoints: number, heart: number): (number, boolean)
	local cap = Bonds.Thresholds[Bonds.SLICE_MAX_RANK]
	local gained = math.max(0, Bonds.gain(basePoints, heart))
	local after = math.min(cap, math.max(0, current) + gained)
	return after, Bonds.rankFor(after) > Bonds.rankFor(current)
end

-- How far into the current rank you are, for progress bars. Stops at `cap` (default: slice max).
-- At the cap, returns 0, 0 (needed = 0 means maxed).
function Bonds.progress(points: number, cap: number?): (number, number)
	local maxRank = cap or Bonds.SLICE_MAX_RANK
	local rank = Bonds.rankFor(points, maxRank)
	if rank >= maxRank then
		return 0, 0
	end
	local floor = Bonds.Thresholds[rank]
	return math.max(0, points - floor), Bonds.Thresholds[rank + 1] - floor
end

function Bonds.isRecruited(points: number): boolean
	return Bonds.rankFor(points) >= Bonds.RECRUIT_RANK
end

return Bonds
