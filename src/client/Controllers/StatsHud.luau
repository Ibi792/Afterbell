--!strict
-- Small panel on the left: your active Echo's name and level with an XP bar on top, then the social stats
-- (Nerve, Heart, Style, Smarts), plus a pop-up when a stat ranks up.
-- The level comes from player attributes LevelService sets (ActiveEcho, Level, LevelXp, LevelNext).
-- Notebook Riot v2: slanted ink strips under the calendar band, the stat name in big letters, rank pips in
-- the stat's color and a thin progress line; the Echo level on a paper strip; RANK UP stamps in.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local StatsHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local INK = DAY.Ink
local PAPER = DAY.Paper
local DIM = Color3.fromRGB(70, 62, 96)
local COLORS = Theme.Colors.Stats

local ROW_HEIGHT = 26
local PANEL_WIDTH = 196

type Row = {
	pips: { Frame },
	fill: Frame,
}

local function makeRow(parent: Instance, name: Stats.StatName, order: number): Row
	local row = Instance.new("Frame")
	row.Name = name
	row.BackgroundColor3 = INK
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, -(order % 2) * 10, 0, ROW_HEIGHT)
	row.LayoutOrder = order
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 10, 0, 1)
	label.Size = UDim2.new(0, 84, 0, 22)
	label.Font = FONTS.Display
	label.TextSize = 17
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = PAPER
	label.Text = string.upper(name)
	label.Parent = row

	local pips = {}
	for i = 1, Stats.MAX_RANK do
		local pip = Instance.new("Frame")
		pip.Size = UDim2.new(0, 12, 0, 12)
		pip.Position = UDim2.new(0, 96 + (i - 1) * 16, 0, 5)
		pip.Rotation = 45 -- little diamonds
		pip.BackgroundColor3 = DIM
		pip.BorderSizePixel = 0
		pip.Parent = row
		table.insert(pips, pip)
	end

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 10, 1, -5)
	track.Size = UDim2.new(1, -20, 0, 3)
	track.BackgroundColor3 = DIM
	track.BorderSizePixel = 0
	track.Parent = row

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = COLORS[name]
	fill.BorderSizePixel = 0
	fill.Parent = track

	return { pips = pips, fill = fill }
end

local function render(rows: { [string]: Row }, state: Stats.State)
	for _, name in Stats.Names do
		local row = rows[name]
		local points = (state :: any)[name] :: number
		local rank = Stats.rankFor(points)
		for i, pip in row.pips do
			pip.BackgroundColor3 = if i <= rank then COLORS[name] else DIM
		end
		local into, needed = Stats.progress(points)
		local fraction = if needed == 0 then 1 else into / needed
		row.fill.Size = UDim2.fromScale(fraction, 1)
	end
end

