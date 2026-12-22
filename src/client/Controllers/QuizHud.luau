--!strict
-- Morning class quiz UI. The server sends one question at a time (no answer included);
-- this draws it and says which option was tapped. After a tap it shows right or wrong for a moment,
-- then the next question, then a short "2 of 3 right" before closing.
-- Phone layout: question card up top, big answer buttons stacked bottom-right in thumb reach.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local QuizHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local ACCENT = Theme.Colors.Quiz
local BUTTON = Theme.Colors.Button
local RIGHT = Theme.Colors.Right
local WRONG = Theme.Colors.Wrong

local OPTION_HEIGHT = 64
local OPTION_WIDTH = 380
local FEEDBACK_TIME = 1.3 -- seconds to show right/wrong before the next question
local SUMMARY_TIME = 2 -- seconds to show the final score

type View = {
	number: number,
	total: number,
	prompt: string,
	stat: string,
	options: { string },
	hint: number?, -- a wrong answer to grey out (Ms. Okafor's perk)
}

type Feedback = {
	correct: boolean,
	correctIndex: number,
	note: string?,
	summary: string?,
}

local corner = Theme.corner

function QuizHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local quizShow = remotes:WaitForChild("QuizShow") :: RemoteEvent
	local quizAnswer = remotes:WaitForChild("QuizAnswer") :: RemoteEvent
	local requestQuiz = remotes:WaitForChild("RequestQuiz") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "QuizHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 15 -- above the HUD and dialogue
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Full-screen cover so taps can't reach the calendar's Next button underneath.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = INK
	backdrop.BackgroundTransparency = 0.45
	backdrop.Parent = gui

	local card = Instance.new("Frame")
	card.Name = "QuestionCard"
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 84)
	card.Size = UDim2.new(1, -32, 0, 150)
	card.BackgroundColor3 = PAPER
	card.Parent = gui
	corner(card, 14)
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(700, 150)
	maxWidth.Parent = card

	local tag = Instance.new("TextLabel")
	tag.Name = "Tag"
	tag.Position = UDim2.new(0, 16, 0, -18)
	tag.Size = UDim2.new(0, 210, 0, 36)
	tag.Rotation = -2
	tag.BackgroundColor3 = ACCENT
	tag.Font = Theme.Fonts.Title
	tag.TextSize = 19
	tag.TextColor3 = PAPER
	tag.Parent = card
	corner(tag, 8)

	local prompt = Instance.new("TextLabel")
	prompt.Name = "Prompt"
	prompt.BackgroundTransparency = 1
	prompt.Position = UDim2.new(0, 20, 0, 28)
	prompt.Size = UDim2.new(1, -40, 1, -64)
	prompt.Font = Theme.Fonts.Bold
	prompt.TextSize = 24
	prompt.TextWrapped = true
	prompt.TextXAlignment = Enum.TextXAlignment.Left
	prompt.TextYAlignment = Enum.TextYAlignment.Top
	prompt.TextColor3 = INK
	prompt.Parent = card

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.AnchorPoint = Vector2.new(0, 1)
	status.Position = UDim2.new(0, 20, 1, -10)
	status.Size = UDim2.new(1, -40, 0, 24)
	status.Font = Theme.Fonts.Title
	status.TextSize = 20
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextColor3 = INK
	status.Parent = card

	local optionList = Instance.new("Frame")
	optionList.Name = "Options"
	optionList.BackgroundTransparency = 1
	optionList.AnchorPoint = Vector2.new(1, 1)
	optionList.Position = UDim2.new(1, -16, 1, -20)
	optionList.Size = UDim2.new(0.9, 0, 0, 0)
	optionList.AutomaticSize = Enum.AutomaticSize.Y
	optionList.Parent = gui
	local optionWidth = Instance.new("UISizeConstraint")
	optionWidth.MaxSize = Vector2.new(OPTION_WIDTH, math.huge)
	optionWidth.Parent = optionList
	local optionLayout = Instance.new("UIListLayout")
	optionLayout.Padding = UDim.new(0, 10)
	optionLayout.SortOrder = Enum.SortOrder.LayoutOrder
	optionLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	optionLayout.Parent = optionList

	local buttons: { TextButton } = {}
	local waiting = false -- tapped an answer, waiting for the server
	local lastPicked = 0
	local showToken = 0 -- bumps on every server message so old delayed updates don't win

	local function clearOptions()
		for _, button in buttons do
			button:Destroy()
		end
		buttons = {}
	end

	local function close()
		clearOptions()
		gui.Enabled = false
		ProximityPromptService.Enabled = true
	end

	local function render(view: View)
		gui.Enabled = true
		ProximityPromptService.Enabled = false -- no "Talk" buttons over the quiz
		tag.Text = string.format("Pop quiz! %d/%d", view.number, view.total)
		prompt.Text = view.prompt
		status.Text = "Get it right for " .. view.stat .. " +1"
		status.TextColor3 = Theme.Colors.Muted
		clearOptions()
		waiting = false
		for i, text in view.options do
			local button = Instance.new("TextButton")
			button.Name = "Option" .. i
			button.LayoutOrder = i
			button.Size = UDim2.new(1, 0, 0, OPTION_HEIGHT)
			button.BackgroundColor3 = BUTTON
			button.Font = Theme.Fonts.Bold
			button.TextSize = 21
			button.TextWrapped = true
			button.TextColor3 = PAPER
			button.Text = text
			if view.hint == i then
				-- Ms. Okafor's hint: this one's wrong. Still tappable, just faded.
				button.BackgroundTransparency = 0.6
				button.TextTransparency = 0.6
			end
			button.Parent = optionList
			corner(button, 12)
			button.Activated:Connect(function()
				if waiting then
					return
				end
				waiting = true
				lastPicked = i
				quizAnswer:FireServer(i)
			end)
			table.insert(buttons, button)
		end
	end

	local function showFeedback(feedback: Feedback)
		SoundController.play(if feedback.correct then "quiz_right" else "quiz_wrong")
		for i, button in buttons do
			button.AutoButtonColor = false
			if i == feedback.correctIndex then
				button.BackgroundColor3 = RIGHT
			elseif i == lastPicked then
				button.BackgroundColor3 = WRONG
			end
		end
		local text = if feedback.correct then "Right!" else "Not quite."
		if feedback.note then
			text ..= " " .. feedback.note
		end
		status.Text = text
		status.TextColor3 = if feedback.correct then RIGHT else WRONG
	end

	quizShow.OnClientEvent:Connect(function(view: View?, feedback: Feedback?)
		showToken += 1
		local token = showToken
		if feedback == nil then
			if view then
				render(view)
			else
				close()
			end
			return
		end

		local result: Feedback = feedback
		showFeedback(result)
		task.delay(FEEDBACK_TIME, function()
			if token ~= showToken then
				return
			end
			if view then
				render(view)
				return
			end
			if result.summary then
				clearOptions()
				tag.Text = "Class dismissed"
				prompt.Text = result.summary .. ". See you after school!"
				status.Text = ""
				task.delay(SUMMARY_TIME, function()
					if token == showToken then
						close()
					end
				end)
			else
				close()
			end
		end)
	end)

	requestQuiz:FireServer()
end

return QuizHud
