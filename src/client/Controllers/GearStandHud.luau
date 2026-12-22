--!strict
-- The gear stand menu. Opens when you use the stand's "Buy gear" prompt (GearService sends GearStandOpen).
-- One big button per piece with its price, or OWNED. Tapping buys it through GearStandBuy, and the
-- server answers with the new Marks and list. The list scrolls so it fits a sideways phone.
-- Close is bottom-right under your thumb. Same layout as the snack machine (SnackHud).
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Theme = require(script.Parent.Parent.Theme)

local GearStandHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local MUTED = Theme.Colors.Muted
local corner = Theme.corner

local ROW_HEIGHT = 58
local ROW_GAP = 6
local VISIBLE_ROWS = 3 -- more than this scrolls
local BUTTON_HEIGHT = 56
local PANEL_WIDTH = 420
local STAND_COLOR = Color3.fromRGB(60, 170, 160) -- matches the greybox stand

type Listing = { id: string, name: string, blurb: string, slot: string, price: number, owned: boolean }
type View = { marks: number, listings: { Listing } }

local function text(parent: Instance, name: string, font: Enum.Font, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = PAPER
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = parent
	return l
end

function GearStandHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local openRemote = remotes:WaitForChild("GearStandOpen") :: RemoteEvent
	local buyRemote = remotes:WaitForChild("GearStandBuy") :: RemoteFunction

	local gui = Instance.new("ScreenGui")
	gui.Name = "GearStandHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 14 -- above the HUD panels, under dialogue and battle
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local overlay = Instance.new("TextButton") -- a button so taps don't fall through to the world
	overlay.Name = "Shade"
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.45
	overlay.Parent = gui

	local panel = Instance.new("Frame")
	panel.Name = "Stand"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = INK
	panel.Parent = gui
	corner(panel, Theme.Radius.Medium)
	local maxWidth = Instance.new("UISizeConstraint") -- narrow phones: never wider than the screen
	maxWidth.MaxSize = Vector2.new(PANEL_WIDTH, math.huge)
	maxWidth.Parent = panel
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = panel

	-- Top line: the name on the left, your Marks on the right.
	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.new(1, 0, 0, 28)
	top.LayoutOrder = 1
	top.Parent = panel
	local title = text(top, "Title", Theme.Fonts.Title, 22)
	title.Size = UDim2.new(0.55, 0, 1, 0)
	title.Text = "Gear stand"
	local marksLabel = text(top, "Marks", Theme.Fonts.Bold, 18)
	marksLabel.AnchorPoint = Vector2.new(1, 0)
	marksLabel.Position = UDim2.fromScale(1, 0)
	marksLabel.Size = UDim2.new(0.45, 0, 1, 0)
	marksLabel.TextXAlignment = Enum.TextXAlignment.Right
	marksLabel.TextColor3 = Theme.Colors.Talk

	local list = Instance.new("ScrollingFrame")
	list.Name = "Pieces"
	list.LayoutOrder = 10
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Size = UDim2.new(1, 0, 0, VISIBLE_ROWS * (ROW_HEIGHT + ROW_GAP) - ROW_GAP)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.Parent = panel
	local listLayout = Instance.new("UIListLayout")
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, ROW_GAP)
	listLayout.Parent = list

	-- Bottom line: what just happened on the left, Close on the right under your thumb.
	local bottom = Instance.new("Frame")
	bottom.Name = "Bottom"
	bottom.BackgroundTransparency = 1
	bottom.Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT)
	bottom.LayoutOrder = 60
	bottom.Parent = panel
	local message = text(bottom, "Message", Theme.Fonts.Body, 15)
	message.Size = UDim2.new(1, -140, 1, 0)
	message.TextColor3 = MUTED
	message.Text = ""

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.Size = UDim2.new(0, 128, 0, BUTTON_HEIGHT)
	close.BackgroundColor3 = Theme.Colors.Button
	close.Font = Theme.Fonts.Title
	close.TextSize = 20
	close.TextColor3 = PAPER
	close.Text = "Close"
	close.Parent = bottom
	corner(close, Theme.Radius.Medium)

	local busy = false
	local render: (v: View) -> ()

	local function buy(id: string)
		if busy then
			return
		end
		busy = true
		message.Text = "Wrapping it up..."
		local ok, v, note = pcall(function()
			return buyRemote:InvokeServer(id)
		end)
		busy = false
		if ok and type(v) == "table" then
			render(v :: View)
			message.Text = if type(note) == "string" then note else ""
		else
			message.Text = "Something went wrong. Try again."
		end
	end

	render = function(v: View)
		marksLabel.Text = string.format("%d Marks", v.marks)
		for _, child in list:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for i, l in v.listings do
			local canAfford = v.marks >= l.price
			local row = Instance.new("TextButton")
			row.Name = l.id
			row.LayoutOrder = i
			row.Size = UDim2.new(1, -6, 0, ROW_HEIGHT)
			row.Text = ""
			row.BackgroundColor3 = if l.owned or not canAfford then Theme.Colors.Dim else STAND_COLOR
			row.AutoButtonColor = not l.owned and canAfford
			row.Parent = list
			corner(row, Theme.Radius.Medium)

			local name = text(row, "Name", Theme.Fonts.Title, 19)
			name.Position = UDim2.new(0, 12, 0, 6)
			name.Size = UDim2.new(1, -130, 0, 22)
			name.Text = l.name

			local price = text(row, "Price", Theme.Fonts.Title, 20)
			price.AnchorPoint = Vector2.new(1, 0)
			price.Position = UDim2.new(1, -12, 0, 6)
			price.Size = UDim2.new(0, 116, 0, 22)
			price.TextXAlignment = Enum.TextXAlignment.Right
			price.Text = if l.owned then "OWNED" else string.format("%d Marks", l.price)

			local blurb = text(row, "Blurb", Theme.Fonts.Body, 14)
			blurb.Position = UDim2.new(0, 12, 0, 32)
			blurb.Size = UDim2.new(1, -24, 0, 20)
			blurb.TextWrapped = false
			blurb.TextTruncate = Enum.TextTruncate.AtEnd
			blurb.Text = (if l.slot == "weapon" then "Weapon" else "Charm") .. " · " .. l.blurb

			row.Activated:Connect(function()
				if l.owned then
					message.Text = "You already have that one."
				elseif not canAfford then
					message.Text = "Not enough Marks. Win some fights in the Underside!"
				else
					buy(l.id)
				end
			end)
		end
	end

	local function hide()
		gui.Enabled = false
		ProximityPromptService.Enabled = true
	end
	close.Activated:Connect(hide)
	overlay.Activated:Connect(hide)
	-- Pulled into a crewmate's Underside run with the menu open: close it, or its prompts stay off.
	player:GetAttributeChangedSignal("InUnderside"):Connect(function()
		if gui.Enabled and player:GetAttribute("InUnderside") == true then
			hide()
		end
	end)

	openRemote.OnClientEvent:Connect(function(v: View)
		message.Text = ""
		render(v)
		gui.Enabled = true
		ProximityPromptService.Enabled = false -- no prompts popping up behind the menu
	end)
end

return GearStandHud
