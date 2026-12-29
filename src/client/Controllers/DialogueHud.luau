--!strict
-- Conversation UI (Notebook Riot v2, mockup "v2 Dialogue"). The server sends what to show (speaker, mood,
-- lines, options); this just draws it.
-- Layout: the speaker's portrait cuts in on the left behind a slanted ink panel, their name is stamped
-- across the scene, the line sits on a slanted paper strip at the bottom (tap anywhere to go on), and the
-- options fan in from the right as slanted strips in thumb reach. Nothing is pre-selected: a tap stamps.
-- The Narrator has no portrait or name. Gains ("Heart +1") stamp in near the top.
-- Colors and fonts come from Theme (Theme.Riot), so Isaac can retune them.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local SideBonds = require(ReplicatedStorage.Shared.Data.SideBonds)
local StoryCast = require(ReplicatedStorage.Shared.Data.StoryCast)
local Portraits = require(ReplicatedStorage.Shared.Data.Portraits)
local Names = require(ReplicatedStorage.Shared.Logic.Names)
local Portrait = require(ReplicatedStorage.Shared.Logic.Portrait)
local Theme = require(script.Parent.Parent.Theme)
local PortraitView = require(script.Parent.Parent.PortraitView)
local SoundController = require(script.Parent.SoundController)

local DialogueHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts

local BOX_HEIGHT = 156
local OPTION_HEIGHT = 60
local OPTION_WIDTH = 360
local CHARS_PER_SECOND = 60
-- Seconds a new node or its options must be up before a tap counts. Stops fast taps from picking an answer
-- that just popped up, and keeps taps slower than the server's cooldown (DialogueService.CHOOSE_COOLDOWN).
local TAP_GUARD = 0.25

type View = {
	dialogueId: string,
	speaker: string,
	mood: string?,
	lines: { string },
	options: { { index: number, text: string, silly: boolean? } },
	isLast: boolean,
}

