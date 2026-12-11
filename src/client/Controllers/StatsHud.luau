--!strict
-- Small social stats panel (Nerve, Heart, Style, Smarts) on the left, plus a pop-up when a stat ranks up.
-- Placeholder styling. Isaac owns the final UI look (see docs/DESIGN.md, Art section).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Stats = require(ReplicatedStorage.Shared.Logic.Stats)

local StatsHud = {}

local INK = Color3.fromRGB(20, 20, 28)
local PAPER = Color3.fromRGB(250, 246, 238)
local DIM = Color3.fromRGB(90, 90, 110)
local COLORS = {
	Nerve = Color3.fromRGB(255, 120, 70),
	Heart = Color3.fromRGB(255, 95, 150),
	Style = Color3.fromRGB(170, 110, 255),
	Smarts = Color3.fromRGB(70, 170, 255),
} :: { [string]: Color3 }

local ROW_HEIGHT = 34
local PANEL_WIDTH = 176

type Row = {
	pips: { Frame },
	fill: Frame,
}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function makeRow(parent: Instance, name: Stats.StatName, order: number): (TextButton, Row)
	local row = Instance.new("TextButton")
	row.Name = name
	row.Text = ""
	row.AutoButtonColor = false
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	row.LayoutOrder = order
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 0, 0, 0)
	label.Size = UDim2.new(0, 64, 0, 22)
	label.Font = Enum.Font.GothamBold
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

	return row, { pips = pips, fill = fill }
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

local function showRankUp(gui: ScreenGui, name: Stats.StatName, rank: number)
	local toast = Instance.new("TextLabel")
	toast.Name = "RankUpToast"
	toast.AnchorPoint = Vector2.new(0.5, 0.5)
	toast.Position = UDim2.fromScale(0.5, 0.35)
	toast.Size = UDim2.new(0, 280, 0, 64)
	toast.BackgroundColor3 = COLORS[name]
	toast.Rotation = -3
	toast.Font = Enum.Font.GothamBlack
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
	local devStatGain = remotes:WaitForChild("DevStatGain") :: RemoteEvent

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

	local rows: { [string]: Row } = {}
	for i, name in Stats.Names do
		local button, row = makeRow(panel, name, i)
		rows[name] = row
		button.Activated:Connect(function()
			if player:GetAttribute("DevTools") == true then
				devStatGain:FireServer(name)
			end
		end)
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
