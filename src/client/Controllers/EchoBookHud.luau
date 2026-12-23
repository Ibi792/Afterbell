--!strict
-- The Echo Book: a button in the top-right corner opens a list of every Echo you've found (name, level,
-- rule, which one is in use) and a "???" page with a hint for each one you could still win.
-- Reads the "EchoBook" and "ActiveEcho" player attributes LevelService sets (see Logic/EchoBook).
-- The button shows up once you've picked your day 1 Echo.
-- Notebook Riot v2: the night page, a slanted ECHO BOOK banner, found Echoes as tilted cards in their
-- element's color (IN USE stamped on the active one), missing ones as dark outlined "???" cards with a
-- hand-written hint.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EchoBook = require(ReplicatedStorage.Shared.Logic.EchoBook)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Theme = require(script.Parent.Parent.Theme)

local EchoBookHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local NIGHT = Theme.world(1)
local INK = DAY.Ink
local PAPER = NIGHT.text
local corner = Theme.corner

local BUTTON_HEIGHT = 56
local CARD_HEIGHT = 92

local function text(parent: Instance, name: string, font: Enum.Font, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = PAPER
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.TextWrapped = true
	l.Parent = parent
	return l
end

local function card(parent: Instance, page: EchoBook.Page, order: number)
	local frame = Instance.new("Frame")
	frame.Name = page.id
	frame.LayoutOrder = order
	frame.Size = UDim2.new(1, -16, 0, CARD_HEIGHT)
	frame.Rotation = if order % 2 == 0 then 1 else -1
	frame.BackgroundColor3 = if page.found and page.element
		then Theme.elementColor(page.element)
		else NIGHT.bg
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local edge = Instance.new("UIStroke")
	edge.Color = if page.found then INK else NIGHT.second
	edge.Thickness = 3
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = frame

	local title = text(frame, "Name", FONTS.Display, 24)
	title.Position = UDim2.new(0, 14, 0, 8)
	title.Size = UDim2.new(1, -130, 0, 28)
	title.TextColor3 = if page.found then INK else NIGHT.second
	title.Text = if page.found
		then string.upper(string.format("%s  Lv %d", page.name, page.level or 1))
		else "???"

	if page.active then
		local tag = text(frame, "InUse", FONTS.Display, 18)
		tag.AnchorPoint = Vector2.new(1, 0)
		tag.Position = UDim2.new(1, -10, 0, 8)
		tag.Size = UDim2.new(0, 96, 0, 26)
		tag.Rotation = 8
		tag.BackgroundTransparency = 0
		tag.BackgroundColor3 = DAY.Highlighter
		tag.TextXAlignment = Enum.TextXAlignment.Center
		tag.TextYAlignment = Enum.TextYAlignment.Center
		tag.TextColor3 = INK
		tag.Text = "IN USE"
		local tagEdge = Instance.new("UIStroke")
		tagEdge.Color = INK
		tagEdge.Thickness = 2
		tagEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		tagEdge.Parent = tag
	end

	local body = text(frame, "Body", if page.found then FONTS.Body else FONTS.Hand, 16)
	body.Position = UDim2.new(0, 14, 0, 40)
	body.Size = UDim2.new(1, -28, 1, -46)
	body.TextColor3 = if page.found then INK else PAPER
	body.Text = if page.found
		then string.format("%s. %s", page.element or "", page.ruleText or "")
		else page.hint or ""
end

function EchoBookHud.start()
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "EchoBookHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 12 -- under dialogue and battle screens
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Top-right corner, above the Bond panel.
	local open = Instance.new("TextButton")
	open.Name = "OpenBook"
	open.AnchorPoint = Vector2.new(1, 0)
	open.Position = UDim2.new(1, -12, 0, 12)
	open.Size = UDim2.new(0, 132, 0, BUTTON_HEIGHT)
	open.BackgroundColor3 = Theme.Colors.Night
	open.Font = Theme.Fonts.Title
	open.TextSize = 18
	open.TextColor3 = PAPER
	open.Text = "Echo Book"
	open.Visible = false
	open.Parent = gui
	Theme.tab(open, Theme.Riot.Day.Pink, Theme.Riot.Day.Ink, -3)
	corner(open, Theme.Radius.Medium)

	local overlay = Instance.new("TextButton") -- a button so taps don't fall through to the world
	overlay.Name = "Book"
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = NIGHT.bg
	overlay.BackgroundTransparency = 0.02
	overlay.Visible = false
	overlay.Parent = gui

	local header = text(overlay, "Title", FONTS.Display, 28)
	header.Position = UDim2.new(0, -12, 0, 12)
	header.Size = UDim2.new(0, 420, 0, 44)
	header.Rotation = -3
	header.BackgroundTransparency = 0
	header.BackgroundColor3 = NIGHT.main
	header.TextColor3 = NIGHT.bg
	header.TextYAlignment = Enum.TextYAlignment.Center
	local headerPad = Instance.new("UIPadding")
	headerPad.PaddingLeft = UDim.new(0, 30)
	headerPad.Parent = header

	local list = Instance.new("ScrollingFrame")
	list.Name = "Pages"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 20, 0, 66)
	list.Size = UDim2.new(1, -40, 1, -66 - BUTTON_HEIGHT - 28)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.Parent = overlay
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local width = Instance.new("UISizeConstraint")
	width.MaxSize = Vector2.new(640, math.huge)
	width.Parent = list

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 1)
	close.Position = UDim2.new(1, -20, 1, -16)
	close.Size = UDim2.new(0, 170, 0, BUTTON_HEIGHT)
	close.Text = "Close"
	close.Parent = overlay
	Theme.tab(close, DAY.Paper, INK, -4)

	local function render()
		local order, levels = EchoBook.decode(player:GetAttribute("EchoBook"))
		open.Visible = #order > 0 and not overlay.Visible
		local active = player:GetAttribute("ActiveEcho")
		local pages =
			EchoBook.entries(order, levels, if type(active) == "string" then active else nil, Echoes, Enemies)
		for _, child in list:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		for i, page in pages do
			card(list, page, i)
		end
		local found, total = EchoBook.count(pages)
		header.Text = string.format("ECHO BOOK  %d / %d", found, total)
	end

	open.Activated:Connect(function()
		overlay.Visible = true
		render()
	end)
	close.Activated:Connect(function()
		overlay.Visible = false
		render()
	end)
	player:GetAttributeChangedSignal("EchoBook"):Connect(render)
	player:GetAttributeChangedSignal("ActiveEcho"):Connect(render)
	render()
end

return EchoBookHud
