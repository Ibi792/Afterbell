--!strict
-- Mobile-first calendar HUD: current day and time block, plus a big button to move time forward.
-- Placeholder styling. Isaac owns the final UI look (see docs/DESIGN.md, Art section).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local Worlds = require(game:GetService("ReplicatedStorage").Shared.Data.Worlds)

local CalendarHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local ACCENT = Theme.Colors.Day
local NIGHT = Theme.Colors.Night

local corner = Theme.corner

function CalendarHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local calendarChanged = remotes:WaitForChild("CalendarChanged") :: RemoteEvent
	local requestAdvance = remotes:WaitForChild("RequestAdvance") :: RemoteEvent
	local requestCalendar = remotes:WaitForChild("RequestCalendar") :: RemoteEvent
	local enterUnderside = remotes:WaitForChild("EnterUnderside") :: RemoteEvent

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
	label.Font = Theme.Fonts.Title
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
	button.Font = Theme.Fonts.Bold
	button.TextColor3 = PAPER
	button.TextSize = 22
	button.Text = "Next ▶"
	button.AutoButtonColor = true
	button.Parent = gui
	corner(button, 14)

	-- Evening only: skip the Underside tonight and go straight to tomorrow.
	local skip = Instance.new("TextButton")
	skip.Name = "SkipButton"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -20, 1, -104)
	skip.Size = UDim2.new(0, 180, 0, 56)
	skip.BackgroundColor3 = Theme.Colors.Button
	skip.Font = Theme.Fonts.Bold
	skip.TextColor3 = PAPER
	skip.TextSize = 18
	skip.Text = "Skip tonight ▶"
	skip.Visible = false
	skip.Parent = gui
	corner(skip, 12)

	local underside = false -- the big button means "Into the Underside" right now

	-- World picker: once a second world is open, "Into the Underside" asks which one. Big buttons stacked
	-- up from the bottom-right, newest world on top, Back at the bottom under your thumb.
	local picker = Instance.new("Frame")
	picker.Name = "WorldPicker"
	picker.AnchorPoint = Vector2.new(1, 1)
	picker.Position = UDim2.new(1, -20, 1, -20)
	picker.Size = UDim2.new(0, 260, 0, 0)
	picker.AutomaticSize = Enum.AutomaticSize.Y
	picker.BackgroundTransparency = 1
	picker.Visible = false
	picker.Parent = gui
	local pickerLayout = Instance.new("UIListLayout")
	pickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pickerLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	pickerLayout.Padding = UDim.new(0, 8)
	pickerLayout.Parent = picker

	local function pickerButton(name: string, text: string, color: Color3, order: number): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.LayoutOrder = order
		b.Size = UDim2.new(1, 0, 0, 64)
		b.BackgroundColor3 = color
		b.Font = Theme.Fonts.Bold
		b.TextColor3 = PAPER
		b.TextSize = 20
		b.TextWrapped = true
		b.Text = text
		b.Parent = picker
		corner(b, 14)
		return b
	end

	local function closePicker()
		picker.Visible = false
		local away = player:GetAttribute("InUnderside") == true
		button.Visible = not away
		skip.Visible = not away and underside
	end

	local function openPicker(open: number)
		for _, child in picker:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for i = 1, math.min(open, #Worlds) do
			local w = Worlds[i]
			local b =
				pickerButton("World" .. w.id, string.format("World %d: %s", w.id, w.name), NIGHT, 100 - i)
			b.Activated:Connect(function()
				closePicker()
				enterUnderside:FireServer(w.id)
			end)
		end
		local back = pickerButton("Back", "Back", Theme.Colors.Button, 200)
		back.Size = UDim2.new(1, 0, 0, 56)
		back.Activated:Connect(closePicker)
		button.Visible = false
		skip.Visible = false
		picker.Visible = true
	end

	button.Activated:Connect(function()
		if underside then
			local open = player:GetAttribute("WorldsOpen")
			if type(open) == "number" and open > 1 then
				openPicker(open)
			else
				enterUnderside:FireServer(1)
			end
		else
			requestAdvance:FireServer()
		end
	end)
	skip.Activated:Connect(function()
		requestAdvance:FireServer()
	end)

	-- Down in the Underside the run has its own buttons, so the calendar's step aside.
	local function updateVisible()
		local away = player:GetAttribute("InUnderside") == true
		if away then
			picker.Visible = false
		end
		button.Visible = not away and not picker.Visible
		skip.Visible = not away and underside and not picker.Visible
	end
	player:GetAttributeChangedSignal("InUnderside"):Connect(updateVisible)

	calendarChanged.OnClientEvent:Connect(function(_state, text: string, canEnterUnderside: boolean)
		label.Text = text
		underside = false
		picker.Visible = false
		if canEnterUnderside then
			underside = true
			button.Text = "Into the Underside"
			button.BackgroundColor3 = NIGHT
		else
			button.Text = "Next ▶"
			button.BackgroundColor3 = ACCENT
		end
		updateVisible()
	end)

	requestCalendar:FireServer()
end

return CalendarHud
