--!strict
-- The Gear screen: a button next to the Echo Book opens your weapon and charm slots and every piece
-- you own. Tap a piece to equip it, tap it again to take it off (GearTap remote, see GearService).
-- Reads the "GearOwned", "Weapon" and "Charm" player attributes. The button shows up once you've
-- picked your day 1 Echo (same as the Echo Book).
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(ReplicatedStorage.Shared.Logic.Gear)
local GearData = require(ReplicatedStorage.Shared.Data.Gear)
local Outfits = require(ReplicatedStorage.Shared.Data.Outfits)
local Wardrobe = require(ReplicatedStorage.Shared.Logic.Wardrobe)
local Theme = require(script.Parent.Parent.Theme)

local GearHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local MUTED = Theme.Colors.Muted
local corner = Theme.corner

local BUTTON_HEIGHT = 56
local CARD_HEIGHT = 76
local EQUIPPED = Theme.Colors.Talk

local function text(parent: Instance, name: string, font: Enum.Font, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = PAPER
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.TextWrapped = true
	l.Parent = parent
	return l
end

local function slotName(slot: string): string
	return if slot == "weapon" then "Weapon" elseif slot == "outfit" then "Outfit" else "Charm"
end

-- One tappable card for an owned piece.
local function card(parent: Instance, def: any, on: boolean, order: number, onTap: (string) -> ())
	local button = Instance.new("TextButton")
	button.Name = def.id
	button.LayoutOrder = order
	button.Text = ""
	button.AutoButtonColor = true
	button.Size = UDim2.new(1, -8, 0, CARD_HEIGHT)
	button.BackgroundColor3 = INK
	button.BackgroundTransparency = 0.05
	button.Parent = parent
	corner(button, Theme.Radius.Medium)
	if on then
		local stroke = Instance.new("UIStroke")
		stroke.Color = EQUIPPED
		stroke.Thickness = 3
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = button
	end

	local title = text(button, "Name", Theme.Fonts.Title, 20)
	title.Position = UDim2.new(0, 14, 0, 8)
	title.Size = UDim2.new(1, -140, 0, 24)
	title.Text = def.name

	local tag = text(button, "Tag", Theme.Fonts.Title, 15)
	tag.AnchorPoint = Vector2.new(1, 0)
	tag.Position = UDim2.new(1, -12, 0, 11)
	tag.Size = UDim2.new(0, 120, 0, 20)
	tag.TextXAlignment = Enum.TextXAlignment.Right
	tag.TextColor3 = if on then EQUIPPED else MUTED
	tag.Text = if on then "EQUIPPED" else slotName(def.slot):upper()

	local body = text(button, "Blurb", Theme.Fonts.Body, 15)
	body.Position = UDim2.new(0, 14, 0, 36)
	body.Size = UDim2.new(1, -28, 1, -40)
	body.Text = def.blurb

	button.Activated:Connect(function()
		onTap(def.id)
	end)
end

function GearHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local tapRemote = remotes:WaitForChild("GearTap") :: RemoteEvent
	local outfitRemote = remotes:WaitForChild("OutfitTap") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "GearHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 12 -- under dialogue and battle screens
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Top-right, just left of the Echo Book button.
	local open = Instance.new("TextButton")
	open.Name = "OpenGear"
	open.AnchorPoint = Vector2.new(1, 0)
	open.Position = UDim2.new(1, -152, 0, 12)
	open.Size = UDim2.new(0, 96, 0, BUTTON_HEIGHT)
	open.BackgroundColor3 = Theme.Colors.Button
	open.Font = Theme.Fonts.Title
	open.TextSize = 18
	open.TextColor3 = PAPER
	open.Text = "Gear"
	open.Visible = false
	open.Parent = gui
	Theme.tab(open, Theme.Riot.Day.Teal, Theme.Riot.Day.Ink, 3)
	corner(open, Theme.Radius.Medium)

	local overlay = Instance.new("TextButton") -- a button so taps don't fall through to the world
	overlay.Name = "Gear"
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.fromRGB(24, 28, 44)
	overlay.BackgroundTransparency = 0.08
	overlay.Visible = false
	overlay.Parent = gui

	local header = text(overlay, "Title", Theme.Fonts.Title, 26)
	header.Position = UDim2.new(0, 20, 0, 14)
	header.Size = UDim2.new(1, -40, 0, 32)
	header.Text = "Gear"

	-- What's on right now, and what it adds up to.
	local summary = text(overlay, "Equipped", Theme.Fonts.Body, 17)
	summary.Position = UDim2.new(0, 20, 0, 50)
	summary.Size = UDim2.new(1, -40, 0, 48)

	local list = Instance.new("ScrollingFrame")
	list.Name = "Pieces"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 20, 0, 104)
	list.Size = UDim2.new(1, -40, 1, -104 - BUTTON_HEIGHT - 28)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 4
	list.Parent = overlay
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local width = Instance.new("UISizeConstraint")
	width.MaxSize = Vector2.new(640, math.huge)
	width.Parent = list

	local empty = text(list, "Empty", Theme.Fonts.Body, 17)
	empty.Size = UDim2.new(1, -8, 0, 60)
	empty.TextColor3 = MUTED
	empty.Text =
		"No gear yet. Find some in the Underside, or buy some at the gear stand next to the snack machine."

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 1)
	close.Position = UDim2.new(1, -20, 1, -16)
	close.Size = UDim2.new(0, 160, 0, BUTTON_HEIGHT)
	close.BackgroundColor3 = Theme.Colors.Day
	close.Font = Theme.Fonts.Title
	close.TextSize = 22
	close.TextColor3 = PAPER
	close.Text = "Close"
	close.Parent = overlay
	corner(close, Theme.Radius.Medium)

	local function bonusText(weapon: string?, charm: string?): string
		local state: Gear.State = { owned = {}, weapon = weapon, charm = charm }
		local totals = Gear.totals(state, GearData)
		local parts = {}
		if totals.attack > 0 then
			table.insert(parts, "+" .. totals.attack .. " attack")
		end
		if totals.maxHp > 0 then
			table.insert(parts, "+" .. totals.maxHp .. " HP")
		end
		if totals.maxSp > 0 then
			table.insert(parts, "+" .. totals.maxSp .. " SP")
		end
		if totals.speed > 0 then
			table.insert(parts, "+" .. totals.speed .. " speed")
		end
		return if #parts > 0 then table.concat(parts, ", ") else "nothing yet"
	end

	local function render()
		local book = player:GetAttribute("EchoBook")
		open.Visible = type(book) == "string" and book ~= "" and not overlay.Visible
		local weaponAttr = player:GetAttribute("Weapon")
		local charmAttr = player:GetAttribute("Charm")
		local weapon: string? = if type(weaponAttr) == "string" then weaponAttr else nil
		local charm: string? = if type(charmAttr) == "string" then charmAttr else nil
		local weaponDef = if weapon then GearData[weapon] else nil
		local charmDef = if charm then GearData[charm] else nil
		local outfitAttr = player:GetAttribute("Outfit")
		local outfit = if type(outfitAttr) == "string" then Wardrobe.find(Outfits, outfitAttr) else nil
		summary.Text = string.format(
			"Weapon: %s   Charm: %s\nOutfit: %s   In fights: %s",
			if weaponDef then weaponDef.name else "none",
			if charmDef then charmDef.name else "none",
			if outfit then outfit.name else "none",
			bonusText(weapon, charm)
		)

		for _, child in list:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		-- Weapons first, then charms, each by name.
		local owned = Gear.decode(player:GetAttribute("GearOwned"))
		local defs = {}
		for id in owned do
			if GearData[id] then
				table.insert(defs, GearData[id])
			end
		end
		table.sort(defs, function(a, b)
			if a.slot ~= b.slot then
				return a.slot == "weapon"
			end
			return a.name < b.name
		end)
		for i, def in defs do
			card(list, def, def.id == weapon or def.id == charm, i, function(id)
				tapRemote:FireServer(id)
			end)
		end
		-- Outfits (cosmetic, from side Bonds) after the gear.
		local unlocked = {}
		local rawUnlocked = player:GetAttribute("OutfitsUnlocked")
		if type(rawUnlocked) == "string" then
			for id in string.gmatch(rawUnlocked, "[^,]+") do
				local o = Wardrobe.find(Outfits, id)
				if o then
					table.insert(unlocked, o)
				end
			end
		end
		for i, o in unlocked do
			local fake = { id = o.id, name = o.name, blurb = o.blurb, slot = "outfit" }
			card(list, fake, outfit ~= nil and outfit.id == o.id, #defs + i, function(id)
				outfitRemote:FireServer(id)
			end)
		end
		empty.Visible = #defs == 0 and #unlocked == 0
	end

	open.Activated:Connect(function()
		overlay.Visible = true
		render()
	end)
	close.Activated:Connect(function()
		overlay.Visible = false
		render()
	end)
	for _, name in { "EchoBook", "GearOwned", "Weapon", "Charm", "Outfit", "OutfitsUnlocked" } do
		player:GetAttributeChangedSignal(name):Connect(render)
	end
	render()
end

return GearHud
