--!strict
-- The 3D side of a fight. BattleHud drives it: open() builds the world's stage high above the map
-- (Logic/BattleStage, Data/BattleStages), puts the crew in front (your own avatar, classmates as figures)
-- and the enemies across from them (Data/EnemyLooks), and takes the camera. play() acts out each event:
-- lunges, hit shakes and flashes, element bursts, big damage numbers, knockdowns, KOs, the Rush.
-- Pass 2: each element hits with its own shape (Logic/ElementFx), enemies wind up before they attack,
-- every enemy has little idle moves (Data/EnemyIdles), and a skill calls up the user's Echo behind them.
-- Phones held sideways get their own camera so the HUD doesn't hide the enemies (Logic/BattleFrame).
-- Everything here is client only and only for show: the server already decided what happened.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local BattleStage = require(ReplicatedStorage.Shared.Logic.BattleStage)
local BattleStages = require(ReplicatedStorage.Shared.Data.BattleStages)
local EnemyLooks = require(ReplicatedStorage.Shared.Data.EnemyLooks)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local EnemyIdles = require(ReplicatedStorage.Shared.Data.EnemyIdles)
local EnemyIdle = require(ReplicatedStorage.Shared.Logic.EnemyIdle)
local ElementFx = require(ReplicatedStorage.Shared.Logic.ElementFx)
local PartMaker = require(ReplicatedStorage.Shared.PartMaker)
local Theme = require(script.Parent.Theme)

local BattleView = {}

export type FighterInfo = {
	id: string,
	side: string,
	look: string?, -- enemies: their Data/Enemies id
	down: boolean,
	hp: number,
	skills: { { id: string, element: string } }?,
}
export type EventInfo = {
	kind: string,
	actor: string?,
	target: string?,
	skill: string?,
	amount: number?,
	affinity: string?,
	knockdown: boolean?,
	crit: boolean?,
}

-- One moving piece of an enemy (Data/EnemyIdles): where it sits and what it turns around, both relative
-- to the enemy's pivot, so the idle pose is rebuilt from scratch every frame and never drifts.
type Idle = {
	part: BasePart,
	rest: CFrame,
	around: Vector3,
	move: EnemyIdle.Move,
	phase: number,
	seen: number, -- its normal transparency, for blinks
}

type Actor = {
	id: string,
	side: string,
	look: string?,
	model: Model,
	base: CFrame, -- where it stands
	top: number, -- height of its head above the floor, for numbers
	shift: Vector3Value, -- world-space move on top of base (lunges, hops)
	tilt: CFrameValue, -- local turn on top of base (knockdowns, shakes)
	phase: number, -- idle bob offset so they don't bob in step
	down: boolean,
	gone: boolean,
	skills: { [string]: string }, -- skill id -> element
	flash: Highlight,
	idles: { Idle },
}

local FONT = Enum.Font.LuckiestGuy
local INK = Theme.Riot.Day.Ink
local WEAK = Color3.fromRGB(255, 225, 77)
local WINDUP = 0.15 -- seconds an enemy leans back before it attacks
local DARK = Color3.fromRGB(14, 8, 24)
local HEAL = Color3.fromRGB(120, 240, 150)
local OUT = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BACK = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local folder: Folder? = nil
local actors: { [string]: Actor } = {}
local stepper: RBXScriptConnection? = nil
local world = 1

