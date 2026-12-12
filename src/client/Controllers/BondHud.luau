--!strict
-- Small Bond panel, top right: one row per classmate you've met, with their rank and a bar to the next.
-- Below that, the night party list: who's joined you and their Echo.
-- Reads the "Bond_<id>" and "Party" player attributes. Hidden until you've got Bond with someone.
-- Placeholder styling. Colors and fonts come from Theme.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)

local Bonds = require(ReplicatedStorage.Shared.Logic.Bonds)
local Party = require(ReplicatedStorage.Shared.Logic.Party)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)

local BondHud = {}

local PANEL_WIDTH = 176
local ROW_HEIGHT = 40

type Row = {
	frame: Frame,
	rank: TextLabel,
	fill: Frame,
}

local function makeRow(parent: Instance, id: string, order: number): Row
	local color = Theme.classmateColor(id)
	local frame = Instance.new("Frame")
	frame.Name = id
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	frame.LayoutOrder = order
	frame.Visible = false
	frame.Parent = parent

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(1, -60, 0, 22)
	name.Font = Theme.Fonts.Bold
	name.TextSize = 15
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = Theme.Colors.Paper
	name.Text = Classmates[id].name
	name.Parent = frame

	local rank = Instance.new("TextLabel")
	rank.BackgroundTransparency = 1
	rank.AnchorPoint = Vector2.new(1, 0)
	rank.Position = UDim2.new(1, 0, 0, 0)
	rank.Size = UDim2.new(0, 60, 0, 22)
	rank.Font = Theme.Fonts.Title
	rank.TextSize = 15
	rank.TextXAlignment = Enum.TextXAlignment.Right
	rank.TextColor3 = color
	rank.Parent = frame

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 0, 0, 25)
	track.Size = UDim2.new(1, 0, 0, 6)
	track.BackgroundColor3 = Theme.Colors.Dim
	track.BorderSizePixel = 0
	track.Parent = frame
	Theme.corner(track, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track
	Theme.corner(fill, 3)

	return { frame = frame, rank = rank, fill = fill }
end

function BondHud.start()
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "BondHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Top right, so it stays clear of the stats on the left and the thumbstick and buttons at the bottom.
	local panel = Instance.new("Frame")
	panel.Name = "BondPanel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -12, 0, 84)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = Theme.Colors.Ink
	panel.BackgroundTransparency = 0.15
	panel.Visible = false
	panel.Parent = gui
	Theme.corner(panel, 10)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 2)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = panel

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = panel

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 20)
	title.LayoutOrder = 0
	title.Font = Theme.Fonts.Title
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Theme.Colors.Muted
	title.Text = "BONDS"
	title.Parent = panel

	local ids = {}
	for id in HangoutData do
		table.insert(ids, id)
	end
	table.sort(ids)

	-- Night party section. Party rows are rebuilt whenever the list changes.
	local PARTY_ORDER = 100
	local partyTitle = title:Clone()
	partyTitle.Text = "NIGHT PARTY"
	partyTitle.Size = UDim2.new(1, 0, 0, 24)
	partyTitle.TextYAlignment = Enum.TextYAlignment.Bottom
	partyTitle.LayoutOrder = PARTY_ORDER
	partyTitle.Visible = false
	partyTitle.Parent = panel
	local partyRows: { TextLabel } = {}
	local partySize = 0

	local rows: { [string]: Row } = {}
	local function updateVisible()
		local any = partySize > 0
		for _, r in rows do
			any = any or r.frame.Visible
		end
		panel.Visible = any
	end

	local function refreshParty()
		for _, label in partyRows do
			label:Destroy()
		end
		partyRows = {}
		local party = Party.fromAttribute(player:GetAttribute("Party"))
		partySize = #party
		partyTitle.Visible = partySize > 0
		for i, id in party do
			local mate = Classmates[id]
			if mate then
				local echo = Echoes[mate.echo]
				local label = Instance.new("TextLabel")
				label.Name = "Party_" .. id
				label.BackgroundTransparency = 1
				label.Size = UDim2.new(1, 0, 0, 22)
				label.LayoutOrder = PARTY_ORDER + i
				label.Font = Theme.Fonts.Bold
				label.TextSize = 15
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.TextColor3 = Theme.classmateColor(id)
				label.Text = if echo then string.format("%s + %s", id, echo.name) else id
				label.Parent = panel
				table.insert(partyRows, label)
			end
		end
		updateVisible()
	end

	local function refresh(id: string)
		local row = rows[id]
		local points = player:GetAttribute("Bond_" .. id)
		if type(points) ~= "number" then
			row.frame.Visible = false
		else
			row.frame.Visible = true
			row.rank.Text = "Rank " .. Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
			local into, needed = Bonds.progress(points)
			row.fill.Size = UDim2.fromScale(if needed == 0 then 1 else into / needed, 1)
		end
		updateVisible()
	end

	for order, id in ids do
		rows[id] = makeRow(panel, id, order)
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(function()
			refresh(id)
		end)
	end
	for _, id in ids do
		refresh(id)
	end
	player:GetAttributeChangedSignal("Party"):Connect(refreshParty)
	refreshParty()
end

return BondHud
