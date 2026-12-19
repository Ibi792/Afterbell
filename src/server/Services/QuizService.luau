--!strict
-- Morning class quiz. When a player's calendar hits Morning, they get 3 quick questions.
-- Each right answer gives 1 point in that question's stat (via StatsService.gain).
-- Time can't move forward until the quiz is done. Progress saves as the "quiz" section,
-- so leaving mid-quiz picks up at the same question next time.
-- The server keeps the answers; the client only gets the question and says which option was tapped.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Quiz = require(ReplicatedStorage.Shared.Logic.Quiz)
local QuizQuestions = require(ReplicatedStorage.Shared.Data.QuizQuestions)
local SaveService = require(script.Parent.SaveService)
local CalendarService = require(script.Parent.CalendarService)
local StatsService = require(script.Parent.StatsService)
local DialogueService = require(script.Parent.DialogueService)
local EchoService = require(script.Parent.EchoService)
local SideBondService = require(script.Parent.SideBondService)

local QuizService = {}

local ANSWER_COOLDOWN = 0.4 -- seconds, stops double taps answering two questions
local START_RETRY = 1 -- seconds to wait if the player is mid-conversation

local bank = QuizQuestions :: { Quiz.Question }
local progress: { [Player]: Quiz.Progress } = {}
local active: { [Player]: boolean } = {}
local starting: { [Player]: boolean } = {}
local lastAnswer: { [Player]: number } = {}
local quizShow: RemoteEvent

local rng = Random.new()

export type Feedback = {
	correct: boolean,
	correctIndex: number,
	note: string?,
	summary: string?,
}

local function setActive(player: Player, on: boolean)
	active[player] = if on then true else nil
	player:SetAttribute("InQuiz", on)
end

local function send(player: Player, feedback: Feedback?)
	local calendar = CalendarService.get(player)
	local p = progress[player]
	local view = if calendar and p and active[player] then Quiz.view(bank, p, calendar.day) else nil
	-- Ms. Okafor's quiz hint perk: grey out one wrong answer.
	if view and calendar and p and SideBondService.hasPerk(player, "quizHint") then
		view.hint = Quiz.hint(bank, p, calendar.day)
	end
	quizShow:FireClient(player, view, feedback)
end

function QuizService.isActive(player: Player): boolean
	return active[player] == true
end

-- Time stands still while a quiz is open, or while today's quiz is waiting for a conversation to end.
local function holdsTime(player: Player): boolean
	if active[player] then
		return true
	end
	local calendar = CalendarService.get(player)
	local p = progress[player]
	return starting[player] == true
		and calendar ~= nil
		and p ~= nil
		and Quiz.isDue(p, calendar.day, calendar.block)
end

-- Starts today's quiz if one is due. Safe to call any time; does nothing if not due or already open.
local function maybeStart(player: Player)
	if active[player] or starting[player] then
		return
	end
	starting[player] = true
	-- Wait out a conversation, and the day 1 Echo pick (the quiz comes after it).
	while
		player.Parent ~= nil
		and (
			DialogueService.isTalking(player)
			or not EchoService.isLoaded(player)
			or EchoService.needsPick(player)
		)
	do
		task.wait(START_RETRY)
	end
	starting[player] = nil
	local calendar = CalendarService.get(player)
	local p = progress[player]
	if player.Parent == nil or calendar == nil or p == nil or active[player] then
		return
	end
	if Quiz.isDue(p, calendar.day, calendar.block) then
		setActive(player, true)
		send(player)
	end
end

local function onAnswer(player: Player, choice: any)
	if not active[player] then
		return
	end
	local now = os.clock()
	if lastAnswer[player] and now - lastAnswer[player] < ANSWER_COOLDOWN then
		return
	end
	local calendar = CalendarService.get(player)
	local p = progress[player]
	if calendar == nil or p == nil then
		return
	end
	local result = Quiz.answer(bank, p, calendar.day, choice)
	if result == nil then
		return
	end
	lastAnswer[player] = now
	progress[player] = result.progress

	local feedback: Feedback = { correct = result.correct, correctIndex = result.correctIndex }
	if result.correct then
		local gainResult, gained = StatsService.gain(player, result.stat, 1)
		if gainResult and gained > 0 then
			feedback.note = string.format("%s +%d", result.stat, gained)
		end
	end
	if result.done then
		setActive(player, false)
		feedback.summary = string.format("%d of %d right", result.progress.right, Quiz.QUESTIONS_PER_DAY)
	end
	send(player, feedback)
end

local function onPlayerAdded(player: Player)
	local saved = SaveService.load(player)
	if player.Parent == nil then
		return
	end
	progress[player] = Quiz.fromSave(saved.quiz, rng:NextInteger(1, Quiz.SEED_MAX))
	maybeStart(player)
end

function QuizService.start(remotes: Folder)
	local problems = Quiz.validate(bank)
	if #problems > 0 then
		warn("[QuizService] Quiz questions have problems:", table.concat(problems, "; "))
	end

	quizShow = Instance.new("RemoteEvent")
	quizShow.Name = "QuizShow"
	quizShow.Parent = remotes

	local quizAnswer = Instance.new("RemoteEvent")
	quizAnswer.Name = "QuizAnswer"
	quizAnswer.Parent = remotes
	quizAnswer.OnServerEvent:Connect(onAnswer)

	-- The client asks once its quiz UI is ready, in case the quiz started before that.
	local requestQuiz = Instance.new("RemoteEvent")
	requestQuiz.Name = "RequestQuiz"
	requestQuiz.Parent = remotes
	requestQuiz.OnServerEvent:Connect(function(player: Player)
		if active[player] then
			send(player)
		end
	end)

	CalendarService.onChanged(function(player: Player)
		maybeStart(player)
	end)
	CalendarService.addAdvanceGuard(holdsTime)

	SaveService.register("quiz", {
		get = function(player: Player)
			return progress[player]
		end,
		clear = function(player: Player)
			progress[player] = nil
			active[player] = nil
			starting[player] = nil
			lastAnswer[player] = nil
		end,
	})

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return QuizService