local function v3(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

local function camera(): Camera
	return workspace.CurrentCamera
end

local function moveCamera(shot: BattleStage.Shot, seconds: number)
	local cam = camera()
	cam.CameraType = Enum.CameraType.Scriptable
	local goal = CFrame.lookAt(v3(shot.from), v3(shot.at))
	if seconds <= 0 then
		cam.CFrame = goal
		cam.FieldOfView = shot.fov
		return
	end
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	TweenService:Create(cam, info, { CFrame = goal, FieldOfView = shot.fov }):Play()
end

-- The whole-fight camera for this screen (phones held sideways get their own, see Logic/BattleFrame).
local function wideShot(): BattleStage.Shot
	return BattleStage.wide(camera().ViewportSize.Y)
end

local function tween(instance: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local t = TweenService:Create(instance, info, goal)
	t:Play()
	return t
end

-- Builds a list of piece specs into one model whose pivot sits at `pivot`.
local function buildModel(name: string, specs: { any }, pivot: CFrame, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = name
	for _, spec in specs do
		spec.collide = false
		PartMaker.make(spec, model)
	end
	model.WorldPivot = pivot
	model.Parent = parent
	return model
end

-- Your own avatar, copied and frozen in place, feet on the stage floor, facing the enemies.
local function avatarCopy(player: Player, ground: Vector3, parent: Instance): Model?
	local character = player.Character
	if character == nil then
		return nil
	end
	local wasArchivable = character.Archivable
	character.Archivable = true
	local ok, copy = pcall(function()
		return character:Clone()
	end)
	character.Archivable = wasArchivable
	if not ok or copy == nil then
		return nil
	end
	local model = copy :: Model
	for _, d in model:GetDescendants() do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	model.Parent = parent
	-- Face -Z (Roblox characters look down -Z), then drop the feet onto the floor.
	model:PivotTo(CFrame.new(ground + Vector3.new(0, 3, 0)))
	local box, size = model:GetBoundingBox()
	local feet = box.Position.Y - size.Y / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, ground.Y - feet, 0))
	return model -- its pivot stays on the root part (hip height), which is fine for lunges and tilts
end

-- A blocky stand-in in a classmate's color (the same kind of figure as the hub NPCs).
local function figure(color: Color3): { any }
	local c = { math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255) }
	return {
		{ name = "Legs", pos = { 0, 0.8, 0 }, size = { 2, 1.6, 1 }, color = { 50, 50, 70 } },
		{ name = "Body", pos = { 0, 2.5, 0 }, size = { 2, 2, 1 }, color = c },
		{
			name = "Head",
			pos = { 0, 4.2, 0 },
			size = { 1.6, 1.6, 1.6 },
			color = { 240, 200, 160 },
			shape = "Ball",
		},
	}
end

local function addActor(info: FighterInfo, spot: BattleStage.Spot, parent: Instance)
	local ground = v3(spot.pos)
	local yawCf = CFrame.Angles(0, math.rad(spot.yaw), 0)
	local model: Model? = nil
	local top = 6
	local look = info.look
	if info.side == "enemy" and look and EnemyLooks[look] then
		local def = Enemies[look]
		local specs = BattleStage.place(EnemyLooks[look], spot.pos, spot.yaw, BattleStage.scaleOf(def))
		model = buildModel(info.id, specs, CFrame.new(ground) * yawCf, parent)
		local _, height = BattleStage.extent(EnemyLooks[look], BattleStage.scaleOf(def))
		top = height
	elseif info.side == "party" then
		local userId = tonumber(string.match(info.id, "^p(%d+)$") or "")
		local player = if userId then Players:GetPlayerByUserId(userId) else nil
		if player then
			model = avatarCopy(player, ground, parent)
		end
		if model == nil then
			local specs = BattleStage.place(figure(Theme.classmateColor(info.id)), spot.pos, spot.yaw)
			model = buildModel(info.id, specs, CFrame.new(ground) * yawCf, parent)
		end
		top = 6
	end
	if model == nil then
		return
	end
	local flash = Instance.new("Highlight")
	flash.FillColor = Color3.new(1, 1, 1)
	flash.FillTransparency = 1
	flash.OutlineColor = INK
	flash.OutlineTransparency = if info.side == "enemy" then 0.2 else 1
	flash.DepthMode = Enum.HighlightDepthMode.Occluded
	flash.Parent = model
	local skills = {}
	if look and Enemies[look] then
		for _, s in Enemies[look].skills do
			skills[s.id] = s.element
		end
	end
	for _, s in info.skills or {} do
		skills[s.id] = s.element
	end
	local idles: { Idle } = {}
	local moves = if info.side == "enemy" and look then EnemyIdles[look] else nil
	if moves then
		local pivot = model:GetPivot()
		local parts = {}
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(parts, d)
			end
		end
		for _, move in moves do
			local aroundPart = if move.around then model:FindFirstChild(move.around, true) else nil
			local count = 0
			for _, part in parts do
				if part.Name == move.part then
					count += 1
					local rest = pivot:ToObjectSpace(part.CFrame)
					table.insert(idles, {
						part = part,
						rest = rest,
						around = if aroundPart and aroundPart:IsA("BasePart")
							then pivot:PointToObjectSpace(aroundPart.Position)
							else rest.Position,
						move = move,
						phase = count * 0.37,
						seen = part.Transparency,
					})
				end
			end
		end
	end
	local shift = Instance.new("Vector3Value")
	shift.Parent = model
	local tilt = Instance.new("CFrameValue")
	tilt.Parent = model
	actors[info.id] = {
		id = info.id,
		side = info.side,
		look = look,
		model = model,
		base = model:GetPivot(),
		top = top,
		shift = shift,
		tilt = tilt,
		phase = math.random() * math.pi * 2,
		down = false,
		gone = false,
		skills = skills,
		flash = flash,
		idles = idles,
	}
