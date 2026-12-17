--!strict
-- Morning class quiz: 3 quick questions at the start of each Morning, 1 stat point per right answer.
-- Pure logic: the question bank and progress go in, new progress comes out.
--
-- Each player has a seed (made once, then saved). The seed shuffles the bank so each player gets
-- their own order with no repeats across the 5 slice days, and shuffles the options so the right
-- answer isn't always in the same spot. Same seed + same day = same questions, so rejoining
-- mid-quiz picks up where you left off.

-- selene: allow(incorrect_standard_library_use)
local Stats = if script then require(script.Parent.Stats) else require("./Stats")

local Quiz = {}

Quiz.QUESTIONS_PER_DAY = 3
Quiz.MAX_PROMPT = 70 -- characters, so prompts fit on a phone
Quiz.MAX_OPTION = 24
Quiz.MIN_OPTIONS = 2
Quiz.MAX_OPTIONS = 4
Quiz.SEED_MAX = 2147483646

export type Question = {
	id: string,
	stat: Stats.StatName,
	prompt: string,
	options: { string },
	answer: number,
}

-- Saved per player. `day` is the day the counts belong to.
export type Progress = {
	seed: number,
	day: number,
	answered: number,
	right: number,
}

-- What the client sees. No answer in here.
export type View = {
	number: number,
	total: number,
	prompt: string,
	stat: Stats.StatName,
	options: { string },
	hint: number?, -- a wrong option to grey out (side Bond quizHint perk), set by QuizService
}

export type AnswerResult = {
	progress: Progress,
	correct: boolean,
	correctIndex: number,
	stat: Stats.StatName,
	done: boolean,
}

-- Park-Miller random numbers. Small enough to stay exact in Luau numbers, same in Roblox and Lune.
local MODULUS = 2147483647
local MULTIPLIER = 48271

local function makeRng(seed: number): (number) -> number
	local state = seed % MODULUS
	if state <= 0 then
		state += MODULUS - 1
	end
	return function(n: number): number
		state = (state * MULTIPLIER) % MODULUS
		return (state % n) + 1
	end
end