-- "Reverb Lv 3" and a thin XP bar, kept in sync with the Level attributes.
local function makeLevelRow(parent: Instance, player: Player)
	local row = Instance.new("Frame")
	row.Name = "Level"
	row.BackgroundColor3 = PAPER
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, 0, 0, 30)
	row.LayoutOrder = 0
	row.Parent = parent
	local edge = Instance.new("UIStroke")
	edge.Color = INK
	edge.Thickness = 3
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = row

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 10, 0, 2)
	text.Size = UDim2.new(1, -20, 0, 20)
	text.Font = FONTS.Display
	text.TextSize = 18
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextColor3 = INK
	text.TextScaled = true -- shrinks a little at big numbers so it fits the strip
	text.Parent = row
	local maxSize = Instance.new("UITextSizeConstraint")
	maxSize.MaxTextSize = 18
	maxSize.Parent = text

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 10, 1, -7)
	track.Size = UDim2.new(1, -20, 0, 4)
	track.BackgroundColor3 = Color3.fromRGB(220, 210, 196)
	track.BorderSizePixel = 0
	track.Parent = row

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = DAY.Pink
	fill.BorderSizePixel = 0
	fill.Parent = track

	local function refresh()
		local level = player:GetAttribute("Level")
		local into = player:GetAttribute("LevelXp")
		local needed = player:GetAttribute("LevelNext")
		local activeId = player:GetAttribute("ActiveEcho")
		local echo = if type(activeId) == "string" then Echoes[activeId] else nil
		local prefix = if echo then echo.name .. " " else ""
		if type(level) ~= "number" then
			text.Text = "LV 1"
			fill.Size = UDim2.fromScale(0, 1)
			return
		end
		if type(needed) == "number" and needed > 0 and type(into) == "number" then
			text.Text = string.upper(string.format("%sLv %d · %d/%d XP", prefix, level, into, needed))
			fill.Size = UDim2.fromScale(math.clamp(into / needed, 0, 1), 1)
		else
			text.Text = string.upper(string.format("%sLv %d · MAX", prefix, level))
			fill.Size = UDim2.fromScale(1, 1)
		end
	end
	for _, name in { "ActiveEcho", "Level", "LevelXp", "LevelNext" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

local function showRankUp(gui: ScreenGui, name: Stats.StatName, rank: number)
	SoundController.play("rank_up")
	local toast = Instance.new("TextLabel")
	toast.Name = "RankUpToast"
	toast.AnchorPoint = Vector2.new(0.5, 0.5)
	toast.Position = UDim2.fromScale(0.5, 0.35)
	toast.Size = UDim2.new(0, 320, 0, 70)
	toast.BackgroundColor3 = COLORS[name]
	toast.Rotation = -6
	toast.Font = FONTS.Display
	toast.TextColor3 = INK
	toast.TextSize = 32
	toast.Text = string.upper(string.format("%s up! Rank %d", name, rank))
	toast.Parent = gui
	local edge = Instance.new("UIStroke")
	edge.Color = INK
	edge.Thickness = 4
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = toast
	Theme.stampIn(toast)

	local fade = TweenService:Create(
		toast,
		TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.4),
		{ BackgroundTransparency = 1, TextTransparency = 1 }
	)
	fade.Completed:Connect(function()
		toast:Destroy()
	end)
	fade:Play()
end

function StatsHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local statsChanged = remotes:WaitForChild("StatsChanged") :: RemoteEvent
	local requestStats = remotes:WaitForChild("RequestStats") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "StatsHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Left side, below the date panel so they never overlap on a narrow phone.
	-- Under the calendar band, tilted like it.
	local panel = Instance.new("Frame")
	panel.Name = "StatsPanel"
	panel.Position = UDim2.new(0, 12, 0, 148)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundTransparency = 1
	panel.Rotation = -3
	panel.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 3)
	layout.Parent = panel

	makeLevelRow(panel, player)

	-- Marks (WalletService sets the attribute). Bottom of the panel.
	local marks = Instance.new("TextLabel")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.Size = UDim2.new(0, 0, 0, 24)
	marks.AutomaticSize = Enum.AutomaticSize.X
	marks.LayoutOrder = 100
	marks.Font = FONTS.Hand
	marks.TextSize = 18
	marks.TextXAlignment = Enum.TextXAlignment.Left
	marks.TextColor3 = INK
	marks.BackgroundTransparency = 0
	marks.BackgroundColor3 = DAY.Highlighter
	local marksPad = Instance.new("UIPadding")
	marksPad.PaddingLeft = UDim.new(0, 10)
	marksPad.PaddingRight = UDim.new(0, 10)
	marksPad.Parent = marks
	marks.Parent = panel
	local function refreshMarks()
		local n = player:GetAttribute("Marks")
		marks.Text = string.format("%d Marks", if type(n) == "number" then n else 0)
	end
	player:GetAttributeChangedSignal("Marks"):Connect(refreshMarks)
	refreshMarks()

	local rows: { [string]: Row } = {}
	for i, name in Stats.Names do
		rows[name] = makeRow(panel, name, i)
	end

	statsChanged.OnClientEvent:Connect(function(state: Stats.State, rankedUp: Stats.StatName?)
		render(rows, state)
		if rankedUp then
			showRankUp(gui, rankedUp, Stats.rankOf(state, rankedUp))
		end
	end)

	requestStats:FireServer()
end

return StatsHud
