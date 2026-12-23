--!strict
-- Small Bond panel, top right: one row per classmate you've met, with their rank and a bar to the next.
-- Below that, the night party list: who's joined you and their Echo.
-- Side Bonds (Data/SideBonds, like Rosa) get rows too, after the classmates, and a toast pops when a
-- new rank unlocks one of their perks.
-- Reads the "Bond_<id>" and "Party" player attributes. Hidden until you've got Bond with someone.
-- Notebook Riot v2: a tilted paper sticker with an ink edge and a BONDS tape label; each row has the name, a
-- rank chip in that person's color and a thick bar. Perk toasts stamp in.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local Bonds = require(ReplicatedStorage.Shared.Logic.Bonds)
local Names = require(ReplicatedStorage.Shared.Logic.Names)
local Party = require(ReplicatedStorage.Shared.Logic.Party)
local Echoes = require(ReplicatedStorage.Shared.Data.Echoes)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local SideBondDefs = require(ReplicatedStorage.Shared.Data.SideBonds)
local GearData = require(ReplicatedStorage.Shared.Data.Gear)
local Outfits = require(ReplicatedStorage.Shared.Data.Outfits)
local Evolution = require(ReplicatedStorage.Shared.Logic.Evolution)

local BondHud = {}

local DAY = Theme.Riot.Day
local FONTS = Theme.Riot.Fonts
local PANEL_WIDTH = 196
local ROW_HEIGHT = 42

type Row = {
	frame: Frame,
	rank: TextLabel,
	fill: Frame,
}

local function makeRow(parent: Instance, id: string, displayName: string, color: Color3, order: number): Row
	local frame = Instance.new("Frame")
	frame.Name = id
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	frame.LayoutOrder = order
	frame.Visible = false
	frame.Parent = parent

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(1, -64, 0, 22)
	name.Font = FONTS.Body
	name.TextSize = 16
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.TextColor3 = DAY.Ink
	name.Text = displayName
	name.Parent = frame

	local rank = Instance.new("TextLabel")
	rank.BackgroundTransparency = 0
	rank.BackgroundColor3 = color
	rank.BorderSizePixel = 0
	rank.AnchorPoint = Vector2.new(1, 0)
	rank.Position = UDim2.new(1, 0, 0, 0)
	rank.Size = UDim2.new(0, 60, 0, 22)
	rank.Rotation = 3
	rank.Font = FONTS.Display
	rank.TextSize = 16
	rank.TextColor3 = DAY.Ink
	rank.Parent = frame

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 0, 0, 27)
	track.Size = UDim2.new(1, 0, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(228, 218, 202)
	track.BorderSizePixel = 0
	track.Parent = frame
	local trackEdge = Instance.new("UIStroke")
	trackEdge.Color = DAY.Ink
	trackEdge.Thickness = 2
	trackEdge.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track

	return { frame = frame, rank = rank, fill = fill }
end

-- "New perk from Rosa" toast. Top center, above dialogue, so it shows mid-conversation.
-- `row` stacks toasts that pop together (a perk and a gift at the same rank).
local function showToast(gui: ScreenGui, message: string, color: Color3, row: number)
	local toast = Instance.new("TextLabel")
	toast.Name = "PerkToast"
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 70 + row * 92)
	toast.Size = UDim2.new(0, 360, 0, 84)
	toast.BackgroundColor3 = color
	toast.BorderSizePixel = 0
	toast.Rotation = if row % 2 == 0 then -4 else 3
	toast.Font = FONTS.Body
	toast.TextColor3 = DAY.Ink
	toast.TextSize = 18
	toast.TextWrapped = true
	toast.Text = message
	toast.Parent = gui
	local edge = Instance.new("UIStroke")
	edge.Color = DAY.Ink
	edge.Thickness = 4
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = toast
	Theme.stampIn(toast)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = toast

	local fade = TweenService:Create(
		toast,
		TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 3.5),
		{ BackgroundTransparency = 1, TextTransparency = 1 }
	)
	fade.Completed:Connect(function()
		toast:Destroy()
	end)
	fade:Play()
end

