--!strict
-- Conversation UI. The server sends what to show (speaker, lines, options); this just draws it.
-- Phone layout: speech box along the bottom, tap anywhere to go to the next line,
-- big option buttons stacked bottom-right in thumb reach. Small "+1 Heart" notes pop up top-center.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)

local DialogueHud = {}

local INK = Color3.fromRGB(20, 20, 28)
local PAPER = Color3.fromRGB(250, 246, 238)
local ACCENT = Color3.fromRGB(255, 200, 90)
local BUTTON = Color3.fromRGB(45, 45, 60)

local BOX_HEIGHT = 150
local OPTION_HEIGHT = 60
local OPTION_WIDTH = 380
local CHARS_PER_SECOND = 60

type View = {
	dialogueId: string,
	speaker: string,
	lines: { string },
	options: { { index: number, text: string } },
	isLast: boolean,
}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function speakerName(id: string): string
	local mate = Classmates[id]
	return if mate then mate.name else id
end

function DialogueHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local dialogueShow = remotes:WaitForChild("DialogueShow") :: RemoteEvent
	local dialogueChoose = remotes:WaitForChild("DialogueChoose") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "DialogueHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10 -- above the calendar and stats
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Full-screen tap area. Also stops taps reaching the HUD underneath (like the calendar's Next).
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = INK
	backdrop.BackgroundTransparency = 0.6
	backdrop.Parent = gui

	local box = Instance.new("TextButton")
	box.Name = "SpeechBox"
	box.Text = ""
	box.AutoButtonColor = false
	box.AnchorPoint = Vector2.new(0.5, 1)
	box.Position = UDim2.new(0.5, 0, 1, -16)
	box.Size = UDim2.new(1, -32, 0, BOX_HEIGHT)
	box.BackgroundColor3 = PAPER
	box.Parent = gui
	corner(box, 14)
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(900, BOX_HEIGHT)
	maxWidth.Parent = box

	local nameTag = Instance.new("TextLabel")
	nameTag.Name = "Speaker"
	nameTag.Position = UDim2.new(0, 16, 0, -18)
	nameTag.Size = UDim2.new(0, 170, 0, 36)
	nameTag.Rotation = -2
	nameTag.BackgroundColor3 = ACCENT
	nameTag.Font = Enum.Font.GothamBlack
	nameTag.TextSize = 20
	nameTag.TextColor3 = INK
	nameTag.Parent = box
	corner(nameTag, 8)

	local text = Instance.new("TextLabel")
	text.Name = "Line"
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 20, 0, 26)
	text.Size = UDim2.new(1, -40, 1, -46)
	text.Font = Enum.Font.GothamMedium
	text.TextSize = 22
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.TextColor3 = INK
	text.Parent = box

	local hint = Instance.new("TextLabel")
	hint.Name = "TapHint"
	hint.BackgroundTransparency = 1
	hint.AnchorPoint = Vector2.new(1, 1)
	hint.Position = UDim2.new(1, -14, 1, -8)
	hint.Size = UDim2.new(0, 120, 0, 20)
	hint.Font = Enum.Font.GothamBold
	hint.TextSize = 15
	hint.TextXAlignment = Enum.TextXAlignment.Right
	hint.TextColor3 = Color3.fromRGB(120, 120, 140)
	hint.Text = "tap to continue"
	hint.Parent = box

	-- Options stack upward from just above the speech box, right side.
	local optionList = Instance.new("Frame")
	optionList.Name = "Options"
	optionList.BackgroundTransparency = 1
	optionList.AnchorPoint = Vector2.new(1, 1)
	optionList.Position = UDim2.new(1, -16, 1, -(BOX_HEIGHT + 30))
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

	local notesGui = Instance.new("ScreenGui")
	notesGui.Name = "DialogueNotes"
	notesGui.ResetOnSpawn = false
	notesGui.DisplayOrder = 11
	notesGui.Parent = player:WaitForChild("PlayerGui")

	local current: View? = nil
	local lineIndex = 1
	local typing: Tween? = nil
	local waiting = false -- sent a choice, waiting for the server

	local function clearOptions()
		for _, child in optionList:GetChildren() do
			if child:IsA("GuiButton") then
				child:Destroy()
			end
		end
	end

	local function send(index: number)
		if waiting then
			return
		end
		waiting = true
		clearOptions()
		dialogueChoose:FireServer(index)
	end

	local function showOptions(view: View)
		clearOptions()
		for order, option in view.options do
			local button = Instance.new("TextButton")
			button.Name = "Option" .. option.index
			button.LayoutOrder = order
			button.Size = UDim2.new(1, 0, 0, OPTION_HEIGHT)
			button.BackgroundColor3 = BUTTON
			button.Font = Enum.Font.GothamBold
			button.TextSize = 19
			button.TextWrapped = true
			button.TextColor3 = PAPER
			button.Text = option.text
			button.Parent = optionList
			corner(button, 12)
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 14)
			pad.PaddingRight = UDim.new(0, 14)
			pad.Parent = button
			button.Activated:Connect(function()
				send(option.index)
			end)
		end
	end

	local function atLastLine(view: View): boolean
		return lineIndex >= #view.lines
	end

	local function showLine(view: View)
		local line = view.lines[lineIndex]
		text.Text = line
		text.MaxVisibleGraphemes = 0
		if typing then
			typing:Cancel()
		end
		local length = utf8.len(line) or #line
		typing = TweenService:Create(
			text,
			TweenInfo.new(length / CHARS_PER_SECOND, Enum.EasingStyle.Linear),
			{ MaxVisibleGraphemes = length }
		)
		local thisTween = typing :: Tween
		thisTween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and current == view and atLastLine(view) then
				if #view.options > 0 then
					showOptions(view)
					hint.Text = ""
				else
					hint.Text = if view.isLast then "tap to close" else "tap to continue"
				end
			end
		end)
		hint.Text = ""
		thisTween:Play()
	end

	-- Tap: finish the typing, or go to the next line, or (on a node without options) continue.
	local function onTap()
		local view = current
		if view == nil or waiting then
			return
		end
		if typing and typing.PlaybackState == Enum.PlaybackState.Playing then
			typing:Cancel()
			text.MaxVisibleGraphemes = -1
			if atLastLine(view) then
				if #view.options > 0 then
					showOptions(view)
					hint.Text = ""
				else
					hint.Text = if view.isLast then "tap to close" else "tap to continue"
				end
			else
				hint.Text = "tap to continue"
			end
			return
		end
		if not atLastLine(view) then
			lineIndex += 1
			showLine(view)
		elseif #view.options == 0 then
			send(0)
		end
	end

	backdrop.Activated:Connect(onTap)
	box.Activated:Connect(onTap)

	local function showNotes(notes: { string })
		for i, note in notes do
			local label = Instance.new("TextLabel")
			label.AnchorPoint = Vector2.new(0.5, 0)
			label.Position = UDim2.new(0.5, 0, 0, 110 + (i - 1) * 40)
			label.Size = UDim2.new(0, 240, 0, 34)
			label.BackgroundColor3 = ACCENT
			label.Font = Enum.Font.GothamBlack
			label.TextSize = 18
			label.TextColor3 = INK
			label.Text = note
			label.Parent = notesGui
			corner(label, 8)
			local fade = TweenService:Create(
				label,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.6),
				{ BackgroundTransparency = 1, TextTransparency = 1 }
			)
			fade.Completed:Connect(function()
				label:Destroy()
			end)
			fade:Play()
		end
	end

	dialogueShow.OnClientEvent:Connect(function(view: View?, notes: { string }?)
		waiting = false
		if notes then
			showNotes(notes)
		end
		current = view
		clearOptions()
		if view == nil then
			gui.Enabled = false
			ProximityPromptService.Enabled = true
			return
		end
		gui.Enabled = true
		ProximityPromptService.Enabled = false -- no "Talk" button over the conversation
		nameTag.Text = speakerName(view.speaker)
		lineIndex = 1
		showLine(view)
	end)
end

return DialogueHud
