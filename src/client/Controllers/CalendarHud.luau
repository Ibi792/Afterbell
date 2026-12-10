--!strict
-- Mobile-first calendar HUD: current day and time block, plus a big button to move time forward.
-- Placeholder styling. Isaac owns the final UI look (see docs/DESIGN.md, Art section).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CalendarHud = {}

local INK = Color3.fromRGB(20, 20, 28)
local PAPER = Color3.fromRGB(250, 246, 238)
local ACCENT = Color3.fromRGB(64, 120, 255)
local NIGHT = Color3.fromRGB(150, 70, 230)

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function CalendarHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local calendarChanged = remotes:WaitForChild("CalendarChanged") :: RemoteEvent
	local requestAdvance = remotes:WaitForChild("RequestAdvance") :: RemoteEvent
	local requestCalendar = remotes:WaitForChild("RequestCalendar") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "CalendarHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Date panel, top center, angled feel via slight rotation
	local panel = Instance.new("Frame")
	panel.Name = "DatePanel"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, 12)
	panel.Size = UDim2.new(0, 260, 0, 56)
	panel.BackgroundColor3 = INK
	panel.Rotation = -2
	panel.Parent = gui
	corner(panel, 10)

	local label = Instance.new("TextLabel")
	label.Name = "DateLabel"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = PAPER
	label.TextScaled = true
	label.Text = "Loading..."
	label.Parent = panel
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = label

	-- Big thumb-reach button, bottom right
	local button = Instance.new("TextButton")
	button.Name = "AdvanceButton"
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -20, 1, -20)
	button.Size = UDim2.new(0, 180, 0, 72)
	button.BackgroundColor3 = ACCENT
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = PAPER
	button.TextSize = 22
	button.Text = "Next ▶"
	button.AutoButtonColor = true
	button.Parent = gui
	corner(button, 14)

	button.Activated:Connect(function()
		requestAdvance:FireServer()
	end)

	calendarChanged.OnClientEvent:Connect(function(state, text: string, canEnterUnderside: boolean)
		label.Text = text
		if state.day > 5 then
			button.Text = "Slice complete"
			button.Active = false
			button.AutoButtonColor = false
		elseif canEnterUnderside then
			button.Text = "Into the Underside"
			button.BackgroundColor3 = NIGHT
		else
			button.Text = "Next ▶"
			button.BackgroundColor3 = ACCENT
		end
	end)

	requestCalendar:FireServer()
end

return CalendarHud
