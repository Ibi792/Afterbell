--!strict
-- Day 1 Echo pick screen. The server sends the 4 choices (name, element, rule text) while the player
-- still needs to pick, and nil once they have. Tap a card to select it, then the big button
-- bottom-right to confirm. The server checks the pick.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local IntroGate = require(script.Parent.Parent.IntroGate)

local EchoPickHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper

local CARD_HEIGHT = 104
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
	gui.DisplayOrder = 20 -- above everything, it comes first
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = INK
	backdrop.BackgroundTransparency = 0.2
	backdrop.Parent = gui

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 16, 0, 24)
	title.Size = UDim2.new(1, -32, 0, 40)
	title.Font = Theme.Fonts.Title
	title.TextSize = 30
	title.TextColor3 = PAPER
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "Something is waking up..."
	title.Parent = gui

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.BackgroundTransparency = 1
	subtitle.Position = UDim2.new(0, 16, 0, 64)
	subtitle.Size = UDim2.new(1, -32, 0, 24)
	subtitle.Font = Theme.Fonts.Body
	subtitle.TextSize = 18
	subtitle.TextColor3 = PAPER
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.Text = "Pick your Echo. It fights with you in the Underside."
	subtitle.Parent = gui

	local list = Instance.new("ScrollingFrame")
	list.Name = "Cards"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 16, 0, 100)
	list.Size = UDim2.new(1, -32, 1, -100 - CONFIRM_HEIGHT - 36)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.Parent = gui
	local listWidth = Instance.new("UISizeConstraint")
	listWidth.MaxSize = Vector2.new(640, math.huge)
	listWidth.Parent = list
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local confirm = Instance.new("TextButton")
	confirm.Name = "Confirm"
	confirm.AnchorPoint = Vector2.new(1, 1)
	confirm.Position = UDim2.new(1, -16, 1, -20)
	confirm.Size = UDim2.new(0, 300, 0, CONFIRM_HEIGHT)
	confirm.BackgroundColor3 = Theme.Colors.Night
	confirm.Font = Theme.Fonts.Title
	confirm.TextSize = 22
	confirm.TextColor3 = PAPER
	confirm.Visible = false
	confirm.Parent = gui
	Theme.corner(confirm, Theme.Radius.Medium)

	local cardButtons: { [string]: TextButton } = {}
	local selected: Card? = nil
	local sent = false

	local function choose(card: Card)
		selected = card
		for id, button in cardButtons do
			local stroke = button:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Enabled = id == card.id
			end
		end
		confirm.Text = "Wake up " .. card.name
		confirm.Visible = true
	end

	local function render(cards: { Card })
		for _, button in cardButtons do
			button:Destroy()
		end
		cardButtons = {}
		selected = nil
		sent = false
		confirm.Visible = false
		for i, card in cards do
			local color = Theme.elementColor(card.element)
			local button = Instance.new("TextButton")
			button.Name = card.id
			button.LayoutOrder = i
			button.Text = ""
			button.AutoButtonColor = true
			button.Size = UDim2.new(1, 0, 0, CARD_HEIGHT)
			button.BackgroundColor3 = PAPER
			button.Parent = list
			Theme.corner(button, Theme.Radius.Large)

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 4
			stroke.Color = color
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Enabled = false
			stroke.Parent = button

			local stripe = Instance.new("Frame")
			stripe.Name = "Element"
			stripe.Size = UDim2.new(0, 12, 1, 0)
			stripe.BackgroundColor3 = color
			stripe.BorderSizePixel = 0
			stripe.Parent = button
			Theme.corner(stripe, Theme.Radius.Small)

			local name = Instance.new("TextLabel")
			name.BackgroundTransparency = 1
			name.Position = UDim2.new(0, 24, 0, 8)
			name.Size = UDim2.new(1, -36, 0, 30)
			name.Font = Theme.Fonts.Title
			name.TextSize = 24
			name.TextColor3 = INK
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = card.name .. "  ·  " .. card.element
			name.Parent = button

			local rule = Instance.new("TextLabel")
			rule.BackgroundTransparency = 1
			rule.Position = UDim2.new(0, 24, 0, 40)
			rule.Size = UDim2.new(1, -36, 1, -48)
			rule.Font = Theme.Fonts.Body
			rule.TextSize = 17
			rule.TextWrapped = true
			rule.TextColor3 = INK
			rule.TextXAlignment = Enum.TextXAlignment.Left
			rule.TextYAlignment = Enum.TextYAlignment.Top
			rule.Text = card.ruleText
			rule.Parent = button

			button.Activated:Connect(function()
				if not sent then
					choose(card)
				end
			end)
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
