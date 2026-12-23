--!strict
-- Small "where am I" tag under the date panel. The server sets the player's ZoneLabel attribute.
-- Notebook Riot v2: a strip of masking tape with the place name in marker, stamped in when it changes.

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
	tag.Size = UDim2.new(0, 190, 0, 30)
	tag.BackgroundColor3 = Theme.Riot.Day.Highlighter
	tag.BorderSizePixel = 0
	tag.Rotation = -3
	tag.TextColor3 = Theme.Riot.Day.Ink
	tag.Font = Theme.Riot.Fonts.Hand
	tag.TextSize = 18
	tag.Text = ""
	tag.Visible = false
	tag.Parent = gui
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.Riot.Day.Ink
	edge.Thickness = 2
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = tag

	local function refresh()
		local label = player:GetAttribute("ZoneLabel")
		local text = if type(label) == "string" then label else ""
		local changed = tag.Text ~= text
		tag.Text = text
		tag.Visible = text ~= ""
		if changed and tag.Visible then
			Theme.stampIn(tag)
		end
	end

	player:GetAttributeChangedSignal("ZoneLabel"):Connect(refresh)
	refresh()
end

return ZoneHud