local function shuffled<T>(list: { T }, rng: (number) -> number): { T }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = rng(i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

function Quiz.cleanSeed(seed: any): number?
	if type(seed) ~= "number" or seed ~= seed then
		return nil
	end
	local whole = math.floor(seed)
	if whole < 1 or whole > Quiz.SEED_MAX then
		return nil
	end
	return whole
end

function Quiz.newProgress(seed: number): Progress
	return { seed = assert(Quiz.cleanSeed(seed), "Bad quiz seed"), day = 0, answered = 0, right = 0 }
end

-- Cleans up a saved table. Missing or broken seed uses `fallbackSeed` and resets the counts.
function Quiz.fromSave(saved: any, fallbackSeed: number): Progress
	if type(saved) ~= "table" then
		return Quiz.newProgress(fallbackSeed)
	end
	local seed = Quiz.cleanSeed(saved.seed)
	if seed == nil then
		return Quiz.newProgress(fallbackSeed)
	end
	local function whole(value: any, max: number): number
		if type(value) ~= "number" or value ~= value then
			return 0
		end
		return math.clamp(math.floor(value), 0, max)
	end
	local answered = whole(saved.answered, Quiz.QUESTIONS_PER_DAY)
	return {
		seed = seed,
		day = whole(saved.day, math.huge),
		answered = answered,
		right = math.min(whole(saved.right, Quiz.QUESTIONS_PER_DAY), answered),
	}
end

-- Progress for `day`: same if it already is, otherwise counts reset for the new day.
local function forDay(progress: Progress, day: number): Progress
	if progress.day == day then
		return progress
	end
	return { seed = progress.seed, day = day, answered = 0, right = 0 }
end

-- Is there a quiz waiting? Only in the Morning, and only until all of today's questions are answered.
function Quiz.isDue(progress: Progress, day: number, block: string): boolean
	if block ~= "Morning" then
		return false
	end
	return forDay(progress, day).answered < Quiz.QUESTIONS_PER_DAY
end

-- Today's questions for this player, with options shuffled and `answer` pointing at the new spot.
function Quiz.questionsFor(bank: { Question }, seed: number, day: number): { Question }
	assert(#bank > 0, "Quiz bank is empty")
	local order = shuffled(bank, makeRng(seed))
	local result = {}
	for n = 1, Quiz.QUESTIONS_PER_DAY do
		-- Wraps around if the slice ever runs longer than the bank, but never repeats within a day
		-- as long as the bank has at least QUESTIONS_PER_DAY questions.
		local slot = ((day - 1) * Quiz.QUESTIONS_PER_DAY + (n - 1)) % #order + 1
		local q = order[slot]
		local indexes = {}
		for i = 1, #q.options do
			indexes[i] = i
		end
		local mixed = shuffled(indexes, makeRng(seed + day * 7919 + n * 104729))
		local options = {}
		local answer = 1
		for newIndex, oldIndex in mixed do
			options[newIndex] = q.options[oldIndex]
			if oldIndex == q.answer then
				answer = newIndex
			end
		end
		table.insert(result, {
			id = q.id,
			stat = q.stat,
			prompt = q.prompt,
			options = options,
			answer = answer,
		})
	end
	return result
end

-- The next question to show today, or nil if today's quiz is finished.
function Quiz.view(bank: { Question }, progress: Progress, day: number): View?
	local today = forDay(progress, day)
	if today.answered >= Quiz.QUESTIONS_PER_DAY then
		return nil
	end
	local q = Quiz.questionsFor(bank, today.seed, day)[today.answered + 1]
	return {
		number = today.answered + 1,
		total = Quiz.QUESTIONS_PER_DAY,
		prompt = q.prompt,
		stat = q.stat,
		options = table.clone(q.options),
	}
end

-- A wrong option of the current question to grey out (side Bond quizHint perk), or nil if no quiz.
-- Picked from the day's seed, so it doesn't change if you reopen the quiz.
function Quiz.hint(bank: { Question }, progress: Progress, day: number): number?
	local today = forDay(progress, day)
	if today.answered >= Quiz.QUESTIONS_PER_DAY then
		return nil
	end
	local q = Quiz.questionsFor(bank, today.seed, day)[today.answered + 1]
	local wrong = {}
	for i = 1, #q.options do
		if i ~= q.answer then
			table.insert(wrong, i)
		end
	end
	if #wrong == 0 then
		return nil
	end
	return wrong[(today.seed + today.answered) % #wrong + 1]
end

-- Answers the current question. Returns nil if there's nothing to answer or the choice is junk.
function Quiz.answer(bank: { Question }, progress: Progress, day: number, choice: any): AnswerResult?
	local today = forDay(progress, day)
	if today.answered >= Quiz.QUESTIONS_PER_DAY then
		return nil
	end
	local q = Quiz.questionsFor(bank, today.seed, day)[today.answered + 1]
	if type(choice) ~= "number" or choice ~= math.floor(choice) or choice < 1 or choice > #q.options then
		return nil
	end
	local correct = choice == q.answer
	local nextProgress: Progress = {
		seed = today.seed,
		day = day,
		answered = today.answered + 1,
		right = today.right + (if correct then 1 else 0),
	}
	return {
		progress = nextProgress,
		correct = correct,
		correctIndex = q.answer,
		stat = q.stat,
		done = nextProgress.answered >= Quiz.QUESTIONS_PER_DAY,
	}
end

-- Checks a question bank. Returns a list of problems (empty = all good).
function Quiz.validate(bank: { any }): { string }
	local problems = {}
	local function bad(id: any, why: string)
		table.insert(problems, tostring(id) .. ": " .. why)
	end
	if #bank < Quiz.QUESTIONS_PER_DAY then
		bad("bank", "needs at least " .. Quiz.QUESTIONS_PER_DAY .. " questions")
	end
	local seen = {}
	for i, q in bank do
		local id = if type(q.id) == "string" then q.id else "#" .. i
		if type(q.id) ~= "string" or q.id == "" then
			bad(id, "missing id")
		elseif seen[q.id] then
			bad(id, "duplicate id")
		end
		seen[id] = true
		if not Stats.isValid(q.stat) then
			bad(id, "unknown stat " .. tostring(q.stat))
		end
		if type(q.prompt) ~= "string" or q.prompt == "" then
			bad(id, "missing prompt")
		elseif #q.prompt > Quiz.MAX_PROMPT then
			bad(id, "prompt too long for a phone")
		end
		if type(q.options) ~= "table" or #q.options < Quiz.MIN_OPTIONS or #q.options > Quiz.MAX_OPTIONS then
			bad(id, "needs 2 to 4 options")
		else
			local texts = {}
			for _, option in q.options do
				if type(option) ~= "string" or option == "" then
					bad(id, "empty option")
				elseif #option > Quiz.MAX_OPTION then
					bad(id, "option too long: " .. option)
				elseif texts[option] then
					bad(id, "same option twice: " .. option)
				else
					texts[option] = true
				end
			end
			if type(q.answer) ~= "number" or q.options[q.answer] == nil then
				bad(id, "answer doesn't point at an option")
			end
		end
	end
	return problems
end

return Quiz