end

local function centerOf(a: Actor): Vector3
	return a.base.Position + Vector3.new(0, a.top * 0.5, 0)
end

-- A big outlined number (or word) that pops up over someone and floats away.
local function floatText(a: Actor, text: string, color: Color3, size: number?, delay: number?)
	local root = folder
	if root == nil then
		return
	end
	task.delay(delay or 0, function()
		local anchor = Instance.new("Part")
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Position = a.base.Position + Vector3.new(math.random(-10, 10) / 10, a.top + 1, 0)
		anchor.Parent = root
		local board = Instance.new("BillboardGui")
		board.Size = UDim2.fromOffset(260, 90)
		board.AlwaysOnTop = true
		board.LightInfluence = 0
		board.Parent = anchor
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = FONT
		label.TextSize = size or 54
		label.TextColor3 = color
		label.TextStrokeColor3 = INK
		label.TextStrokeTransparency = 0
		label.Rotation = math.random(-8, 8)
		label.Text = text
		label.Parent = board
		local scale = Instance.new("UIScale")
		scale.Scale = 1.8
		scale.Parent = label
		tween(scale, BACK, { Scale = 1 })
		tween(anchor, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = anchor.Position + Vector3.new(0, 2.5, 0),
		})
		task.delay(0.6, function()
			tween(label, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 })
		end)
		task.delay(1, function()
			anchor:Destroy()
		end)
	end)
end

-- A glowing burst in an element's color where a hit lands, with shards flying out.
local function burst(at: Vector3, color: Color3, big: boolean)
	local root = folder
	if root == nil then
		return
	end
	local function piece(shape: Enum.PartType, size: number): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Shape = shape
		p.Size = Vector3.new(size, size, size)
		p.Position = at
		p.Parent = root
		return p
	end
	local ball = piece(Enum.PartType.Ball, 1)
	ball.Transparency = 0.15
	local made = { ball }
	local grow = if big then 9 else 6
	tween(ball, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(grow, grow, grow),
		Transparency = 1,
	})
	for i = 1, if big then 10 else 6 do
		local shard = piece(Enum.PartType.Block, 0.6)
		local a = (i / (if big then 10 else 6)) * math.pi * 2
		local out = Vector3.new(math.cos(a), math.sin(a) * 0.8 + 0.3, math.sin(a * 2) * 0.4)
			* (if big then 6 else 4)
		shard.CFrame = CFrame.new(at) * CFrame.Angles(a, a * 2, 0)
		table.insert(made, shard)
		tween(shard, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = at + out,
			Transparency = 1,
			Size = Vector3.new(0.2, 0.2, 0.2),
		})
	end
	task.delay(0.5, function()
		for _, p in made do
			p:Destroy()
		end
	end)
end

-- A hit in an element's own shape (Logic/ElementFx): flames, shards, a bolt, a swirl, rays or a void.
-- The effect's +Z points at the camera, so it reads the same from any side.
local function elementHit(at: Vector3, element: string, big: boolean)
	local root = folder
	if root == nil then
		return
	end
	local main = Theme.elementColor(element)
	local tones: { [string]: Color3 } =
		{ main = main, light = main:Lerp(Color3.new(1, 1, 1), 0.55), dark = DARK }
	local toCamera = camera().CFrame.Position - at
	toCamera = Vector3.new(toCamera.X, 0, toCamera.Z)
	if toCamera.Magnitude < 0.1 then
		toCamera = Vector3.new(0, 0, 1)
	end
	local frame = CFrame.lookAt(at, at - toCamera)
	for _, b in ElementFx.bits(element, big) do
		task.delay(b.delay, function()
			if folder ~= root then
				return
			end
			local part: BasePart
			if b.shape == "Wedge" then
				part = Instance.new("WedgePart")
			else
				local p = Instance.new("Part")
				p.Shape = if b.shape == "Ball"
					then Enum.PartType.Ball
					elseif b.shape == "Cylinder" then Enum.PartType.Cylinder
					else Enum.PartType.Block
				part = p
			end
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = tones[b.tone] or main
			part.Transparency = 0.1
			part.Size = Vector3.new(b.size[1], b.size[2], b.size[3])
			local rot = CFrame.fromEulerAnglesYXZ(math.rad(b.rot[1]), math.rad(b.rot[2]), math.rad(b.rot[3]))
			local function poseAt(i: number, share: number): CFrame
				local turn = CFrame.fromEulerAnglesYXZ(
					math.rad(b.turn[1] * share),
					math.rad(b.turn[2] * share),
					math.rad(b.turn[3] * share)
				)
				local o = b.path[i]
				return frame * CFrame.new(o[1], o[2], o[3]) * rot * turn
			end
			part.CFrame = poseAt(1, 0)
			part.Parent = root
			local steps = #b.path - 1
			local each = b.life / steps
			task.spawn(function()
				for i = 2, #b.path do
					tween(part, TweenInfo.new(each, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
						CFrame = poseAt(i, (i - 1) / steps),
					})
					task.wait(each)
				end
			end)
			tween(part, TweenInfo.new(b.life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = part.Size * b.grow,
				Transparency = 1,
			})
			task.delay(b.life + 0.05, function()
				part:Destroy()
			end)
		end)
	end
