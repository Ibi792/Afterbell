--!strict
-- The how-to-play cards (Data/Tutorial). Shows once on a brand new save, on top of the Echo pick screen,
-- when the "TutorialSeen" attribute is false. Settings > How to play opens them again any time.
-- Next is bottom-right under your thumb; Skip sits just left of it.
-- Notebook Riot v2: each card is a paper sticker that stamps in at its own tilt, the title on a pink
-- slanted band, the page count in marker on tape.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tutorial = require(ReplicatedStorage.Shared.Data.Tutorial)
local Theme = require(script.Parent.Parent.Theme)
local IntroGate = require(script.Parent.Parent.IntroGate)

local TutorialHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local INK = DAY.Ink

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
	card.BackgroundColor3 = DAY.Paper
	card.BorderSizePixel = 0
	card.Parent = gui
	local cardEdge = Instance.new("UIStroke")
	cardEdge.Color = INK
	cardEdge.Thickness = 4
	cardEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cardEdge.Parent = card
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
	title.BackgroundColor3 = DAY.Pink
	title.BorderSizePixel = 0
	title.Position = UDim2.new(0, -30, 0, -34)
	title.Size = UDim2.new(1, -60, 0, 42)
	title.Rotation = -3
	title.Font = FONTS.Display
	title.TextSize = 26
	title.TextColor3 = INK
	title.TextXAlignment = Enum.TextXAlignment.Left
	local titlePad = Instance.new("UIPadding")
	titlePad.PaddingLeft = UDim.new(0, 14)
	titlePad.Parent = title
	title.Parent = card

	local count = Instance.new("TextLabel")
	count.Name = "Count"
	count.BackgroundColor3 = DAY.Highlighter
	count.BorderSizePixel = 0
	count.AnchorPoint = Vector2.new(1, 0)
	count.Position = UDim2.new(1, 8, 0, -30)
	count.Size = UDim2.new(0, 64, 0, 30)
	count.Rotation = 5
	count.Font = FONTS.Hand
	count.TextSize = 18
	count.TextColor3 = INK
	count.Parent = card

	local body = Instance.new("TextLabel")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.new(0, 0, 0, 22)
	body.Size = UDim2.new(1, 0, 1, -22)
	body.Font = FONTS.Body
	body.TextSize = 19
	body.TextColor3 = INK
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
		b.Text = label
		b.Parent = gui
		Theme.tab(b, color, INK, if name == "Next" then -3 else 2)
		b.TextSize = 22
		return b
	end
	local nextButton = button("Next", "Next", DAY.Teal, 160, 20)
	local skipButton = button("Skip", "Skip", DAY.Paper, 110, 20 + 160 + 12)

	local page = 1

	local function render()
		local p = Tutorial[page]
		title.Text = p.title
		body.Text = p.body
		count.Text = string.format("%d / %d", page, #Tutorial)
		nextButton.Text = if page >= #Tutorial then "GOT IT!" else "NEXT"
		skipButton.Visible = page < #Tutorial
		card.Rotation = Theme.tilt(page)
		Theme.stampIn(card)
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
