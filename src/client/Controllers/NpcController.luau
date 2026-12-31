--!strict
-- Draws classmates for this player only. Everyone has their own calendar, so Juno might be at the
-- arcade for you and on the roof for a friend on a different day. Each classmate stands at the
-- hangout spot for your day. The prompt says "Hang out" in After school and "Talk" otherwise.
-- Tapping asks the server (HangoutService), which checks you're really there.
-- Side Bonds (Data/SideBonds, like Rosa) are drawn the same way at their spot for your day, and hidden on
-- their days off. Their prompt says "Hang out" in After school and in an Evening you haven't spent in the
-- Underside. Tapping one asks SideBondService.
-- Crewmates whose Hollow is still up are greyed out (Logic/Story): their colors drain until you beat the
-- boss of the world built from their problem. Read from the "BossesCleared" attribute, so it's per player.
-- Townspeople (Story.TOWNSFOLK: Grandpa Joe, Pip, Mr. Hollis, Ms. Okafor, Mrs. Lim) grey out the same way once their story beat
-- has happened ("StorySeen" attribute), until your side Bond with them is high enough ("Bond_<id>") or
-- the world built from their problem is cleared.
-- Act 3: side Bond friends who said yes to Saturday (Story.rallied) get a small "SAT: I'M IN!" sign
-- standing next to them, wherever their spot is that day.
-- Placeholder block figures. Isaac owns the final look.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local SideBonds = require(ReplicatedStorage.Shared.Logic.SideBonds)
local SideBondDefs = require(ReplicatedStorage.Shared.Data.SideBonds)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)
local Story = require(ReplicatedStorage.Shared.Logic.Story)
local Worlds = require(ReplicatedStorage.Shared.Data.Worlds)
local Bonds = require(ReplicatedStorage.Shared.Logic.Bonds)
local Theme = require(script.Parent.Parent.Theme)

local NpcController = {}

type Npc = {
	model: Model,
	prompt: ProximityPrompt,
}

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

-- Builds a figure at the origin. place() moves it to a spot. `onTalk` runs when the prompt is tapped.
local function build(id: string, displayName: string, color: Color3, folder: Instance, onTalk: () -> ()): Npc
	local model = Instance.new("Model")
	model.Name = id
	local body = part(model, "Body", Vector3.new(2, 3, 1), CFrame.new(0, 2.5, 0), color)
	part(model, "Legs", Vector3.new(2, 1.6, 1), CFrame.new(0, 0.8, 0), Theme.Colors.NpcLegs)
	part(
		model,
		"Head",
		Vector3.new(1.6, 1.6, 1.6),
		CFrame.new(0, 4.8, 0),
		Theme.Colors.NpcSkin,
		Enum.PartType.Ball
	)
	model.PrimaryPart = body

	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.new(0, 160, 0, 36)
	tag.StudsOffset = Vector3.new(0, 4, 0)
	tag.MaxDistance = 80
	tag.LightInfluence = 0
	tag.Parent = body
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Theme.Fonts.Title
	label.TextScaled = true
	label.TextColor3 = Theme.Colors.NpcName
	label.TextStrokeTransparency = 0.3
	label.Text = displayName
	label.Parent = tag

	-- ProximityPrompt shows a big tap button on phones.
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = displayName
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	prompt.Triggered:Connect(onTalk)

	model.Parent = folder
	return { model = model, prompt = prompt }
end

