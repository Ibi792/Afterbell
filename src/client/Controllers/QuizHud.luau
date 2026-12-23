--!strict
-- Morning class quiz UI. The server sends one question at a time (no answer included);
-- this draws it and says which option was tapped. After a tap it shows right or wrong for a moment,
-- then the next question, then a short "2 of 3 right" before closing.
-- Phone layout: question card up top, big answer buttons stacked bottom-right in thumb reach.
-- Notebook Riot v2: the question on ruled notebook paper with a margin line and a POP QUIZ! tape label,
-- answers fanned in as slanted ink strips, and a RIGHT! or NOPE! stamp after each tap.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local QuizHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local INK = DAY.Ink
local PAPER = DAY.Paper
local ACCENT = DAY.Highlighter
local BUTTON = DAY.Ink
local RIGHT = DAY.Teal
local WRONG = DAY.Pink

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

	-- The question on a page of notebook paper: ruled lines, a pink margin, tilted a little.
	local card = Instance.new("Frame")
	card.Name = "QuestionCard"
	card.Position = UDim2.new(0, 20, 0, 40)
	card.Size = UDim2.new(0.52, 0, 0, 170)
	card.Rotation = -3
	card.BackgroundColor3 = PAPER
	card.BorderSizePixel = 0
	card.Parent = gui
	local cardEdge = Instance.new("UIStroke")
	cardEdge.Color = INK
	cardEdge.Thickness = 4
	cardEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cardEdge.Parent = card
	for i = 1, 5 do
		local rule = Instance.new("Frame")
		rule.Name = "Rule"
		rule.Position = UDim2.new(0, 0, 0, 22 + i * 26)
		rule.Size = UDim2.new(1, 0, 0, 1)
		rule.BackgroundColor3 = DAY.Rule
		rule.BorderSizePixel = 0
		rule.Parent = card
	end
	local margin = Instance.new("Frame")
	margin.Name = "Margin"
	margin.Position = UDim2.new(0, 26, 0, 0)
	margin.Size = UDim2.new(0, 2, 1, 0)
	margin.BackgroundColor3 = DAY.Margin
	margin.BorderSizePixel = 0
	margin.Parent = card
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(560, 170)
	maxWidth.Parent = card

	local tag = Instance.new("TextLabel")
	tag.Name = "Tag"
	tag.Position = UDim2.new(0, 30, 0, -20)
	tag.Size = UDim2.new(0, 0, 0, 36)
	tag.AutomaticSize = Enum.AutomaticSize.X
	tag.Rotation = -4
	tag.BackgroundColor3 = ACCENT
	tag.BorderSizePixel = 0
	tag.Font = FONTS.Display
	tag.TextSize = 24
	tag.TextColor3 = INK
	tag.Parent = card
	local tagPad = Instance.new("UIPadding")
	tagPad.PaddingLeft = UDim.new(0, 14)
	tagPad.PaddingRight = UDim.new(0, 14)
	tagPad.PaddingTop = UDim.new(0, 4)
	tagPad.Parent = tag

	local prompt = Instance.new("TextLabel")
	prompt.Name = "Prompt"
	prompt.BackgroundTransparency = 1
	prompt.Position = UDim2.new(0, 40, 0, 26)
	prompt.Size = UDim2.new(1, -56, 1, -62)
	prompt.Font = FONTS.Body
	prompt.TextSize = 22
	prompt.TextWrapped = true
	prompt.TextXAlignment = Enum.TextXAlignment.Left
	prompt.TextYAlignment = Enum.TextYAlignment.Top
	prompt.TextColor3 = INK
	prompt.Parent = card

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.AnchorPoint = Vector2.new(0, 1)
	status.Position = UDim2.new(0, 40, 1, -8)
	status.Size = UDim2.new(1, -56, 0, 24)
	status.Font = FONTS.Hand
	status.TextSize = 18
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextColor3 = INK
	status.Parent = card

	local optionList = Instance.new("Frame")
	optionList.Name = "Options"
	optionList.BackgroundTransparency = 1
	optionList.AnchorPoint = Vector2.new(1, 1)
	optionList.Position = UDim2.new(1, -8, 1, -20)
	optionList.Size = UDim2.new(0.44, 0, 0, 0)
	optionList.AutomaticSize = Enum.AutomaticSize.Y
	optionList.Rotation = -6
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
		tag.Text = string.format("POP QUIZ! %d/%d", view.number, view.total)
		prompt.Text = view.prompt
		status.Text = "get it right for " .. view.stat .. " +1"
		status.TextColor3 = INK
		clearOptions()
		waiting = false
		for i, text in view.options do
			local button = Instance.new("TextButton")
			button.Name = "Option" .. i
			button.LayoutOrder = i
			button.Size = UDim2.new(1, 0, 0, OPTION_HEIGHT)
			button.AutoButtonColor = false
			button.BackgroundColor3 = BUTTON
			button.BorderSizePixel = 0
			button.Font = FONTS.Body
			button.TextSize = 20
			button.TextWrapped = true
			button.TextColor3 = PAPER
			button.Text = text
			Theme.stampOnTap(button)
			if view.hint == i then
				-- Ms. Okafor's hint: this one's wrong. Still tappable, just faded.
				button.BackgroundTransparency = 0.6
				button.TextTransparency = 0.6
			end
			button.Parent = optionList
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
		for i, button in buttons do
			Theme.stampIn(button, (i - 1) * 0.06)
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
		local text = if feedback.correct then "nice!" else "not quite."
		if feedback.note then
			text ..= " " .. feedback.note
		end
		status.Text = text
		status.TextColor3 = INK
		-- A big stamp over the page.
		local stamp = Instance.new("TextLabel")
		stamp.Name = "Stamp"
		stamp.AnchorPoint = Vector2.new(0.5, 0.5)
		stamp.Position = UDim2.new(0.28, 0, 0, 230)
		stamp.Size = UDim2.fromOffset(210, 62)
		stamp.Rotation = if feedback.correct then -10 else 8
		stamp.BackgroundColor3 = if feedback.correct then RIGHT else WRONG
		stamp.BorderSizePixel = 0
		stamp.Font = FONTS.Display
		stamp.TextSize = 40
		stamp.TextColor3 = INK
		stamp.Text = if feedback.correct then "RIGHT!" else "NOPE!"
		stamp.Parent = gui
		local edge = Instance.new("UIStroke")
		edge.Color = INK
		edge.Thickness = 4
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Parent = stamp
		Theme.stampIn(stamp)
		task.delay(FEEDBACK_TIME, function()
			stamp:Destroy()
		end)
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
				tag.Text = "CLASS DISMISSED"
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
