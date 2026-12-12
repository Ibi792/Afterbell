local Quiz = require("../src/shared/Logic/Quiz")
local QuizQuestions = require("../src/shared/Data/QuizQuestions")
local Calendar = require("../src/shared/Logic/Calendar")

local bank = QuizQuestions :: any

return function(t)
	t.test("the question bank is valid", function()
		local problems = Quiz.validate(bank)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("validate catches broken questions", function()
		local broken = {
			{ id = "a", stat = "Smarts", prompt = "Q?", options = { "x", "y" }, answer = 3 },
			{ id = "a", stat = "Luck", prompt = "Q?", options = { "x" }, answer = 1 },
			{ id = "c", stat = "Heart", prompt = string.rep("q", 200), options = { "x", "x" }, answer = 1 },
		}
		local problems = table.concat(Quiz.validate(broken), "\n")
		t.ok(string.find(problems, "answer doesn't point"), "bad answer index")
		t.ok(string.find(problems, "duplicate id"), "duplicate id")
		t.ok(string.find(problems, "unknown stat"), "bad stat")
		t.ok(string.find(problems, "2 to 4 options"), "too few options")
		t.ok(string.find(problems, "too long"), "long prompt")
		t.ok(string.find(problems, "same option twice"), "duplicate option")
	end)

	t.test("bank is big enough for the whole slice with no repeats", function()
		t.ok(#bank >= Calendar.SLICE_DAYS * Quiz.QUESTIONS_PER_DAY)
		for seed = 1, 200 do
			local seen = {}
			for day = 1, Calendar.SLICE_DAYS do
				for _, q in Quiz.questionsFor(bank, seed * 9973, day) do
					t.ok(not seen[q.id], "seed " .. seed .. " repeats " .. q.id)
					seen[q.id] = true
				end
			end
		end
	end)

	t.test("shuffled options keep the right answer", function()
		local byId = {}
		for _, q in bank do
			byId[q.id] = q
		end
		for seed = 1, 100 do
			for day = 1, Calendar.SLICE_DAYS do
				for _, q in Quiz.questionsFor(bank, seed * 31337, day) do
					local original = byId[q.id]
					t.eq(q.options[q.answer], original.options[original.answer], q.id)
					t.eq(#q.options, #original.options)
				end
			end
		end
	end)

	t.test("right answers move around between players", function()
		local positions = {}
		for seed = 1, 60 do
			local q = Quiz.questionsFor(bank, seed * 7, 1)[1]
			positions[q.answer] = true
		end
		t.ok(positions[1] and positions[2] and positions[3], "answer lands in every slot")
	end)

	t.test("same seed and day gives the same questions", function()
		local a = Quiz.questionsFor(bank, 4242, 2)
		local b = Quiz.questionsFor(bank, 4242, 2)
		for i = 1, Quiz.QUESTIONS_PER_DAY do
			t.eq(a[i].id, b[i].id)
			t.eq(a[i].answer, b[i].answer)
		end
	end)

	t.test("quiz is due each Morning until answered", function()
		local p = Quiz.newProgress(123)
		t.ok(Quiz.isDue(p, 1, "Morning"))
		t.ok(not Quiz.isDue(p, 1, "AfterSchool"))
		t.ok(not Quiz.isDue(p, 1, "Evening"))
		local done = { seed = 123, day = 1, answered = 3, right = 2 }
		t.ok(not Quiz.isDue(done, 1, "Morning"), "finished today")
		t.ok(Quiz.isDue(done, 2, "Morning"), "new day, new quiz")
		local half = { seed = 123, day = 1, answered = 1, right = 1 }
		t.ok(Quiz.isDue(half, 1, "Morning"), "left mid quiz, still due")
	end)

	t.test("a full quiz: right answers count, wrong ones don't", function()
		local p = Quiz.newProgress(55)
		local questions = Quiz.questionsFor(bank, 55, 1)
		local view = Quiz.view(bank, p, 1) :: any
		t.eq(view.number, 1)
		t.eq(view.total, 3)
		t.eq(view.answer, nil, "client view hides the answer")
		t.eq(view.prompt, questions[1].prompt)

		local r1 = Quiz.answer(bank, p, 1, questions[1].answer) :: any
		t.ok(r1.correct)
		t.eq(r1.stat, questions[1].stat)
		t.ok(not r1.done)

		local wrong = questions[2].answer % #questions[2].options + 1
		local r2 = Quiz.answer(bank, r1.progress, 1, wrong) :: any
		t.ok(not r2.correct)
		t.eq(r2.correctIndex, questions[2].answer)
		t.eq((Quiz.view(bank, r2.progress, 1) :: any).number, 3)

		local r3 = Quiz.answer(bank, r2.progress, 1, questions[3].answer) :: any
		t.ok(r3.done)
		t.eq(r3.progress.answered, 3)
		t.eq(r3.progress.right, 2)
		t.eq(Quiz.view(bank, r3.progress, 1), nil)
		t.eq(Quiz.answer(bank, r3.progress, 1, 1), nil, "can't answer past the end")
	end)

	t.test("junk answers are ignored", function()
		local p = Quiz.newProgress(9)
		t.eq(Quiz.answer(bank, p, 1, 0), nil)
		t.eq(Quiz.answer(bank, p, 1, 99), nil)
		t.eq(Quiz.answer(bank, p, 1, 1.5), nil)
		t.eq(Quiz.answer(bank, p, 1, "1"), nil)
		t.eq(Quiz.answer(bank, p, 1, 0 / 0), nil)
	end)

	t.test("old day progress resets on a new day", function()
		local old = { seed = 77, day = 1, answered = 3, right = 3 }
		local r = Quiz.answer(bank, old, 2, 1) :: any
		t.eq(r.progress.day, 2)
		t.eq(r.progress.answered, 1)
	end)

	t.test("fromSave cleans junk", function()
		local fresh = Quiz.fromSave(nil, 500)
		t.eq(fresh.seed, 500)
		t.eq(fresh.answered, 0)
		local fixed = Quiz.fromSave({ seed = 42.9, day = 2, answered = 99, right = 50 }, 500)
		t.eq(fixed.seed, 42)
		t.eq(fixed.answered, 3)
		t.eq(fixed.right, 3)
		t.eq(Quiz.fromSave({ seed = -1, day = 3 }, 500).seed, 500)
		t.eq(Quiz.fromSave({ seed = "x" }, 500).seed, 500)
		t.eq(Quiz.fromSave({ seed = 10, answered = "x", right = 0 / 0 }, 500).answered, 0)
	end)
end
