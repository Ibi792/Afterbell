--!strict
-- Small Bond panel, top right: one row per classmate you've met, with their rank and a bar to the next.
-- Below that, the night party list: who's joined you and their Echo.
-- Side Bonds (Data/SideBonds, like Rosa) get rows too, after the classmates, and a toast pops when a
-- new rank unlocks one of their perks.
-- Reads the "Bond_<id>" and "Party" player attributes. Hidden until you've got Bond with someone.
-- Placeholder styling. Colors and fonts come from Theme.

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

local PANEL_WIDTH = 176
local ROW_HEIGHT = 40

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
	name.Size = UDim2.new(1, -60, 0, 22)
	name.Font = Theme.Fonts.Bold
	name.TextSize = 15
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = Theme.Colors.Paper
	name.Text = displayName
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

-- "New perk from Rosa" toast. Top center, above dialogue, so it shows mid-conversation.
-- `row` stacks toasts that pop together (a perk and a gift at the same rank).
local function showToast(gui: ScreenGui, message: string, color: Color3, row: number)
	local toast = Instance.new("TextLabel")
	toast.Name = "PerkToast"
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 70 + row * 92)
	toast.Size = UDim2.new(0, 340, 0, 84)
	toast.BackgroundColor3 = color
	toast.Rotation = -2
	toast.Font = Theme.Fonts.Bold
	toast.TextColor3 = Theme.Colors.Ink
	toast.TextSize = 17
	toast.TextWrapped = true
	toast.Text = message
	toast.Parent = gui
	Theme.corner(toast, 12)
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