end

-- The user's Echo rises up behind them, glowing in the skill's element, then fades.
local function callEcho(a: Actor, element: string)
	local root = folder
	if root == nil or a.side ~= "party" then
		return
	end
	local color = Theme.elementColor(element)
	local model = Instance.new("Model")
	model.Name = "Echo"
	local feet = a.base.Position
	local rise = Vector3.new(0, -2.5, 0)
	for _, piece in ElementFx.echoFigure() do
		local p = Instance.new("Part")
		p.Name = piece.name
		p.Shape = if piece.shape == "Ball" then Enum.PartType.Ball else Enum.PartType.Block
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = if piece.name == "Eye" then Color3.new(1, 1, 1) else color
		p.Transparency = 1
		p.Size = Vector3.new(piece.size[1], piece.size[2], piece.size[3])
		local r = piece.rot or { 0, 0, 0 }
		local goal = CFrame.new(feet + Vector3.new(piece.pos[1], piece.pos[2], piece.pos[3]))
			* CFrame.fromEulerAnglesYXZ(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
		p.CFrame = goal + rise
		p.Parent = model
		tween(p, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			CFrame = goal,
			Transparency = if piece.name == "Eye" then 0.2 else 0.5,
		})
		task.delay(0.3, function()
			tween(p, TweenInfo.new(0.25), { Transparency = 1, CFrame = goal + Vector3.new(0, 1.5, 0) })
		end)
	end
	model.Parent = root
	task.delay(0.6, function()
		model:Destroy()
	end)
end

local function flash(a: Actor, color: Color3)
	a.flash.FillColor = color
	a.flash.FillTransparency = 0.1
	tween(a.flash, TweenInfo.new(0.3), { FillTransparency = 1 })
end

local function shake(a: Actor, strength: number)
	task.spawn(function()
		for i = 1, 4 do
			local side = if i % 2 == 0 then 1 else -1
			a.tilt.Value = CFrame.new(side * 0.25 * strength, 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * 4 * strength))
			task.wait(0.04)
		end
		a.tilt.Value = if a.down then CFrame.Angles(math.rad(-25), 0, 0) else CFrame.new()
	end)
end

-- Steps toward someone and back.
local function lunge(a: Actor, toward: Vector3?, distance: number)
	local dir = Vector3.new(0, 0, if a.side == "party" then -1 else 1)
	if toward then
		local d = toward - a.base.Position
		d = Vector3.new(d.X, 0, d.Z)
		if d.Magnitude > 0.1 then
			dir = d.Unit
		end
	end
	tween(a.shift, OUT, { Value = dir * distance + Vector3.new(0, 0.6, 0) })
	task.delay(0.2, function()
		tween(a.shift, BACK, { Value = Vector3.zero })
	end)
end

local function hop(a: Actor, height: number, delay: number?)
	task.delay(delay or 0, function()
		tween(a.shift, OUT, { Value = Vector3.new(0, height, 0) })
		task.delay(0.13, function()
			tween(a.shift, TweenInfo.new(0.18, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
				Value = Vector3.zero,
			})
		end)
	end)
end

local function setDown(a: Actor, down: boolean)
	if a.down == down or a.gone then
		return
	end
	a.down = down
	tween(
		a.tilt,
		BACK,
		{ Value = if down then CFrame.Angles(math.rad(-25), 0, math.rad(8)) else CFrame.new() }
	)
