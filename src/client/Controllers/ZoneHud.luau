--!strict
-- Small "where am I" tag under the date panel. The server sets the player's ZoneLabel attribute.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local Theme = require(script.Parent.Parent.Theme)

local ZoneHud = {}

function ZoneHud.start()
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "ZoneHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local tag = Instance.new("TextLabel")
	tag.Name = "ZoneTag"
	tag.AnchorPoint = Vector2.new(0.5, 0)
	tag.Position = UDim2.new(0.5, 0, 0, 74)
	tag.Size = UDim2.new(0, 180, 0, 26)
	tag.BackgroundColor3 = Theme.Colors.Paper
	tag.TextColor3 = Theme.Colors.Ink
	tag.Font = Theme.Fonts.Bold
	tag.TextSize = 16
	tag.Text = ""
	tag.Visible = false
	tag.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = tag

	local function refresh()
		local label = player:GetAttribute("ZoneLabel")
		local text = if type(label) == "string" then label else ""
		tag.Text = text
		tag.Visible = text ~= ""
	end

	player:GetAttributeChangedSignal("ZoneLabel"):Connect(refresh)
	refresh()
end

return ZoneHud
