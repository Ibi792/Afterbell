--!strict
-- The how-to-play cards (Data/Tutorial). Shows once on a brand new save, on top of the Echo pick screen,
-- when the "TutorialSeen" attribute is false. Settings > How to play opens them again any time.
-- Next is bottom-right under your thumb; Skip sits just left of it.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tutorial = require(ReplicatedStorage.Shared.Data.Tutorial)
local Theme = require(script.Parent.Parent.Theme)
local IntroGate = require(script.Parent.Parent.IntroGate)

local TutorialHud = {}

local PAPER = Theme.Colors.Paper
local MUTED = Theme.Colors.Muted
local corner = Theme.corner

local BUTTON_HEIGHT = 56
local CARD_WIDTH = 520

local openCards: (() -> ())? = nil

-- Opens the cards from the first one. Does nothing until start() has run.
function TutorialHud.show()
	if openCards then
		openCards()
	end
end

function TutorialHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local setRemote = remotes:WaitForChild("SettingsSet") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "TutorialHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 25 -- above the Echo pick screen (20) and Settings
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local shade = Instance.new("TextButton") -- a button so taps don't fall through
	shade.Name = "Shade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
	shade.BackgroundTransparency = 0.15
	shade.Parent = gui

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.45)
	card.Size = UDim2.new(0, CARD_WIDTH, 0, 190)
	card.BackgroundColor3 = Theme.Colors.Ink
	card.Parent = gui
	corner(card, Theme.Radius.Medium)
	local maxWidth = Instance.new("UISizeConstraint") -- narrow phones: never wider than the screen
	maxWidth.MaxSize = Vector2.new(CARD_WIDTH, math.huge)
	maxWidth.Parent = card
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 14)
	pad.PaddingBottom = UDim.new(0, 14)
	pad.PaddingLeft = UDim.new(0, 18)
	pad.PaddingRight = UDim.new(0, 18)
	pad.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -60, 0, 32)
	title.Font = Theme.Fonts.Title
	title.TextSize = 24
	title.TextColor3 = Theme.Colors.Talk
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card

	local count = Instance.new("TextLabel")
	count.Name = "Count"
	count.BackgroundTransparency = 1
	count.AnchorPoint = Vector2.new(1, 0)
	count.Position = UDim2.fromScale(1, 0)
	count.Size = UDim2.new(0, 60, 0, 32)
	count.Font = Theme.Fonts.Bold
	count.TextSize = 16
	count.TextColor3 = MUTED
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.Parent = card

	local body = Instance.new("TextLabel")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.new(0, 0, 0, 42)
	body.Size = UDim2.new(1, 0, 1, -42)
	body.Font = Theme.Fonts.Body
	body.TextSize = 19
	body.TextColor3 = PAPER
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Parent = card

	local function button(
		name: string,
		label: string,
		color: Color3,
		width: number,
		right: number
	): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AnchorPoint = Vector2.new(1, 1)
		b.Position = UDim2.new(1, -right, 1, -16)
		b.Size = UDim2.new(0, width, 0, BUTTON_HEIGHT)
		b.BackgroundColor3 = color
		b.Font = Theme.Fonts.Title
		b.TextSize = 22
		b.TextColor3 = PAPER
		b.Text = label
		b.Parent = gui
		corner(b, Theme.Radius.Medium)
		return b
	end
	local nextButton = button("Next", "Next", Theme.Colors.Day, 160, 20)
	local skipButton = button("Skip", "Skip", Theme.Colors.Button, 110, 20 + 160 + 12)

	local page = 1

	local function render()
		local p = Tutorial[page]
		title.Text = p.title
		body.Text = p.body
		count.Text = string.format("%d / %d", page, #Tutorial)
		nextButton.Text = if page >= #Tutorial then "Got it!" else "Next"
		skipButton.Visible = page < #Tutorial
	end

	local function finish()
		gui.Enabled = false
		if player:GetAttribute("TutorialSeen") == false then
			setRemote:FireServer("tutorialSeen")
		end
	end

	openCards = function()
		page = 1
		render()
		gui.Enabled = true
	end

	nextButton.Activated:Connect(function()
		if page >= #Tutorial then
			finish()
		else
			page += 1
			render()
		end
	end)
	skipButton.Activated:Connect(finish)

	-- A brand new save: show the cards once, as soon as the save loads.
	local function check()
		if player:GetAttribute("TutorialSeen") == false and not gui.Enabled and IntroGate.isDone() then
			openCards()
		end
	end
	player:GetAttributeChangedSignal("TutorialSeen"):Connect(check)
	IntroGate.wait() -- after the opening cinematic
	check()
end

return TutorialHud
