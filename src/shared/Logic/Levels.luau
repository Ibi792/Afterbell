--!strict
-- Echo levels: XP from won fights, leveling up, and the level cap.
-- Pure logic: state goes in, new state comes out. LevelService saves it and CombatService uses the level.
--
-- One level per player (your Echo). Your classmates fight at your level, so the whole party grows together.
-- `xp` is progress into the current level, not a lifetime total, so retuning the curve can't drop anyone a level.

local Levels = {}

Levels.CAP = 30 -- the slice cap from the design doc

export type State = {
	level: number,
	xp: number,
}

export type Gain = {
	xp: number, -- XP earned this time
	from: number, -- level before
	to: number, -- level after
}

function Levels.new(): State
	return { level = 1, xp = 0 }
end

-- XP needed to go from `level` to the next one: 30, 55, 80, ... A first night out gets you to about
-- level 3 to 5, and fighting through the whole 5-day slice lands around 9 to 12. Tune freely.
function Levels.xpToNext(level: number): number
	if level >= Levels.CAP then
		return 0
	end
	return 25 * level + 5
end

local function isNumber(v: any): boolean
	return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
end

-- Cleans whatever came out of the save (nil, junk, old numbers) into a valid state.
function Levels.fromSave(raw: any): State
	if type(raw) ~= "table" then
		return Levels.new()
	end
	local level = if isNumber(raw.level) then math.clamp(math.floor(raw.level), 1, Levels.CAP) else 1
	local xp = if isNumber(raw.xp) then math.max(0, math.floor(raw.xp)) else 0
	local needed = Levels.xpToNext(level)
	xp = if needed == 0 then 0 else math.min(xp, needed - 1)
	return { level = level, xp = xp }
end

-- Adds XP and levels up as many times as it covers. XP past the cap is dropped.
function Levels.add(state: State, amount: number): (State, Gain)
	local gained = if isNumber(amount) then math.max(0, math.floor(amount)) else 0
	local level, xp = state.level, state.xp + gained
	while level < Levels.CAP and xp >= Levels.xpToNext(level) do
		xp -= Levels.xpToNext(level)
		level += 1
	end
	if level >= Levels.CAP then
		xp = 0
	end
	return { level = level, xp = xp }, { xp = gained, from = state.level, to = level }
end

-- (into this level, needed for the next). needed = 0 at the cap.
function Levels.progress(state: State): (number, number)
	return state.xp, Levels.xpToNext(state.level)
end

-- XP for beating these enemies (Data/Enemies ids). Everyone who won gets the full amount.
function Levels.battleXp(enemyIds: { string }, defs: { [string]: any }): number
	local total = 0
	for _, id in enemyIds do
		local def = defs[id]
		if def and isNumber(def.xp) then
			total += math.max(0, def.xp)
		end
	end
	return math.floor(total)
end

-- Names of an Echo's skills that unlock after `from` and up to `to` (the ones a level-up just taught you).
function Levels.newSkills(echo: any, from: number, to: number): { string }
	local names = {}
	if echo == nil or to <= from then
		return names
	end
	for _, skill in echo.skills do
		if skill.unlockLevel > from and skill.unlockLevel <= to then
			table.insert(names, skill.name)
		end
	end
	return names
end

return Levels
