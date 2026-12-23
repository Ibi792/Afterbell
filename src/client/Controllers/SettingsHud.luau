--!strict
-- Settings: a button in the top-right (left of Gear) opens Music and Sound effects volume (big minus and
-- plus buttons, 0 to 10) and How to play. Volumes save on the server (SettingsSet remote) and this
-- client applies them to the "Music" and "Effects" SoundGroups that SettingsService makes.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Settings = require(ReplicatedStorage.Shared.Logic.Settings)
local Theme = require(script.Parent.Parent.Theme)
local TutorialHud = require(script.Parent.TutorialHud)

local SettingsHud = {}

local PAPER = Theme.Colors.Paper
local corner = Theme.corner

local BUTTON_HEIGHT = 56
local PANEL_WIDTH = 420

local ROWS = {
	{ kind = "music", label = "Music", attribute = "MusicVolume", group = "Music" },
	{ kind = "effects", label = "Sound effects", attribute = "EffectsVolume", group = "Effects" },
}

local function bigButton(parent: Instance, name: string, label: string, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.new(0, BUTTON_HEIGHT, 0, BUTTON_HEIGHT)
	b.BackgroundColor3 = color
	b.Font = Theme.Fonts.Title
	b.TextSize = 28
	b.TextColor3 = PAPER
	b.Text = label
	b.Parent = parent
	corner(b, Theme.Radius.Medium)
	return b
end

function SettingsHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local setRemote = remotes:WaitForChild("SettingsSet") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "SettingsHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 12 -- the button sits with the Gear and Echo Book buttons
	gui.Parent = player:WaitForChild("PlayerGui")

	local open = Instance.new("TextButton")
	open.Name = "OpenSettings"
	open.AnchorPoint = Vector2.new(1, 0)
	open.Position = UDim2.new(1, -256, 0, 12)
	open.Size = UDim2.new(0, 112, 0, BUTTON_HEIGHT)
	open.BackgroundColor3 = Theme.Colors.Button
	open.Font = Theme.Fonts.Title
	open.TextSize = 18
	open.TextColor3 = PAPER
	open.Text = "Settings"
	open.Parent = gui
	Theme.tab(open, Theme.Riot.Day.Paper, Theme.Riot.Day.Ink, -2)
	corner(open, Theme.Radius.Medium)

	local menuGui = Instance.new("ScreenGui")
	menuGui.Name = "SettingsMenu"
	menuGui.ResetOnSpawn = false
	menuGui.DisplayOrder = 22 -- above the HUD and the Echo pick screen, under the how-to-play cards
	menuGui.Enabled = false
	menuGui.Parent = player:WaitForChild("PlayerGui")

	local shade = Instance.new("TextButton") -- a button so taps don't fall through to the world
	shade.Name = "Shade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.45
	shade.Parent = menuGui

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = Theme.Colors.Ink
	panel.Parent = menuGui
	corner(panel, Theme.Radius.Medium)
	local maxWidth = Instance.new("UISizeConstraint")
	maxWidth.MaxSize = Vector2.new(PANEL_WIDTH, math.huge)
	maxWidth.Parent = panel
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = panel

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 28)
	title.LayoutOrder = 1
	title.Font = Theme.Fonts.Title
	title.TextSize = 22
	title.TextColor3 = PAPER
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "Settings"
	title.Parent = panel

	-- Local copies so fast taps don't wait on the server; the attributes catch up.
	local levels: { [string]: number } = {}
	local valueLabels: { [string]: TextLabel } = {}

	local function apply(kind: string)
		for _, row in ROWS do
			if row.kind == kind then
				local group = SoundService:FindFirstChild(row.group)
				if group and group:IsA("SoundGroup") then
					group.Volume = Settings.scale(levels[kind])
				end
				local label = valueLabels[kind]
				label.Text = if levels[kind] == 0 then "Off" else tostring(levels[kind])
			end
		end
	end

	for i, row in ROWS do
		local line = Instance.new("Frame")
		line.Name = row.group
		line.BackgroundTransparency = 1
		line.Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT)
		line.LayoutOrder = 10 + i
		line.Parent = panel

		local name = Instance.new("TextLabel")
		name.Name = "Label"
		name.BackgroundTransparency = 1
		name.Size = UDim2.new(1, -(BUTTON_HEIGHT * 2 + 70), 1, 0)
		name.Font = Theme.Fonts.Bold
		name.TextSize = 19
		name.TextColor3 = PAPER
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Text = row.label
		name.Parent = line

		local minus = bigButton(line, "Down", "-", Theme.Colors.Button)
		minus.AnchorPoint = Vector2.new(1, 0)
		minus.Position = UDim2.new(1, -(BUTTON_HEIGHT + 62), 0, 0)

		local value = Instance.new("TextLabel")
		value.Name = "Value"
		value.BackgroundTransparency = 1
		value.AnchorPoint = Vector2.new(1, 0)
		value.Position = UDim2.new(1, -(BUTTON_HEIGHT + 4), 0, 0)
		value.Size = UDim2.new(0, 54, 1, 0)
		value.Font = Theme.Fonts.Title
		value.TextSize = 22
		value.TextColor3 = Theme.Colors.Talk
		value.Parent = line
		valueLabels[row.kind] = value

		local plus = bigButton(line, "Up", "+", Theme.Colors.Day)
		plus.AnchorPoint = Vector2.new(1, 0)
		plus.Position = UDim2.fromScale(1, 0)

		local function step(by: number)
			local now = levels[row.kind]
			local after = math.clamp(now + by, 0, Settings.MAX_VOLUME)
			if after ~= now then
				levels[row.kind] = after
				apply(row.kind)
				setRemote:FireServer(row.kind, after)
			end
		end
		minus.Activated:Connect(function()
			step(-1)
		end)
		plus.Activated:Connect(function()
			step(1)
		end)

		local function fromAttribute()
			local saved = player:GetAttribute(row.attribute)
			levels[row.kind] = if type(saved) == "number" then saved else Settings.DEFAULT_VOLUME
			apply(row.kind)
		end
		player:GetAttributeChangedSignal(row.attribute):Connect(fromAttribute)
		fromAttribute()
	end

	-- The SoundGroups come from the server and may land a moment after this runs.
	task.spawn(function()
		for _, row in ROWS do
			SoundService:WaitForChild(row.group, 30)
			apply(row.kind)
		end
	end)

	-- Bottom line: How to play on the left, Close on the right under your thumb.
	local bottom = Instance.new("Frame")
	bottom.Name = "Bottom"
	bottom.BackgroundTransparency = 1
	bottom.Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT)
	bottom.LayoutOrder = 60
	bottom.Parent = panel

	local howTo = Instance.new("TextButton")
	howTo.Name = "HowToPlay"
	howTo.Size = UDim2.new(0, 160, 0, BUTTON_HEIGHT)
	howTo.BackgroundColor3 = Theme.Colors.Night
	howTo.Font = Theme.Fonts.Title
	howTo.TextSize = 19
	howTo.TextColor3 = PAPER
	howTo.Text = "How to play"
	howTo.Parent = bottom
	corner(howTo, Theme.Radius.Medium)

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

	local function hide()
		menuGui.Enabled = false
	end
	open.Activated:Connect(function()
		menuGui.Enabled = true
	end)
	close.Activated:Connect(hide)
	shade.Activated:Connect(hide)
	howTo.Activated:Connect(function()
		hide()
		TutorialHud.show()
	end)
end

return SettingsHud