local function speakerColor(id: string): { number }?
	local side = SideBonds[id]
	if side and side.color then
		return side.color
	end
	local c = Theme.Colors.Classmates[id]
	if c then
		return { math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255) }
	end
	local story = StoryCast[id]
	return if story then story.color else nil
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
	backdrop.BackgroundColor3 = DAY.Ink
	backdrop.BackgroundTransparency = 0.5
	backdrop.Parent = gui

	-- The portrait: a slanted ink panel on the left with the cut-out art standing in front of it.
	local panel = Instance.new("Frame")
	panel.Name = "PortraitPanel"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(0.36, 0, 0.5, 0)
	panel.Size = UDim2.new(0.6, 0, 1.8, 0)
	panel.Rotation = 12
	panel.BackgroundColor3 = DAY.Ink
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local holder = Instance.new("Frame") -- sized in offset; a UIScale fits it to the screen height
	holder.Name = "PortraitHolder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0, 1)
	holder.Position = UDim2.new(0, 8, 1, 0)
	holder.Size = UDim2.fromOffset(Portrait.WIDTH, Portrait.HEIGHT)
	holder.Parent = gui
	local holderScale = Instance.new("UIScale")
	holderScale.Parent = holder
	local canvas = Instance.new("Frame")
	canvas.Name = "Portrait"
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromScale(1, 1)
	canvas.Parent = holder

	local function fitPortrait()
		local h = gui.AbsoluteSize.Y
		holderScale.Scale = math.clamp(h * 0.92 / Portrait.HEIGHT, 0.6, 1.6)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPortrait)

	-- The speaker's name, stamped big across the scene, with a pink misprint behind it.
	local nameStamp = Instance.new("TextLabel")
	nameStamp.Name = "Speaker"
	nameStamp.BackgroundTransparency = 1
	nameStamp.AnchorPoint = Vector2.new(0, 1)
	nameStamp.Position = UDim2.new(0.26, 0, 1, -BOX_HEIGHT + 4)
	nameStamp.Size = UDim2.fromOffset(360, 74)
	nameStamp.Rotation = -9
	nameStamp.Font = FONTS.Display
	nameStamp.TextSize = 64
	nameStamp.TextXAlignment = Enum.TextXAlignment.Left
	nameStamp.TextColor3 = DAY.Paper
	nameStamp.TextStrokeColor3 = DAY.Ink
	nameStamp.TextStrokeTransparency = 0
	nameStamp.Parent = gui
	Theme.misprint(nameStamp, DAY.Pink, 6)

	-- The line, on a slanted paper strip along the bottom.
	local box = Instance.new("TextButton")
	box.Name = "SpeechBox"
	box.Text = ""
	box.AutoButtonColor = false
	box.AnchorPoint = Vector2.new(0, 1)
	box.Position = UDim2.new(0, -24, 1, 24)
	box.Size = UDim2.new(0.66, 0, 0, BOX_HEIGHT + 24)
	box.Rotation = -2
	box.BackgroundColor3 = DAY.Paper
	box.BorderSizePixel = 0
	box.Parent = gui
	local boxEdge = Instance.new("UIStroke")
	boxEdge.Color = DAY.Ink
	boxEdge.Thickness = 4
	boxEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxEdge.Parent = box
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(760, BOX_HEIGHT + 24)
	maxWidth.Parent = box

	local text = Instance.new("TextLabel")
	text.Name = "Line"
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 48, 0, 22)
	text.Size = UDim2.new(1, -96, 1, -76)
	text.Font = FONTS.Body
	text.TextSize = 22
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.TextColor3 = DAY.Ink
	text.Parent = box

	local hint = Instance.new("TextLabel")
	hint.Name = "TapHint"
	hint.BackgroundTransparency = 1
	hint.Position = UDim2.new(0, 48, 1, -54)
	hint.Size = UDim2.new(0, 200, 0, 24)
	hint.Font = FONTS.Hand
	hint.TextSize = 18
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.TextColor3 = DAY.Ink
	hint.Text = "tap to go on"
	hint.Parent = box

	-- Options fan in from the right, tilted, in thumb reach.
	local optionList = Instance.new("Frame")
	optionList.Name = "Options"
	optionList.BackgroundTransparency = 1
	optionList.AnchorPoint = Vector2.new(1, 0)
	optionList.Position = UDim2.new(1, 14, 0, 18)
	optionList.Size = UDim2.new(0.44, 0, 0, 0)
	optionList.AutomaticSize = Enum.AutomaticSize.Y
	optionList.Rotation = -8
	optionList.Parent = gui
	local optionWidth = Instance.new("UISizeConstraint")
	optionWidth.MaxSize = Vector2.new(OPTION_WIDTH, math.huge)
	optionWidth.Parent = optionList
	local optionLayout = Instance.new("UIListLayout")
	optionLayout.Padding = UDim.new(0, 12)
	optionLayout.SortOrder = Enum.SortOrder.LayoutOrder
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
	local readyAt = 0 -- os.clock() time when the next choice may be sent (see TAP_GUARD)
	local shownFace = "" -- speaker and mood on screen, so the art redraws only on a change

	local function clearOptions()
		for _, child in optionList:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
	end

	local function send(index: number)
		if waiting or os.clock() < readyAt then
			return
		end
		waiting = true
		clearOptions()
		dialogueChoose:FireServer(index)
	end

	local function showOptions(view: View)
		clearOptions()
		readyAt = os.clock() + TAP_GUARD
		for order, option in view.options do
			-- A slot in the list, so the button inside can slide in without fighting the layout.
			local slot = Instance.new("Frame")
			slot.Name = "Slot" .. option.index
			slot.LayoutOrder = order
			slot.BackgroundTransparency = 1
			slot.Size = UDim2.new(1, 0, 0, OPTION_HEIGHT)
			slot.Parent = optionList
			local silly = option.silly == true
			local button = Instance.new("TextButton")
			button.Name = "Option" .. option.index
			button.Size = UDim2.fromScale(1, 1)
			button.AutoButtonColor = false
			button.BackgroundColor3 = if silly then DAY.Highlighter else DAY.Ink
			button.BorderSizePixel = 0
			button.Font = FONTS.Body
			button.TextSize = 18
			button.TextWrapped = true
			button.TextXAlignment = Enum.TextXAlignment.Left
			button.TextColor3 = if silly then DAY.Ink else DAY.Paper
			button.Text = option.text
			button.Parent = slot
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, if silly then 44 else 22)
			pad.PaddingRight = UDim.new(0, 30)
			pad.Parent = button
			if silly then
				-- A little doodled diamond marks the silly answer.
				local mark = Instance.new("Frame")
				mark.Name = "SillyMark"
				mark.AnchorPoint = Vector2.new(0.5, 0.5)
				mark.Position = UDim2.new(0, -22, 0.5, 0)
				mark.Size = UDim2.fromOffset(14, 14)
				mark.Rotation = 45
				mark.BackgroundColor3 = DAY.Pink
				mark.BorderSizePixel = 0
				mark.Parent = button
				local edge = Instance.new("UIStroke")
				edge.Color = DAY.Ink
				edge.Thickness = 2
				edge.Parent = mark
			end
			Theme.stampOnTap(button)
			Theme.slideIn(button, Vector2.new(420, 0), (order - 1) * 0.07)
			button.Activated:Connect(function()
				send(option.index)
			end)
		end
	end

	local function atLastLine(view: View): boolean
		return lineIndex >= #view.lines
	end

	local function linesDone(view: View)
		if #view.options > 0 then
			showOptions(view)
			hint.Text = ""
		else
			hint.Text = if view.isLast then "tap to close" else "tap to go on"
		end
	end

	local function showLine(view: View)
		local line = view.lines[lineIndex]
		SoundController.play("talk")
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
				linesDone(view)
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
				linesDone(view)
			else
				hint.Text = "tap to go on"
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

	-- Gains stamp in near the top: "HEART +1".
	local function showNotes(notes: { string })
		for i, note in notes do
			local label = Instance.new("TextLabel")
			label.AnchorPoint = Vector2.new(0.5, 0)
			label.Position = UDim2.new(0.5, 0, 0, 24 + (i - 1) * 46)
			label.Size = UDim2.new(0, 200, 0, 40)
			label.AutomaticSize = Enum.AutomaticSize.X -- grows for "Grandpa Joe Bond +5 (Rank 2!)"
			label.Rotation = if i % 2 == 1 then 4 else -3
			label.BackgroundColor3 = DAY.Highlighter
			label.BorderSizePixel = 0
			label.Font = FONTS.Display
			label.TextSize = 26
			label.TextColor3 = DAY.Ink
			label.Text = string.upper(note)
			label.Parent = notesGui
			local edge = Instance.new("UIStroke")
			edge.Color = DAY.Ink
			edge.Thickness = 3
			edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			edge.Parent = label
			local notePad = Instance.new("UIPadding")
			notePad.PaddingLeft = UDim.new(0, 14)
			notePad.PaddingRight = UDim.new(0, 14)
			notePad.PaddingTop = UDim.new(0, 4)
			notePad.Parent = label
			Theme.stampIn(label, (i - 1) * 0.12)
			local fade = TweenService:Create(
				label,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.8),
				{ BackgroundTransparency = 1, TextTransparency = 1 }
			)
			fade.Completed:Connect(function()
				label:Destroy()
			end)
			TweenService:Create(
				edge,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.8),
				{ Transparency = 1 }
			):Play()
			fade:Play()
		end
	end

	-- Who's talking: their portrait (cut-in) and stamped name, or nothing for the Narrator.
	local function showSpeaker(view: View)
		local def = Portrait.forSpeaker(Portraits, view.speaker, speakerColor(view.speaker))
		local hasFace = def ~= nil
		panel.Visible = hasFace
		holder.Visible = hasFace
		nameStamp.Visible = hasFace
		local face = view.speaker .. ":" .. (view.mood or "normal")
		if def and face ~= shownFace then
			local newSpeaker = string.split(shownFace, ":")[1] ~= view.speaker
			shownFace = face
			PortraitView.drawFor(canvas, view.speaker, def, view.mood)
			if newSpeaker then
				nameStamp.Text = string.upper(Names.full(view.speaker, Classmates, SideBonds, StoryCast))
				Theme.slideIn(holder, Vector2.new(-260, 0))
				Theme.stampIn(nameStamp, 0.15)
			end
		elseif not def then
			shownFace = ""
		end
	end

	dialogueShow.OnClientEvent:Connect(function(view: View?, notes: { string }?)
		waiting = false
		readyAt = os.clock() + TAP_GUARD
		if notes then
			showNotes(notes)
		end
		current = view
		clearOptions()
		if view == nil then
			gui.Enabled = false
			shownFace = ""
			ProximityPromptService.Enabled = true
			return
		end
		if not gui.Enabled then
			fitPortrait()
			Theme.slideIn(box, Vector2.new(0, 220))
		end
		gui.Enabled = true
		ProximityPromptService.Enabled = false -- no "Talk" button over the conversation
		showSpeaker(view)
		lineIndex = 1
		showLine(view)
	end)
end

return DialogueHud
