--!strict
-- Small panel on the left: your active Echo's name and level with an XP bar on top, then the social stats
-- (Nerve, Heart, Style, Smarts), plus a pop-up when a stat ranks up.
-- The level comes from player attributes LevelService sets (ActiveEcho, Level, LevelXp, LevelNext).
-- Placeholder styling. Isaac owns the final UI look (see docs/DESIGN.md, Art section).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Stats = require(ReplicatedStorage.Shared.Logic.Stats)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local StatsHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local DIM = Theme.Colors.Dim
local COLORS = Theme.Colors.Stats

local ROW_HEIGHT = 34
local PANEL_WIDTH = 176

type Row = {
	pips: { Frame },
	fill: Frame,
}

local corner = Theme.corner

local function makeRow(parent: Instance, name: Stats.StatName, order: number): Row
	local row = Instance.new("Frame")
	row.Name = name
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	row.LayoutOrder = order
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 0, 0, 0)
	label.Size = UDim2.new(0, 64, 0, 22)
	label.Font = Theme.Fonts.Bold
	label.TextSize = 15
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = PAPER
	label.Text = name
	label.Parent = row

	local pips = {}
	for i = 1, Stats.MAX_RANK do
		local pip = Instance.new("Frame")
		pip.Size = UDim2.new(0, 14, 0, 14)
		pip.Position = UDim2.new(0, 68 + (i - 1) * 18, 0, 4)
		pip.BackgroundColor3 = DIM
		pip.BorderSizePixel = 0
		pip.Parent = row
		corner(pip, 7)
		table.insert(pips, pip)
	end

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 0, 0, 24)
	track.Size = UDim2.new(1, 0, 0, 5)
	track.BackgroundColor3 = DIM
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = COLORS[name]
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)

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
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 28)
	row.LayoutOrder = 0
	row.Parent = parent

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.new(1, 0, 0, 18)
	text.Font = Theme.Fonts.Bold
	text.TextSize = 15
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextColor3 = PAPER
	text.TextScaled = true -- shrinks a little at big numbers so it fits the panel
	text.Parent = row
	local maxSize = Instance.new("UITextSizeConstraint")
	maxSize.MaxTextSize = 15
	maxSize.Parent = text

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 0, 0, 20)
	track.Size = UDim2.new(1, 0, 0, 5)
	track.BackgroundColor3 = DIM
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = PAPER
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)

	local function refresh()
		local level = player:GetAttribute("Level")
		local into = player:GetAttribute("LevelXp")
		local needed = player:GetAttribute("LevelNext")
		local activeId = player:GetAttribute("ActiveEcho")
		local echo = if type(activeId) == "string" then Echoes[activeId] else nil
		local prefix = if echo then echo.name .. " " else ""
		if type(level) ~= "number" then
			text.Text = "Lv 1"
			fill.Size = UDim2.fromScale(0, 1)
			return
		end
		if type(needed) == "number" and needed > 0 and type(into) == "number" then
			text.Text = string.format("%sLv %d · %d/%d XP", prefix, level, into, needed)
			fill.Size = UDim2.fromScale(math.clamp(into / needed, 0, 1), 1)
		else
			text.Text = string.format("%sLv %d · MAX", prefix, level)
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
	toast.Size = UDim2.new(0, 280, 0, 64)
	toast.BackgroundColor3 = COLORS[name]
	toast.Rotation = -3
	toast.Font = Theme.Fonts.Title
	toast.TextColor3 = PAPER
	toast.TextSize = 26
	toast.Text = string.format("%s up! Rank %d", name, rank)
	toast.Parent = gui
	corner(toast, 12)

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
	local panel = Instance.new("Frame")
	panel.Name = "StatsPanel"
	panel.Position = UDim2.new(0, 12, 0, 84)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = INK
	panel.BackgroundTransparency = 0.15
	panel.Parent = gui
	corner(panel, 10)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = panel

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = panel

	makeLevelRow(panel, player)

	-- Marks (WalletService sets the attribute). Bottom of the panel.
	local marks = Instance.new("TextLabel")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.Size = UDim2.new(1, 0, 0, 22)
	marks.LayoutOrder = 100
	marks.Font = Theme.Fonts.Bold
	marks.TextSize = 15
	marks.TextXAlignment = Enum.TextXAlignment.Left
	marks.TextColor3 = PAPER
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
