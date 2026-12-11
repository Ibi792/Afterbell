--!strict
-- Social stats: Nerve, Heart, Style, Smarts. Each ranks 0 to 5.
-- You earn points (quiz answers, hangouts, choices) and points turn into ranks.
-- Pure logic: state goes in, new state comes out.

local Stats = {}

export type StatName = "Nerve" | "Heart" | "Style" | "Smarts"

-- Points earned per stat. Ranks are worked out from points.
export type State = {
	Nerve: number,
	Heart: number,
	Style: number,
	Smarts: number,
}

export type GainResult = {
	state: State,
	stat: StatName,
	oldRank: number,
	newRank: number,
	rankedUp: boolean,
}

Stats.Names = { "Nerve", "Heart", "Style", "Smarts" } :: { StatName }

Stats.Blurbs = {
	Nerve = "Courage to speak up and try",
	Heart = "Kindness. Boosts Bond gains",
	Style = "Your own look and flair",
	Smarts = "Book smarts and quick thinking",
} :: { [StatName]: string }

Stats.MAX_RANK = 5
-- Total points needed to reach each rank. Index 1 = rank 1, so rank 0 is anything below 3.
Stats.Thresholds = { 3, 8, 15, 24, 35 }
Stats.MAX_POINTS = Stats.Thresholds[Stats.MAX_RANK]

function Stats.isValid(name: any): boolean
	for _, n in Stats.Names do
		if n == name then
			return true
		end
	end
	return false
end

function Stats.new(): State
	return { Nerve = 0, Heart = 0, Style = 0, Smarts = 0 }
end

function Stats.rankFor(points: number): number
	local rank = 0
	for r, needed in Stats.Thresholds do
		if points >= needed then
			rank = r
		end
	end
	return rank
end

function Stats.rankOf(state: State, stat: StatName): number
	return Stats.rankFor((state :: any)[stat])
end

-- How far into the current rank you are, for progress bars.
-- At max rank, returns the full bar (needed = 0 means maxed).
function Stats.progress(points: number): (number, number)
	local rank = Stats.rankFor(points)
	if rank >= Stats.MAX_RANK then
		return 0, 0
	end
	local floor = if rank == 0 then 0 else Stats.Thresholds[rank]
	local nextAt = Stats.Thresholds[rank + 1]
	return points - floor, nextAt - floor
end

-- Adds points to one stat. Points are whole numbers, never negative, and stop at the max.
function Stats.gain(state: State, stat: StatName, points: number): GainResult
	assert(Stats.isValid(stat), "Unknown stat " .. tostring(stat))
	assert(type(points) == "number" and points == points, "Points must be a number")

	local nextState: any = table.clone(state)
	local before = nextState[stat] :: number
	local added = math.max(0, math.floor(points))
	local after = math.min(Stats.MAX_POINTS, before + added)
	nextState[stat] = after

	local oldRank = Stats.rankFor(before)
	local newRank = Stats.rankFor(after)
	return {
		state = nextState :: State,
		stat = stat,
		oldRank = oldRank,
		newRank = newRank,
		rankedUp = newRank > oldRank,
	}
end

-- Cleans up a saved table: fills missing stats, drops junk, clamps numbers.
-- Use on anything loaded from a save so old or broken data can't crash the game.
function Stats.fromSave(saved: any): State
	local state: any = Stats.new()
	if type(saved) ~= "table" then
		return state
	end
	for _, name in Stats.Names do
		local value = saved[name]
		if type(value) == "number" and value == value then
			state[name] = math.clamp(math.floor(value), 0, Stats.MAX_POINTS)
		end
	end
	return state
end

-- Ranks for every stat, handy for UI and for other rules (Bonds use Heart rank).
function Stats.ranks(state: State): { [StatName]: number }
	local result = {}
	for _, name in Stats.Names do
		result[name] = Stats.rankOf(state, name)
	end
	return result
end

return Stats