-- Moves a figure to a spot label, a little off the spot sign, facing the middle of the map.
-- No spot (a side Bond's day off): the figure is taken out of the world.
local function place(npc: Npc, folder: Instance, label: string?)
	local spotId = if label then HubSpots.idFor(label) else nil
	local floor = if spotId then HubSpots.position(spotId) else nil
	if floor == nil then
		npc.model.Parent = nil
		return
	end
	local base = CFrame.lookAt(floor + Vector3.new(0, 0, -3), Vector3.new(0, floor.Y, 0))
	npc.model:PivotTo(base)
	npc.model.Parent = folder
end

function NpcController.start()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local calendarChanged = remotes:WaitForChild("CalendarChanged") :: RemoteEvent
	local talkTo = remotes:WaitForChild("TalkTo") :: RemoteEvent

	local folder = Instance.new("Folder")
	folder.Name = "Classmates"
	folder.Parent = workspace

	local sideTalk = remotes:WaitForChild("SideTalk") :: RemoteEvent

	local npcs: { [string]: Npc } = {}
	for id in HangoutData do
		npcs[id] = build(id, Classmates[id].name, Theme.classmateColor(id), folder, function()
			talkTo:FireServer(id)
		end)
	end
	local sideNpcs: { [string]: Npc } = {}
	for id, def in SideBondDefs do
		local c = def.color
		sideNpcs[id] = build(id, def.name, Color3.fromRGB(c[1], c[2], c[3]), folder, function()
			sideTalk:FireServer(id)
		end)
		sideNpcs[id].model.Parent = nil -- until we know the day
	end

	-- Greying out. Each part remembers its real color so it comes back exactly.
	local realColors: { [Model]: { [BasePart]: Color3 } } = {}
	local function remember(npc: Npc)
		local colors: { [BasePart]: Color3 } = {}
		for _, d in npc.model:GetDescendants() do
			if d:IsA("BasePart") then
				colors[d] = d.Color
			end
		end
		realColors[npc.model] = colors
	end
	for _, npc in npcs do
		remember(npc)
	end
	for _, npc in sideNpcs do
		remember(npc)
	end
	-- Rally signs go in after remember(), so greying out never touches them.
	local Day = Theme.Riot.Day
	local rallySigns: { [string]: { BasePart } } = {}
	for id, npc in sideNpcs do
		local post = part(npc.model, "RallyPost", Vector3.new(0.3, 3, 0.3), CFrame.new(2.6, 1.5, 0), Day.Ink)
		local board = part(
			npc.model,
			"RallySign",
			Vector3.new(2.6, 1.4, 0.2),
			CFrame.new(2.6, 3.4, 0) * CFrame.Angles(0, 0, math.rad(-6)),
			Day.Highlighter
		)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.PixelsPerStud = 60
		gui.Parent = board
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Theme.Riot.Fonts.Display
		text.TextScaled = true
		text.TextColor3 = Day.Ink
		text.Text = "SAT: I'M IN!"
		text.Parent = gui
		local back = gui:Clone()
		back.Face = Enum.NormalId.Back
		back.Parent = board
		for _, p in { post, board } do
			p.CanCollide = false
			p.CanQuery = false
		end
		rallySigns[id] = { post, board }
	end
	local function showRally(id: string, on: boolean)
		for _, p in rallySigns[id] do
			p.Transparency = if on then 0 else 1
			for _, gui in p:GetChildren() do
				if gui:IsA("SurfaceGui") then
					gui.Enabled = on
				end
			end
		end
	end

	local function tint(npc: Npc, grey: boolean, name: string)
		for p, real in realColors[npc.model] do
			if grey then
				local c = Story.drain({ real.R * 255, real.G * 255, real.B * 255 })
				p.Color = Color3.fromRGB(c[1], c[2], c[3])
			else
				p.Color = real
			end
		end
		npc.prompt.ObjectText = if grey then name .. " (greyed out)" else name
	end
	local player = game:GetService("Players").LocalPlayer
	local function updateGrey()
		local cleared = Story.decodeCleared(player:GetAttribute("BossesCleared"))
		for id, npc in npcs do
			tint(npc, Story.greyedOut(Worlds, id, cleared), Classmates[id].name)
		end
		local seen = Story.decodeSeen(player:GetAttribute("StorySeen"))
		local ranks: { [string]: number } = {}
		for id in sideNpcs do
			local points = player:GetAttribute("Bond_" .. id)
			ranks[id] = Bonds.rankFor(if type(points) == "number" then points else 0, Bonds.SLICE_MAX_RANK)
		end
		for id, npc in sideNpcs do
			tint(npc, Story.townGreyedOut(id, seen, ranks, cleared), SideBondDefs[id].name)
		end
		local rallied = Story.rallied(seen, ranks)
		for id in sideNpcs do
			showRally(id, table.find(rallied, id) ~= nil)
		end
	end
	player:GetAttributeChangedSignal("BossesCleared"):Connect(updateGrey)
	player:GetAttributeChangedSignal("StorySeen"):Connect(updateGrey)
	for id in sideNpcs do
		player:GetAttributeChangedSignal("Bond_" .. id):Connect(updateGrey)
	end
	updateGrey()

	local shownDay = -1
	calendarChanged.OnClientEvent:Connect(
		function(state: { day: number, block: string, wentToUndersideToday: boolean })
			if state.day ~= shownDay then
				shownDay = state.day
				for id, npc in npcs do
					place(npc, folder, Hangouts.spotFor(Classmates[id].hangouts, state.day))
				end
				for id, npc in sideNpcs do
					place(npc, folder, SideBonds.spotFor(SideBondDefs[id], state.day))
				end
			end
			local hangout = state.block == Hangouts.HANGOUT_BLOCK
			for _, npc in npcs do
				npc.prompt.ActionText = if hangout then "Hang out" else "Talk"
			end
			local free = SideBonds.isFreeTime(state.block, state.wentToUndersideToday == true)
			for _, npc in sideNpcs do
				npc.prompt.ActionText = if free then "Hang out" else "Talk"
			end
		end
	)

	-- CalendarHud already asks for the calendar once it's ready; ask again in case we missed it.
	local requestCalendar = remotes:WaitForChild("RequestCalendar") :: RemoteEvent
	requestCalendar:FireServer()
end

return NpcController