end

local function knockOut(a: Actor)
	if a.gone then
		return
	end
	a.gone = true
	if a.side == "enemy" then
		flash(a, Color3.new(1, 1, 1))
		tween(a.tilt, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Value = CFrame.Angles(math.rad(-80), 0, 0),
		})
		task.delay(0.25, function()
			for _, p in a.model:GetDescendants() do
				if p:IsA("BasePart") then
					tween(p, TweenInfo.new(0.3), { Transparency = 1 })
				end
			end
			a.flash.OutlineTransparency = 1
		end)
	else
		setDown(a, true)
	end
end

local function elementOf(a: Actor?, skill: string?): string
	if a and skill and a.skills[skill] then
		return a.skills[skill]
	end
	return "Physical"
end

-- True while a fight is on screen.
function BattleView.isOpen(): boolean
	return folder ~= nil
end

-- Builds the stage and everyone on it and takes the camera. Returns false if it couldn't (the battle
-- screen then keeps its plain backdrop).
function BattleView.open(fighters: { FighterInfo }, worldId: number): boolean
	BattleView.close()
	world = if BattleStages[worldId] then worldId else 1
	local ok, err = pcall(function()
		local root = Instance.new("Folder")
		root.Name = "BattleStage"
		root.Parent = workspace
		folder = root
		buildModel("Stage", BattleStage.place(BattleStages[world], BattleStage.ORIGIN, 0), CFrame.new(), root)
		local who: { BattleStage.Who } = {}
		for _, f in fighters do
			local def = if f.look then Enemies[f.look] else nil
			table.insert(who, { id = f.id, side = f.side, big = def ~= nil and def.boss == true })
		end
		local spots = BattleStage.layout(who)
		for _, f in fighters do
			local spot = spots[f.id]
			if spot then
				addActor(f, spot, root)
			end
		end
		for _, f in fighters do
			local a = actors[f.id]
			if a and f.down then
				setDown(a, true)
			end
			if a and f.hp <= 0 and f.side == "enemy" then
				a.gone = true
				a.model.Parent = nil
			end
		end
		stepper = RunService.RenderStepped:Connect(function()
			local t = os.clock()
			for _, a in actors do
				if a.model.Parent then
					local bob = if a.gone or a.down
						then CFrame.new()
						elseif a.side == "enemy" then CFrame.new(
							0,
							math.sin(t * 2.4 + a.phase) * 0.25,
							0
						)
						else CFrame.new(0, math.abs(math.sin(t * 3 + a.phase)) * 0.12, 0)
					local pivot = (a.base + a.shift.Value) * a.tilt.Value * bob
					a.model:PivotTo(pivot)
					for _, idle in a.idles do
						local pose = EnemyIdle.pose(idle.move, t, idle.phase)
						local ang = pose.angles
						local turn = CFrame.new(idle.around)
							* CFrame.Angles(math.rad(ang[1]), math.rad(ang[2]), math.rad(ang[3]))
							* CFrame.new(-idle.around)
						local o = pose.offset
						idle.part.CFrame = pivot * CFrame.new(o[1], o[2], o[3]) * turn * idle.rest
						if idle.move.kind == "blink" and not a.gone then
							idle.part.Transparency = if pose.hidden then 1 else idle.seen
						end
					end
				end
			end
		end)
		moveCamera(wideShot(), 0)
	end)
	if not ok then
		warn("[Afterbell] Battle stage didn't build:", err)
		BattleView.close()
		return false
	end
	return true
end

