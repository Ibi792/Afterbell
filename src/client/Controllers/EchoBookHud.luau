--!strict
-- The Echo Book: a button in the top-right corner opens a list of every Echo you've found (name, level,
-- rule, which one is in use) and a "???" page with a hint for each one you could still win.
-- Reads the "EchoBook" and "ActiveEcho" player attributes LevelService sets (see Logic/EchoBook).
-- The button shows up once you've picked your day 1 Echo.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EchoBook = require(ReplicatedStorage.Shared.Logic.EchoBook)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Theme = require(script.Parent.Parent.Theme)

local EchoBookHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local DIM = Theme.Colors.Dim
local MUTED = Theme.Colors.Muted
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
	frame.Size = UDim2.new(1, -8, 0, CARD_HEIGHT)
	frame.BackgroundColor3 = if page.found then INK else DIM
	frame.BackgroundTransparency = if page.found then 0.05 else 0.3
	frame.Parent = parent
	corner(frame, Theme.Radius.Medium)

	local stripe = Instance.new("Frame")
	stripe.Name = "Element"
	stripe.Size = UDim2.new(0, 10, 1, 0)
	stripe.BackgroundColor3 = if page.element then Theme.elementColor(page.element) else MUTED
	stripe.BorderSizePixel = 0
	stripe.Parent = frame
	corner(stripe, 5)

	local title = text(frame, "Name", Theme.Fonts.Title, 22)
	title.Position = UDim2.new(0, 22, 0, 8)
	title.Size = UDim2.new(1, -130, 0, 26)
	title.Text = if page.found then string.format("%s  Lv %d", page.name, page.level or 1) else "???"

	if page.active then
		local tag = text(frame, "InUse", Theme.Fonts.Title, 15)
		tag.AnchorPoint = Vector2.new(1, 0)
		tag.Position = UDim2.new(1, -12, 0, 12)
		tag.Size = UDim2.new(0, 100, 0, 20)
		tag.TextXAlignment = Enum.TextXAlignment.Right
		tag.TextColor3 = Theme.Colors.Talk
		tag.Text = "IN USE"
	end

	local body = text(frame, "Body", Theme.Fonts.Body, 15)
	body.Position = UDim2.new(0, 22, 0, 38)
	body.Size = UDim2.new(1, -34, 1, -44)
	body.TextColor3 = if page.found then PAPER else MUTED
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
	overlay.BackgroundColor3 = Color3.fromRGB(30, 18, 50)
	overlay.BackgroundTransparency = 0.08
	overlay.Visible = false
	overlay.Parent = gui

	local header = text(overlay, "Title", Theme.Fonts.Title, 26)
	header.Position = UDim2.new(0, 20, 0, 14)
	header.Size = UDim2.new(1, -40, 0, 32)

	local list = Instance.new("ScrollingFrame")
	list.Name = "Pages"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 20, 0, 54)
	list.Size = UDim2.new(1, -40, 1, -54 - BUTTON_HEIGHT - 28)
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
	close.Size = UDim2.new(0, 160, 0, BUTTON_HEIGHT)
	close.BackgroundColor3 = Theme.Colors.Day
	close.Font = Theme.Fonts.Title
	close.TextSize = 22
	close.TextColor3 = PAPER
	close.Text = "Close"
	close.Parent = overlay
	corner(close, Theme.Radius.Medium)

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
		header.Text = string.format("Echo Book  %d / %d found", found, total)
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
