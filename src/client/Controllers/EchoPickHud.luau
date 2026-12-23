--!strict
-- Day 1 Echo pick screen. The server sends the 4 choices (name, element, rule text) while the player
-- still needs to pick, and nil once they have. Tap a card to select it, then the big button
-- bottom-right to confirm. The server checks the pick.
-- Notebook Riot v2: the opening's question on a slanted banner, four tall tilted cards in their element's
-- color (the tapped one pops forward, the rest step back), and a pink WAKE UP stamp in the corner.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local IntroGate = require(script.Parent.Parent.IntroGate)

local EchoPickHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local NIGHT = Theme.world(1)
local INK = DAY.Ink
local PAPER = DAY.Paper

local CONFIRM_HEIGHT = 64

type Card = { id: string, name: string, element: string, ruleText: string }

function EchoPickHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local showRemote = remotes:WaitForChild("EchoPickShow") :: RemoteEvent
	local pickRemote = remotes:WaitForChild("EchoPick") :: RemoteEvent
	local requestRemote = remotes:WaitForChild("RequestEchoPick") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "EchoPickHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20 -- above everything, it comes first
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The night page the opening ends on, with wide stripes.
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = NIGHT.bg
	backdrop.Parent = gui
	for i = 0, 9 do
		local stripe = Instance.new("Frame")
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.Position = UDim2.new(-0.2 + i * 0.16, 0, 0.5, 0)
		stripe.Size = UDim2.new(0, 46, 2.2, 0)
		stripe.Rotation = 35
		stripe.BackgroundColor3 = NIGHT.stripe
		stripe.BorderSizePixel = 0
		stripe.Parent = backdrop
	end

	-- The question from the opening, slanted across the top.
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 0
	title.BackgroundColor3 = NIGHT.main
	title.BorderSizePixel = 0
	title.Position = UDim2.new(0, -14, 0, 30)
	title.Size = UDim2.new(0.72, 0, 0, 50)
	title.Rotation = -4
	title.Font = FONTS.Display
	title.TextScaled = true
	title.TextColor3 = NIGHT.bg
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "WHO ARE YOU, WHEN NOBODY'S WATCHING?"
	title.Parent = gui
	local titlePad = Instance.new("UIPadding")
	titlePad.PaddingLeft = UDim.new(0, 30)
	titlePad.PaddingRight = UDim.new(0, 14)
	titlePad.PaddingTop = UDim.new(0, 6)
	titlePad.PaddingBottom = UDim.new(0, 4)
	titlePad.Parent = title

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.BackgroundTransparency = 1
	subtitle.Position = UDim2.new(0, 20, 0, 84)
	subtitle.Size = UDim2.new(0.7, 0, 0, 24)
	subtitle.Font = FONTS.Hand
	subtitle.TextSize = 18
	subtitle.TextColor3 = NIGHT.second
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.Text = "pick your Echo. it fights with you in the Underside."
	subtitle.Parent = gui

	-- Four tall cards side by side, each tilted its own way, in its element's color.
	local list = Instance.new("Frame")
	list.Name = "Cards"
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 16, 0, 112)
	list.Size = UDim2.new(1, -32, 1, -112 - CONFIRM_HEIGHT - 24)
	list.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 14)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local confirm = Instance.new("TextButton")
	confirm.Name = "Confirm"
	confirm.AnchorPoint = Vector2.new(1, 1)
	confirm.Position = UDim2.new(1, -16, 1, -14)
	confirm.Size = UDim2.new(0, 320, 0, CONFIRM_HEIGHT)
	confirm.Rotation = -4
	confirm.AutoButtonColor = false
	confirm.BackgroundColor3 = DAY.Pink
	confirm.BorderSizePixel = 0
	confirm.Font = FONTS.Display
	confirm.TextSize = 26
	confirm.TextColor3 = INK
	confirm.Visible = false
	confirm.Parent = gui
	local confirmEdge = Instance.new("UIStroke")
	confirmEdge.Color = INK
	confirmEdge.Thickness = 4
	confirmEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	confirmEdge.Parent = confirm
	Theme.stampOnTap(confirm)

	local cardButtons: { [string]: TextButton } = {}
	local selected: Card? = nil
	local sent = false

	local TILTS = { -4, 3, -2, 4 }

	local function choose(card: Card)
		selected = card
		for id, button in cardButtons do
			local pick = id == card.id
			local scale = button:FindFirstChildOfClass("UIScale")
			if scale then
				TweenService:Create(
					scale,
					TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{ Scale = if pick then 1.07 else 0.94 }
				):Play()
			end
			local stroke = button:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if pick then PAPER else INK
				stroke.Thickness = if pick then 6 else 3
			end
			button.BackgroundTransparency = if pick then 0 else 0.25
		end
		confirm.Text = "WAKE UP " .. string.upper(card.name)
		if not confirm.Visible then
			confirm.Visible = true
			Theme.stampIn(confirm)
		end
	end

	local function render(cards: { Card })
		for _, button in cardButtons do
			button:Destroy()
		end
		cardButtons = {}
		selected = nil
		sent = false
		confirm.Visible = false
		local count = math.max(#cards, 1)
		for i, card in cards do
			local color = Theme.elementColor(card.element)
			local button = Instance.new("TextButton")
			button.Name = card.id
			button.LayoutOrder = i
			button.Text = ""
			button.AutoButtonColor = false
			button.Size = UDim2.new(1 / count, -14, 1, 0)
			button.Rotation = TILTS[(i - 1) % #TILTS + 1]
			button.BackgroundColor3 = color
			button.BorderSizePixel = 0
			button.Parent = list
			local scale = Instance.new("UIScale")
			scale.Parent = button

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 3
			stroke.Color = INK
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = button

			local element = Instance.new("TextLabel")
			element.Name = "Element"
			element.BackgroundTransparency = 0
			element.BackgroundColor3 = INK
			element.BorderSizePixel = 0
			element.Position = UDim2.new(0, 10, 0, 10)
			element.Size = UDim2.new(0, 0, 0, 24)
			element.AutomaticSize = Enum.AutomaticSize.X
			element.Font = FONTS.Hand
			element.TextSize = 16
			element.TextColor3 = color
			element.Text = string.lower(card.element)
			element.Parent = button
			local elementPad = Instance.new("UIPadding")
			elementPad.PaddingLeft = UDim.new(0, 8)
			elementPad.PaddingRight = UDim.new(0, 8)
			elementPad.Parent = element

			local name = Instance.new("TextLabel")
			name.BackgroundTransparency = 1
			name.Position = UDim2.new(0, 10, 0, 38)
			name.Size = UDim2.new(1, -20, 0, 40)
			name.Font = FONTS.Display
			name.TextScaled = true
			name.TextColor3 = INK
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = string.upper(card.name)
			name.Parent = button

			local rule = Instance.new("TextLabel")
			rule.BackgroundTransparency = 1
			rule.Position = UDim2.new(0, 10, 0, 84)
			rule.Size = UDim2.new(1, -20, 1, -92)
			rule.Font = FONTS.Body
			rule.TextSize = 16
			rule.TextScaled = true
			rule.TextWrapped = true
			rule.TextColor3 = INK
			rule.TextXAlignment = Enum.TextXAlignment.Left
			rule.TextYAlignment = Enum.TextYAlignment.Top
			rule.Text = card.ruleText
			rule.Parent = button
			local ruleSize = Instance.new("UITextSizeConstraint")
			ruleSize.MaxTextSize = 18
			ruleSize.MinTextSize = 13
			ruleSize.Parent = rule

			Theme.stampOnTap(button)
			button.Activated:Connect(function()
				if not sent then
					choose(card)
				end
			end)
			Theme.slideIn(button, Vector2.new(0, 500), (i - 1) * 0.08)
			cardButtons[card.id] = button
		end
	end

	confirm.Activated:Connect(function()
		if selected and not sent then
			sent = true
			confirm.Text = "..."
			pickRemote:FireServer(selected.id)
		end
	end)

	showRemote.OnClientEvent:Connect(function(cards: { Card }?)
		if cards then
			IntroGate.wait() -- the opening cinematic ends on this screen
			render(cards)
			gui.Enabled = true
			ProximityPromptService.Enabled = false
		else
			gui.Enabled = false
			ProximityPromptService.Enabled = true
		end
	end)

	requestRemote:FireServer()
end

return EchoPickHud
