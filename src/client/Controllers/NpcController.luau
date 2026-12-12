--!strict
-- Draws classmates for this player only. Everyone has their own calendar, so Juno might be at the
-- arcade for you and on the roof for a friend on a different day. Each classmate stands at the
-- hangout spot for your day. The prompt says "Hang out" in After school and "Talk" otherwise.
-- Tapping asks the server (HangoutService), which checks you're really there.
-- Placeholder block figures. Isaac owns the final look.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hangouts = require(ReplicatedStorage.Shared.Logic.Hangouts)
local HangoutData = require(ReplicatedStorage.Shared.Data.Hangouts)
local Classmates = require(ReplicatedStorage.Shared.Data.Classmates)
local HubSpots = require(ReplicatedStorage.Shared.HubSpots)

local NpcController = {}

local COLORS = {
	Juno = Color3.fromRGB(255, 200, 90),
	Theo = Color3.fromRGB(110, 200, 160),
} :: { [string]: Color3 }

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

-- Builds a figure at the origin. place() moves it to a spot.
local function build(id: string, folder: Instance, talkTo: RemoteEvent): Npc
	local mate = Classmates[id]
	local model = Instance.new("Model")
	model.Name = id
	local color = COLORS[id] or Color3.fromRGB(200, 200, 220)
	local body = part(model, "Body", Vector3.new(2, 3, 1), CFrame.new(0, 2.5, 0), color)
	part(model, "Legs", Vector3.new(2, 1.6, 1), CFrame.new(0, 0.8, 0), Color3.fromRGB(60, 60, 80))
	part(
		model,
		"Head",
		Vector3.new(1.6, 1.6, 1.6),
		CFrame.new(0, 4.8, 0),
		Color3.fromRGB(240, 220, 200),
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
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.3
	label.Text = mate.name
	label.Parent = tag

	-- ProximityPrompt shows a big tap button on phones.
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = mate.name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	prompt.Triggered:Connect(function()
		talkTo:FireServer(id)
	end)

	model.Parent = folder
	return { model = model, prompt = prompt }
end

-- Moves a classmate to today's spot, a little off the spot sign, facing the middle of the map.
local function place(npc: Npc, id: string, day: number)
	local mate = Classmates[id]
	local spotId = HubSpots.idFor(Hangouts.spotFor(mate.hangouts, day))
	local floor = if spotId then HubSpots.position(spotId) else nil
	if floor == nil then
		warn("[NpcController] No spot for", id, "on day", day)
		return
	end
	local base = CFrame.lookAt(floor + Vector3.new(0, 0, -3), Vector3.new(0, floor.Y, 0))
	npc.model:PivotTo(base)
end

function NpcController.start()
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local calendarChanged = remotes:WaitForChild("CalendarChanged") :: RemoteEvent
	local talkTo = remotes:WaitForChild("TalkTo") :: RemoteEvent

	local folder = Instance.new("Folder")
	folder.Name = "Classmates"
	folder.Parent = workspace

	local npcs: { [string]: Npc } = {}
	for id in HangoutData do
		npcs[id] = build(id, folder, talkTo)
	end

	local shownDay = -1
	calendarChanged.OnClientEvent:Connect(function(state: { day: number, block: string })
		if state.day ~= shownDay then
			shownDay = state.day
			for id, npc in npcs do
				place(npc, id, state.day)
			end
		end
		local hangout = state.block == Hangouts.HANGOUT_BLOCK
		for _, npc in npcs do
			npc.prompt.ActionText = if hangout then "Hang out" else "Talk"
		end
	end)

	-- CalendarHud already asks for the calendar once it's ready; ask again in case we missed it.
	local requestCalendar = remotes:WaitForChild("RequestCalendar") :: RemoteEvent
	requestCalendar:FireServer()
end

return NpcController
