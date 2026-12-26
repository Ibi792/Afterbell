--!strict
-- The calendar (Notebook Riot v2, mockup "v2 Hub HUD"): a slanted ink band top left with the weekday in
-- giant letters, the day number on a yellow sticker and the time of day on a highlighter swipe. Bottom
-- right, a big pink cut-corner NEXT that says where it goes ("to Evening") and breathes a little. In the
-- Evening it turns into the night-colored INTO THE UNDERSIDE, with a SKIP TONIGHT strip above it.
-- Once a second world is open, the Underside asks which world with a fan of strips in each world's colors.
-- The band sits below Roblox's own top bar (this ScreenGui keeps the inset), so the bar stays clear.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Calendar = require(ReplicatedStorage.Shared.Logic.Calendar)
local Worlds = require(ReplicatedStorage.Shared.Data.Worlds)
local Theme = require(script.Parent.Parent.Theme)

local CalendarHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local NIGHT = Theme.world(1)

local function text(parent: Instance, name: string, font: Enum.Font, size: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = color
	l.Parent = parent
	return l
end

function CalendarHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local calendarChanged = remotes:WaitForChild("CalendarChanged") :: RemoteEvent
	local requestAdvance = remotes:WaitForChild("RequestAdvance") :: RemoteEvent
	local requestCalendar = remotes:WaitForChild("RequestCalendar") :: RemoteEvent
	local enterUnderside = remotes:WaitForChild("EnterUnderside") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "CalendarHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false -- below Roblox's top bar
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The band. A pink misprint copy sits just behind the ink one.
	local band = Instance.new("Frame")
	band.Name = "DatePanel"
	band.BackgroundTransparency = 1
	band.Position = UDim2.fromOffset(-30, 50)
	band.Size = UDim2.fromOffset(330, 100)
	band.Rotation = -Theme.Riot.Slant
	band.Parent = gui
	local misprint = Instance.new("Frame")
	misprint.Name = "Misprint"
	misprint.Position = UDim2.fromOffset(9, 9)
	misprint.Size = UDim2.fromScale(1, 1)
	misprint.BackgroundColor3 = DAY.Pink
	misprint.BorderSizePixel = 0
	misprint.Parent = band
	local ink = Instance.new("Frame")
	ink.Name = "Ink"
	ink.Size = UDim2.fromScale(1, 1)
	ink.BackgroundColor3 = DAY.Ink
	ink.BorderSizePixel = 0
	ink.Parent = band

	local weekday = text(ink, "Weekday", FONTS.Display, 66, DAY.Paper)
	weekday.Position = UDim2.fromOffset(48, 4)
	weekday.Size = UDim2.fromOffset(170, 66)
	weekday.TextXAlignment = Enum.TextXAlignment.Left
	Theme.misprint(weekday, DAY.Pink, 4)

	local sticker = text(ink, "Day", FONTS.Display, 36, DAY.Ink)
	sticker.AnchorPoint = Vector2.new(0.5, 0.5)
	sticker.Position = UDim2.fromOffset(250, 40)
	sticker.Size = UDim2.fromOffset(58, 58)
	sticker.Rotation = 12
	sticker.BackgroundTransparency = 0
	sticker.BackgroundColor3 = DAY.Highlighter
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = sticker
	local stickerEdge = Instance.new("UIStroke")
	stickerEdge.Color = DAY.Paper
	stickerEdge.Thickness = 4
	stickerEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stickerEdge.Parent = sticker

	local block = text(ink, "Block", FONTS.Hand, 18, DAY.Ink)
	block.Position = UDim2.fromOffset(50, 70)
	block.Size = UDim2.fromOffset(0, 24)
	block.AutomaticSize = Enum.AutomaticSize.X
	block.BackgroundTransparency = 0
	block.BackgroundColor3 = DAY.Highlighter
	local blockPad = Instance.new("UIPadding")
	blockPad.PaddingLeft = UDim.new(0, 10)
	blockPad.PaddingRight = UDim.new(0, 10)
	blockPad.Parent = block

	local tired = text(ink, "Tired", FONTS.Display, 16, DAY.Paper)
	tired.Position = UDim2.fromOffset(200, 72)
	tired.Size = UDim2.fromOffset(70, 22)
	tired.BackgroundTransparency = 0
	tired.BackgroundColor3 = DAY.Pink
	tired.Text = "TIRED"
	tired.Visible = false

	-- NEXT: the big cut-corner block in the corner, with an ink shadow and a hand-written destination.
	local holder = Instance.new("Frame")
	holder.Name = "NextHolder"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(1, 1)
	holder.Position = UDim2.new(1, 18, 1, 14)
	holder.Size = UDim2.fromOffset(230, 132)
	holder.Rotation = -6
	holder.Parent = gui
	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.Position = UDim2.fromOffset(9, 9)
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.BackgroundColor3 = DAY.Ink
	shadow.BorderSizePixel = 0
	shadow.Parent = holder
	local button = Instance.new("TextButton")
	button.Name = "AdvanceButton"
	button.Size = UDim2.fromScale(1, 1)
	button.AutoButtonColor = false
	button.BackgroundColor3 = DAY.Pink
	button.BorderSizePixel = 0
	button.Text = ""
	button.Parent = holder
	local nextWord = text(button, "Word", FONTS.Display, 52, DAY.Ink)
	nextWord.Position = UDim2.fromOffset(34, 10)
	nextWord.Size = UDim2.new(1, -44, 0, 58)
	nextWord.TextXAlignment = Enum.TextXAlignment.Left
	nextWord.TextScaled = true
	nextWord.Text = "NEXT"
	local nextWhere = text(button, "Where", FONTS.Hand, 18, DAY.Ink)
	nextWhere.Position = UDim2.fromOffset(36, 70)
	nextWhere.Size = UDim2.new(1, -44, 0, 24)
	nextWhere.TextXAlignment = Enum.TextXAlignment.Left
	nextWhere.Text = "to After school"
	Theme.stampOnTap(button)
	-- It breathes, so it reads as the thing to press.
	local breathe = Instance.new("UIScale")
	breathe.Parent = holder
	TweenService:Create(
		breathe,
		TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.04 }
	):Play()

	-- Evening only: skip the Underside tonight and go straight to tomorrow.
	local skip = Instance.new("TextButton")
	skip.Name = "SkipButton"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -20, 1, -136)
	skip.Size = UDim2.fromOffset(190, 56)
	skip.Rotation = -6
	skip.AutoButtonColor = false
	skip.BackgroundColor3 = DAY.Paper
	skip.BorderSizePixel = 0
	skip.Font = FONTS.Display
	skip.TextColor3 = DAY.Ink
	skip.TextSize = 20
	skip.Text = "SKIP TONIGHT"
	skip.Visible = false
	skip.Parent = gui
	local skipEdge = Instance.new("UIStroke")
	skipEdge.Color = DAY.Ink
	skipEdge.Thickness = 3
	skipEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	skipEdge.Parent = skip
	Theme.stampOnTap(skip)

	local underside = false -- the big button means "Into the Underside" right now

	-- World picker: slanted strips in each world's own colors, newest world on top, Back under your thumb.
	local picker = Instance.new("Frame")
	picker.Name = "WorldPicker"
	picker.AnchorPoint = Vector2.new(1, 1)
	picker.Position = UDim2.new(1, -16, 1, -16)
	picker.Size = UDim2.new(0, 300, 0, 0)
	picker.AutomaticSize = Enum.AutomaticSize.Y
	picker.Rotation = -6
	picker.BackgroundTransparency = 1
	picker.Visible = false
	picker.Parent = gui
	local pickerLayout = Instance.new("UIListLayout")
	pickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pickerLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	pickerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	pickerLayout.Padding = UDim.new(0, 8)
	pickerLayout.Parent = picker
	-- With 4 or more worlds a single column runs off a phone held sideways, so the strips go two by two.
	local GRID_FROM = 4
	local pickerGrid = Instance.new("UIGridLayout")
	pickerGrid.SortOrder = Enum.SortOrder.LayoutOrder
	pickerGrid.FillDirection = Enum.FillDirection.Horizontal
	pickerGrid.VerticalAlignment = Enum.VerticalAlignment.Bottom
	pickerGrid.HorizontalAlignment = Enum.HorizontalAlignment.Right
	pickerGrid.CellSize = UDim2.new(0.5, -4, 0, 60)
	pickerGrid.CellPadding = UDim2.new(0, 8, 0, 8)

	local function pickerButton(
		name: string,
		label: string,
		fill: Color3,
		words: Color3,
		order: number
	): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.LayoutOrder = order
		b.Size = UDim2.new(1, 0, 0, 60)
		b.AutoButtonColor = false
		b.BackgroundColor3 = fill
		b.BorderSizePixel = 0
		b.Font = FONTS.Display
		b.TextColor3 = words
		b.TextSize = 22
		b.TextWrapped = true
		b.Text = label
		b.Parent = picker
		Theme.stampOnTap(b)
		return b
	end

	local function closePicker()
		picker.Visible = false
		local away = player:GetAttribute("InUnderside") == true
		holder.Visible = not away
		skip.Visible = not away and underside
	end

	local function openPicker(open: number)
		for _, child in picker:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		local shown = math.min(open, #Worlds)
		local grid = shown >= GRID_FROM
		pickerLayout.Parent = if grid then nil else picker
		pickerGrid.Parent = if grid then picker else nil
		picker.Size = UDim2.new(0, if grid then 360 else 300, 0, 0)
		for i = 1, shown do
			local w = Worlds[i]
			local colors = Theme.world(w.id)
			local b = pickerButton(
				"World" .. w.id,
				string.upper(string.format("%d · %s", w.id, w.name)),
				colors.main,
				colors.bg,
				100 - i
			)
			if grid then
				b.TextSize = 18
			end
			b.Activated:Connect(function()
				closePicker()
				enterUnderside:FireServer(w.id)
			end)
			Theme.slideIn(b, Vector2.new(360, 0), (open - i) * 0.06)
		end
		local back = pickerButton("Back", "BACK", DAY.Paper, DAY.Ink, 200)
		back.Size = UDim2.new(0.5, 0, 0, 56)
		back.Activated:Connect(closePicker)
		holder.Visible = false
		skip.Visible = false
		picker.Visible = true
	end

	button.Activated:Connect(function()
		if underside then
			local open = player:GetAttribute("WorldsOpen")
			if type(open) == "number" and open > 1 then
				openPicker(open)
			else
				enterUnderside:FireServer(1)
			end
		else
			requestAdvance:FireServer()
		end
	end)
	skip.Activated:Connect(function()
		requestAdvance:FireServer()
	end)

	-- Down in the Underside the run has its own buttons, so the calendar's step aside.
	local function updateVisible()
		local away = player:GetAttribute("InUnderside") == true
		if away then
			picker.Visible = false
		end
		holder.Visible = not away and not picker.Visible
		skip.Visible = not away and underside and not picker.Visible
		band.Visible = not away
	end
	player:GetAttributeChangedSignal("InUnderside"):Connect(updateVisible)

	local shownDay = -1
	calendarChanged.OnClientEvent:Connect(function(state: any, _label: string, canEnterUnderside: boolean)
		local day = if type(state) == "table" and type(state.day) == "number" then state.day else 1
		local blockId = if type(state) == "table" then state.block else "Morning"
		weekday.Text = Calendar.weekday(day)
		sticker.Text = tostring(day)
		block.Text = string.upper(Calendar.BlockLabels[blockId] or tostring(blockId))
		tired.Visible = type(state) == "table" and Calendar.isTired(state)
		if day ~= shownDay then
			shownDay = day
			Theme.slideIn(band, Vector2.new(-420, 0))
		end
		underside = false
		picker.Visible = false
		if canEnterUnderside then
			underside = true
			button.BackgroundColor3 = NIGHT.main
			nextWord.Text = "UNDERSIDE"
			nextWhere.Text = "into the night"
		else
			button.BackgroundColor3 = DAY.Pink
			nextWord.Text = "NEXT"
			nextWhere.Text = if type(state) == "table" then Calendar.nextLabel(state) else ""
		end
		updateVisible()
	end)

	requestCalendar:FireServer()
end

return CalendarHud
