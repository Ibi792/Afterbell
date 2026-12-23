--!strict
-- Per-player calendar: days, time blocks, the Underside once per day, fatigue.
-- Pure logic: state goes in, new state comes out.

local Calendar = {}

export type Block = "Morning" | "AfterSchool" | "Evening"

export type State = {
	day: number,
	block: Block,
	wentToUndersideToday: boolean,
	fatigue: number,
}

Calendar.Blocks = { "Morning", "AfterSchool", "Evening" } :: { Block }
Calendar.BlockLabels = {
	Morning = "Morning",
	AfterSchool = "After school",
	Evening = "Evening",
} :: { [Block]: string }

Calendar.SLICE_DAYS = 5 -- the demo story is 5 days, but days keep going after that (world 1 stays open)
Calendar.FATIGUE_PER_FLOOR = 1
Calendar.TIRED_THRESHOLD = 3 -- at or above this you're Tired (that night's run starts at Underside.TIRED_HP)
Calendar.FATIGUE_MAX = 6 -- fatigue stops here, so one night off always clears Tired
Calendar.OVERNIGHT_RECOVERY = 2

function Calendar.new(): State
	return {
		day = 1,
		block = "Morning",
		wentToUndersideToday = false,
		fatigue = 0,
	}
end

local function wholeNumber(value: any): number?
	if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
		return nil
	end
	return math.floor(value)
end

-- Cleans a saved calendar. Anything missing or broken falls back to the new-game value for that
-- field only, so one bad field can't lock time (an unknown block used to make every "Next" tap fail).
function Calendar.fromSave(saved: any): State
	local state = Calendar.new()
	if type(saved) ~= "table" then
		return state
	end
	local day = wholeNumber(saved.day)
	if day and day >= 1 then
		state.day = day
	end
	if type(saved.block) == "string" and Calendar.BlockLabels[saved.block :: Block] then
		state.block = saved.block
	end
	state.wentToUndersideToday = saved.wentToUndersideToday == true
	local fatigue = wholeNumber(saved.fatigue)
	if fatigue then
		state.fatigue = math.clamp(fatigue, 0, Calendar.FATIGUE_MAX)
	end
	return state
end

local function blockIndex(block: Block): number
	for i, b in Calendar.Blocks do
		if b == block then
			return i
		end
	end
	error("Unknown block " .. tostring(block))
end

-- Moves to the next block. Evening rolls over to the next Morning.
function Calendar.advance(state: State): State
	local nextState = table.clone(state)
	local i = blockIndex(state.block)
	if i < #Calendar.Blocks then
		nextState.block = Calendar.Blocks[i + 1]
	else
		nextState.day = state.day + 1
		nextState.block = "Morning"
		nextState.wentToUndersideToday = false
		nextState.fatigue =
			math.max(0, math.min(Calendar.FATIGUE_MAX, state.fatigue) - Calendar.OVERNIGHT_RECOVERY)
	end
	return nextState
end

function Calendar.canEnterUnderside(state: State): boolean
	return state.block == "Evening" and not state.wentToUndersideToday
end

function Calendar.enterUnderside(state: State): State
	assert(Calendar.canEnterUnderside(state), "Can't enter the Underside right now")
	local nextState = table.clone(state)
	nextState.wentToUndersideToday = true
	return nextState
end

function Calendar.clearFloor(state: State): State
	local nextState = table.clone(state)
	nextState.fatigue = math.min(Calendar.FATIGUE_MAX, state.fatigue + Calendar.FATIGUE_PER_FLOOR)
	return nextState
end

function Calendar.isTired(state: State): boolean
	return state.fatigue >= Calendar.TIRED_THRESHOLD
end

-- Past the 5 story days. Nothing locks: the calendar keeps going and world 1 stays open
-- until world 2 exists. Handy for showing a "bonus days" note.
function Calendar.isPastSlice(state: State): boolean
	return state.day > Calendar.SLICE_DAYS
end

-- Day 1 is a Monday; the week keeps turning after that ("MON" .. "SUN"). For the calendar band.
Calendar.WEEKDAYS = { "MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN" }

function Calendar.weekday(day: number): string
	local i = (math.max(1, math.floor(day)) - 1) % #Calendar.WEEKDAYS + 1
	return Calendar.WEEKDAYS[i]
end

-- Where the NEXT button takes you: "to After school", "to Evening", "to tomorrow".
function Calendar.nextLabel(state: State): string
	if state.block == "Morning" then
		return "to After school"
	elseif state.block == "AfterSchool" then
		return "to Evening"
	end
	return "to tomorrow"
end

function Calendar.label(state: State): string
	local text = string.format("Day %d · %s", state.day, Calendar.BlockLabels[state.block])
	if Calendar.isTired(state) then
		text ..= " · Tired"
	end
	return text
end

return Calendar