-- Acts out one event from the server. Fits inside BattlePace's time for it.
function BattleView.play(e: EventInfo)
	if folder == nil then
		return
	end
	local actor = if e.actor then actors[e.actor] else nil
	local target = if e.target then actors[e.target] else nil
	if e.kind == "hit" and target then
		local element = elementOf(actor, e.skill)
		-- Enemies lean back and glow before they strike, so you see it coming.
		local windup = if actor
				and actor.side == "enemy"
				and actor ~= target
				and not actor.down
			then WINDUP
			else 0
		if actor and actor ~= target then
			local from, to = actor.base.Position, target.base.Position
			moveCamera(BattleStage.focus({ from.X, from.Y, from.Z }, { to.X, to.Y, to.Z }), 0.2)
			if windup > 0 then
				actor.flash.FillColor = Theme.elementColor(element)
				tween(actor.flash, TweenInfo.new(windup), { FillTransparency = 0.45 })
				tween(actor.tilt, TweenInfo.new(windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = CFrame.Angles(math.rad(-14), 0, 0),
				})
				local who = actor
				task.delay(windup, function()
					tween(who.flash, TweenInfo.new(0.2), { FillTransparency = 1 })
					tween(who.tilt, BACK, { Value = CFrame.new() })
					lunge(who, to, 2.2)
				end)
			else
				lunge(actor, to, if actor.side == "party" then 3 else 2.2)
			end
			if actor.side == "party" and ElementFx.callsEcho(e.skill) then
				callEcho(actor, element)
			end
		end
		task.delay(0.12 + windup, function()
			elementHit(centerOf(target), element, e.affinity == "weak" or e.crit == true)
			if e.affinity == "null" then
				floatText(target, "BLOCKED", Color3.fromRGB(200, 200, 210), 40)
			else
				flash(target, if e.affinity == "weak" then WEAK else Color3.new(1, 1, 1))
				shake(target, if e.affinity == "weak" or e.crit then 1.6 else 1)
				floatText(
					target,
					tostring(e.amount or 0),
					if e.affinity == "weak" then WEAK else Color3.new(1, 1, 1)
				)
				if e.affinity == "weak" then
					floatText(target, "WEAK!", WEAK, 44, 0.12)
				elseif e.affinity == "resist" then
					floatText(target, "resist", Color3.fromRGB(180, 180, 190), 34, 0.12)
				end
				if e.crit then
					floatText(target, "CRIT!", Color3.fromRGB(255, 95, 210), 44, 0.18)
				end
			end
			if e.knockdown then
				setDown(target, true)
			end
		end)
	elseif e.kind == "defeated" and target then
		knockOut(target)
	elseif e.kind == "getUp" and target then
		setDown(target, false)
		hop(target, 1.2)
	elseif (e.kind == "heal" or e.kind == "item" or e.kind == "refill" or e.kind == "rewind") and target then
		burst(centerOf(target), HEAL, false)
		if e.kind == "heal" and actor and ElementFx.callsEcho(e.skill) then
			callEcho(actor, elementOf(actor, e.skill))
		end
		if e.amount and e.amount > 0 then
			floatText(target, "+" .. tostring(e.amount), HEAL)
		end
		if e.kind == "rewind" then
			setDown(target, false)
		end
	elseif e.kind == "guard" and actor then
		flash(actor, Color3.fromRGB(79, 240, 255))
	elseif e.kind == "oneMore" and actor then
		hop(actor, 1.6)
		floatText(actor, "1 MORE!", Theme.world(world).main, 46)
	elseif e.kind == "rush" then
		moveCamera(wideShot(), 0.15)
		local i = 0
		for _, a in actors do
			if a.side == "party" and not a.down then
				i += 1
				task.delay(i * 0.12, function()
					lunge(a, nil, 7)
				end)
			end
		end
		for _, a in actors do
			if a.side == "enemy" and not a.gone then
				task.delay(0.6, function()
					burst(centerOf(a), Theme.world(world).main, true)
					shake(a, 2)
					flash(a, Color3.new(1, 1, 1))
				end)
			end
		end
	end
end

-- After the events: line everyone up with the true state and swing back to the wide camera.
function BattleView.settle(fighters: { FighterInfo })
	if folder == nil then
		return
	end
	for _, f in fighters do
		local a = actors[f.id]
		if a then
			if f.side == "enemy" and f.hp <= 0 then
				knockOut(a)
			elseif not a.gone then
				setDown(a, f.down)
			end
		end
	end
	moveCamera(wideShot(), 0.35)
end

-- Won: the crew jumps for joy. Lost: they slump.
function BattleView.finish(won: boolean)
	for _, a in actors do
		if a.side == "party" and not a.gone then
			if won then
				hop(a, 2.2, math.random() * 0.2)
				hop(a, 2.2, 0.5 + math.random() * 0.2)
			else
				setDown(a, true)
			end
		end
	end
end

-- Tears the stage down and gives the camera back.
function BattleView.close()
	if stepper then
		stepper:Disconnect()
		stepper = nil
	end
	actors = {}
	if folder then
		folder:Destroy()
		folder = nil
		local cam = camera()
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = 70
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			cam.CameraSubject = humanoid
		end
	end
end

return BattleView