function BondHud.start()
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "BondHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Top right, so it stays clear of the stats on the left and the thumbstick and buttons at the bottom.
	-- It scrolls once it gets taller than about 40% of the screen (lots of Bonds), so it never runs into
	-- the Next button in the bottom-right.
	local panel = Instance.new("ScrollingFrame")
	panel.Name = "BondPanel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -12, 0, 84)
	panel.Size = UDim2.new(0, PANEL_WIDTH, 0, 0)
	panel.CanvasSize = UDim2.new(0, 0, 0, 0)
	panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panel.ScrollingDirection = Enum.ScrollingDirection.Y
	panel.ScrollBarThickness = 4
	panel.BorderSizePixel = 0
	panel.BackgroundColor3 = DAY.Paper
	panel.BackgroundTransparency = 0
	panel.Rotation = 2
	panel.ScrollBarImageColor3 = DAY.Ink
	panel.Visible = false
	panel.Parent = gui
	local panelEdge = Instance.new("UIStroke")
	panelEdge.Color = DAY.Ink
	panelEdge.Thickness = 3
	panelEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	panelEdge.Parent = panel

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 2)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = panel

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = panel

	local function fitHeight()
		local camera = workspace.CurrentCamera
		local screen = if camera then camera.ViewportSize.Y else 600
		local want = layout.AbsoluteContentSize.Y + 8 -- plus padding
		panel.Size = UDim2.new(0, PANEL_WIDTH, 0, math.min(want, math.max(120, screen * 0.4)))
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitHeight)
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitHeight)
	end
	fitHeight()

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 26)
	title.LayoutOrder = 0
	title.Font = FONTS.Display
	title.TextSize = 20
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = DAY.Pink
	title.Text = "BONDS"
	title.Parent = panel

	local ids = {}
	for id in HangoutData do
		table.insert(ids, id)
	end
	table.sort(ids)
	local sideIds = {}
	for id in SideBondDefs do
		table.insert(sideIds, id)
	end
	table.sort(sideIds)

	-- Perk toasts sit above dialogue and the battle screen.
	local toastGui = Instance.new("ScreenGui")
	toastGui.Name = "PerkToasts"
	toastGui.ResetOnSpawn = false
	toastGui.DisplayOrder = 50
	toastGui.Parent = player:WaitForChild("PlayerGui")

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
				local echo = Echoes[Evolution.echoFor(mate, Evolution.decode(player:GetAttribute("Evolved")))]
				local label = Instance.new("TextLabel")
				label.Name = "Party_" .. id
				label.BackgroundTransparency = 1
				label.Size = UDim2.new(1, 0, 0, 22)
				label.LayoutOrder = PARTY_ORDER + i
				label.Font = FONTS.Body
				label.TextSize = 16
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.TextColor3 = DAY.Ink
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
			row.rank.Text = "RK " .. Bonds.rankFor(points, Bonds.SLICE_MAX_RANK)
			local into, needed = Bonds.progress(points)
			row.fill.Size = UDim2.fromScale(if needed == 0 then 1 else into / needed, 1)
		end
		updateVisible()
	end

	for order, id in ids do
		rows[id] = makeRow(panel, id, Classmates[id].name, Theme.classmateColor(id), order)
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(function()
			refresh(id)
		end)
	end
	for _, id in ids do
		refresh(id)
	end

	-- Side Bonds: rows after the classmates, and a toast for each perk a new rank unlocks.
	for i, id in sideIds do
		local def = SideBondDefs[id]
		local color = Color3.fromRGB(def.color[1], def.color[2], def.color[3])
		rows[id] = makeRow(panel, id, def.name, color, #ids + i)
		local function currentRank(): number?
			local points = player:GetAttribute("Bond_" .. id)
			return if type(points) == "number" then Bonds.rankFor(points, Bonds.SLICE_MAX_RANK) else nil
		end
		local lastRank = currentRank() -- nil until the save loads, so loading never toasts
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(function()
			refresh(id)
			local rank = currentRank()
			if rank and lastRank and rank > lastRank then
				SoundController.play("rank_up")
				local who = Names.short(id, SideBondDefs)
				for r = lastRank + 1, rank do
					local row = 0
					local perk = def.perks[r]
					if perk then
						local message = string.format("New perk from %s: %s!\n%s", who, perk.name, perk.text)
						showToast(toastGui, message, color, row)
						row += 1
					end
					for _, outfit in Outfits do
						if outfit.from == id and outfit.rank == r then
							local message = string.format(
								"New outfit from %s: %s!\nWear it from the Gear button.",
								who,
								outfit.name
							)
							showToast(toastGui, message, color, row)
							row += 1
						end
					end
					local gift = if def.gifts then def.gifts[r] else nil
					local piece = if gift then GearData[gift] else nil
					if piece then
						local message = string.format(
							"%s gave you a gift: %s!\nPut it on from the Gear button.",
							who,
							piece.name
						)
						showToast(toastGui, message, color, row)
					end
				end
			end
			lastRank = rank
		end)
		refresh(id)
	end
	player:GetAttributeChangedSignal("Party"):Connect(refreshParty)
	player:GetAttributeChangedSignal("Evolved"):Connect(refreshParty)
	refreshParty()
end

return BondHud
