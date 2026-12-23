--!strict
-- The opening cinematic (Data/Intro, Logic/Intro, docs/STORY.md). Plays once for a brand new player
-- (still has to pick an Echo), before the Echo pick and the how-to-play cards (IntroGate holds them).
-- Skippable. Letterbox bars, camera glides over the hub, big text, its own music and sounds, and three
-- drawn screens at the end (falling into the Underside, the Hollow, the four lights).
-- After the pick, the Echo bursts out: a white flash and a big sound, then Juno's scene (StoryService).
-- Everything here is local to this player. Placeholder styling: colors and fonts come from Theme.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Intro = require(ReplicatedStorage.Shared.Logic.Intro)
local IntroData = require(ReplicatedStorage.Shared.Data.Intro)
local Theme = require(script.Parent.Parent.Theme)
local IntroGate = require(script.Parent.Parent.IntroGate)
local SoundController = require(script.Parent.SoundController)

local IntroController = {}

local BAR = 0.11 -- letterbox bar height (share of the screen)
local WAIT_FOR_SAVE = 20 -- seconds to wait for NeedsEcho before giving up on the intro
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(0, 0, 0)
local GREY = Color3.fromRGB(150, 152, 158)
local SLAM_ROT = -3

-- Where the player's own figure stands in two shots (the rest of the time it's hidden).
local WALK_FROM = Vector3.new(100, 3, 0) -- frontDoor: walks up to the school's front door
local WALK_TO = Vector3.new(87, 3, 0)
local DESK_SPOT = Vector3.new(-8, 3, -44) -- classroom: alone at the front, by the board

local function v3(p: { number }): Vector3
	return Vector3.new(p[1], p[2], p[3])
end

local function tween(obj: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?)
	local t = TweenService:Create(
		obj,
		TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		goal
	)
	t:Play()
	return t
end

local function frame(
	parent: Instance,
	name: string,
	color: Color3,
	size: UDim2,
	pos: UDim2?,
	anchor: Vector2?
): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Size = size
	f.Position = pos or UDim2.new()
	f.AnchorPoint = anchor or Vector2.zero
	f.Parent = parent
	return f
end

local function label(parent: Instance, text: string, font: Enum.Font, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = font
	l.TextColor3 = color
	l.TextScaled = true
	l.TextStrokeColor3 = BLACK
	l.TextStrokeTransparency = 0.2
	l.Parent = parent
	return l
end

local function circle(parent: Instance, name: string, color: Color3, size: number, pos: UDim2): Frame
	local f = frame(parent, name, color, UDim2.fromOffset(size, size), pos, Vector2.new(0.5, 0.5))
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	return f
end

-- Hides or shows the player's own figure on this screen only.
local function setFigureVisible(character: Model?, visible: boolean)
	if character == nil then
		return
	end
	for _, d in character:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

local function placeFigure(character: Model?, at: Vector3, facing: Vector3)
	if character == nil or character.PrimaryPart == nil then
		return
	end
	character:PivotTo(CFrame.lookAt(at, Vector3.new(facing.X, at.Y, facing.Z)))
end

local function play(player: Player)
	local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
	local camera = workspace.CurrentCamera
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil

	-- Everything else steps aside: other screens, Roblox's own menus, the controls.
	local hidden: { [ScreenGui]: boolean } = {}
	local function hide(g: Instance)
		if g:IsA("ScreenGui") and g.Name ~= "IntroHud" and hidden[g] == nil then
			hidden[g] = g.Enabled
			g.Enabled = false
		end
	end
	for _, g in playerGui:GetChildren() do
		hide(g)
	end
	local guiAdded = playerGui.ChildAdded:Connect(hide)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	local controls: any = nil
	pcall(function()
		local module = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5) :: any)
		controls = module:GetControls()
		controls:Disable()
	end)
	local oldClock = Lighting.ClockTime
	local oldBrightness = Lighting.Brightness
	camera.CameraType = Enum.CameraType.Scriptable
	setFigureVisible(character, false)

	-- The screen.
	local gui = Instance.new("ScreenGui")
	gui.Name = "IntroHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 40
	gui.Parent = playerGui

	local black = frame(gui, "Black", BLACK, UDim2.fromScale(1, 1))
	black.ZIndex = 1
	local drawn = frame(gui, "Drawn", BLACK, UDim2.fromScale(1, 1)) -- the drawn screens live in here
	drawn.ZIndex = 2
	drawn.Visible = false
	drawn.ClipsDescendants = true
	local textLayer = frame(gui, "Text", BLACK, UDim2.fromScale(1, 1))
	textLayer.BackgroundTransparency = 1
	textLayer.ZIndex = 5
	local flash = frame(gui, "Flash", WHITE, UDim2.fromScale(1, 1))
	flash.BackgroundTransparency = 1
	flash.ZIndex = 8
	local topBar = frame(gui, "TopBar", BLACK, UDim2.fromScale(1, 0))
	topBar.ZIndex = 9
	local bottomBar =
		frame(gui, "BottomBar", BLACK, UDim2.fromScale(1, 0), UDim2.fromScale(0, 1), Vector2.new(0, 1))
	bottomBar.ZIndex = 9
	tween(topBar, 0.8, { Size = UDim2.fromScale(1, BAR) })
	tween(bottomBar, 0.8, { Size = UDim2.fromScale(1, BAR) })

	local skipped = false
	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.Text = "SKIP  >>"
	skip.Font = Theme.Fonts.Title
	skip.TextSize = 20
	skip.TextColor3 = Theme.Colors.Paper
	skip.BackgroundColor3 = Theme.Colors.Button
	skip.BackgroundTransparency = 0.3
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -16, 1, -12)
	skip.Size = UDim2.fromOffset(150, 56)
	skip.ZIndex = 10
	skip.Parent = gui
	Theme.corner(skip, Theme.Radius.Medium)
	skip.Activated:Connect(function()
		skipped = true
	end)

	-- Words on screen. Slams and cards stack down the middle; a caption replaces the last one.
	local stack: { GuiObject } = {}
	local caption: GuiObject? = nil
	local function clearText()
		for _, g in stack do
			g:Destroy()
		end
		table.clear(stack)
		if caption then
			caption:Destroy()
			caption = nil
		end
	end
	local function showText(text: string, style: string)
		if style == "caption" then
			if caption then
				caption:Destroy()
			end
			local tag = frame(textLayer, "Caption", Theme.Colors.Night, UDim2.fromScale(0.62, 0.09))
			tag.AnchorPoint = Vector2.new(0, 1)
			tag.Position = UDim2.new(-0.7, 0, 1 - BAR - 0.03, 0)
			tag.Rotation = -2
			tag.ZIndex = 6
			local l = label(tag, text, Theme.Fonts.Bold, WHITE)
			l.Size = UDim2.fromScale(0.92, 0.8)
			l.Position = UDim2.fromScale(0.04, 0.1)
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.ZIndex = 7
			tween(tag, 0.35, { Position = UDim2.new(0.04, 0, 1 - BAR - 0.03, 0) }, Enum.EasingStyle.Back)
			caption = tag
			return
		end
		local big = style == "title"
		local heights = { slam = 0.13, card = 0.08, title = 0.24 }
		local h = heights[style] or 0.1
		local y = if big then 0.5 else 0.36 + #stack * (h + 0.03)
		local l = label(
			textLayer,
			text,
			if style == "card" then Theme.Fonts.Bold else Theme.Fonts.Title,
			if style == "title" then Theme.Colors.Talk else WHITE
		)
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, y)
		l.Size = UDim2.fromScale(0.9, h)
		l.ZIndex = 6
		l.TextStrokeTransparency = if style == "card" then 0.5 else 0
		if style == "slam" or style == "title" then
			l.Rotation = SLAM_ROT
			local scale = Instance.new("UIScale")
			scale.Scale = 1.6
			scale.Parent = l
			tween(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
			-- A little white pop behind a slam.
			flash.BackgroundTransparency = 0.75
			tween(flash, 0.25, { BackgroundTransparency = 1 })
		else
			l.TextTransparency = 1
			l.TextStrokeTransparency = 1
			tween(l, 0.6, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
		end
		table.insert(stack, l)
	end

	-- The drawn screens.
	local screenToken = 0
	local function clearDrawn()
		screenToken += 1
		for _, c in drawn:GetChildren() do
			c:Destroy()
		end
		drawn.Visible = false
	end

	local function drawUnderside(shot: any)
		local mine = screenToken
		drawn.Visible = true
		drawn.BackgroundColor3 = Color3.fromRGB(20, 6, 40)
		local glow = Instance.new("UIGradient")
		glow.Color = ColorSequence.new(Color3.fromRGB(150, 70, 230), Color3.fromRGB(10, 2, 20))
		glow.Rotation = 90
		glow.Parent = drawn
		-- Ripples spreading out, like the floor turned to water.
		for i = 0, 3 do
			task.delay(i * 0.35, function()
				if mine ~= screenToken then
					return
				end
				local ring = circle(drawn, "Ripple", BLACK, 20, UDim2.fromScale(0.5, 0.55))
				ring.BackgroundTransparency = 1
				local stroke = Instance.new("UIStroke")
				stroke.Color = Color3.fromRGB(255, 140, 230)
				stroke.Thickness = 4
				stroke.Parent = ring
				tween(ring, 2.2, { Size = UDim2.fromOffset(1400, 1400) })
				tween(stroke, 2.2, { Transparency = 1 })
			end)
		end
		-- Buried words drifting up past you as you fall.
		local words = shot.words or {}
		for i, word in words do
			task.delay(0.8 + i * 0.55, function()
				if mine ~= screenToken then
					return
				end
				local x = 0.12 + ((i * 37) % 76) / 100
				local l = label(drawn, word, Theme.Fonts.Bold, Color3.fromRGB(230, 200, 255))
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.Position = UDim2.fromScale(x, 1.05)
				l.Size = UDim2.fromScale(0.34, 0.06)
				l.Rotation = (i % 2 == 0) and 4 or -5
				l.TextTransparency = 0.15
				l.TextStrokeTransparency = 0.6
				tween(
					l,
					4.5,
					{ Position = UDim2.fromScale(x, -0.1), TextTransparency = 0.7 },
					Enum.EasingStyle.Linear
				)
			end)
		end
	end

	local function drawHollow()
		local mine = screenToken
		drawn.Visible = true
		drawn.BackgroundColor3 = Color3.fromRGB(14, 4, 26)
		-- A huge shadow with a jukebox for a head rises up.
		local body = frame(
			drawn,
			"Body",
			Color3.fromRGB(6, 2, 12),
			UDim2.fromScale(0.5, 0.8),
			UDim2.fromScale(0.5, 1.6)
		)
		body.AnchorPoint = Vector2.new(0.5, 0)
		Theme.corner(body, 60)
		local head = frame(
			body,
			"Jukebox",
			Color3.fromRGB(40, 16, 60),
			UDim2.fromScale(0.56, 0.42),
			UDim2.fromScale(0.5, -0.3)
		)
		head.AnchorPoint = Vector2.new(0.5, 0)
		Theme.corner(head, 40)
		local trim = Instance.new("UIStroke")
		trim.Color = Color3.fromRGB(255, 90, 200)
		trim.Thickness = 5
		trim.Parent = head
		local eyes: { Frame } = {}
		for _, x in { 0.3, 0.7 } do
			local eye = circle(head, "Speaker", Color3.fromRGB(255, 90, 200), 64, UDim2.fromScale(x, 0.55))
			eye.BackgroundTransparency = 0.6
			table.insert(eyes, eye)
		end
		tween(body, 2.4, { Position = UDim2.fromScale(0.5, 0.42) }, Enum.EasingStyle.Sine)
		task.delay(2.4, function()
			for _, eye in eyes do
				if mine == screenToken then
					tween(eye, 0.3, { BackgroundTransparency = 0 })
				end
			end
		end)
		-- Grey hands reach in from the dark (the Collectors).
		for i = 1, 6 do
			task.delay(1.6 + i * 0.4, function()
				if mine ~= screenToken then
					return
				end
				local left = i % 2 == 1
				local y = 0.25 + (i * 0.11) % 0.55
				local arm = frame(
					drawn,
					"Hand",
					GREY,
					UDim2.fromScale(0.3, 0.05),
					UDim2.fromScale(if left then -0.32 else 1.32, y)
				)
				arm.AnchorPoint = Vector2.new(if left then 0 else 1, 0.5)
				arm.Rotation = if left then 8 else -8
				Theme.corner(arm, 16)
				tween(
					arm,
					1.4,
					{ Position = UDim2.fromScale(if left then -0.12 else 1.12, y) },
					Enum.EasingStyle.Sine
				)
			end)
		end
		-- The ground shakes.
		task.spawn(function()
			while mine == screenToken do
				drawn.Position = UDim2.fromOffset(math.random(-4, 4), math.random(-3, 3))
				task.wait(0.05)
			end
			drawn.Position = UDim2.new()
		end)
	end

	local function drawSpark()
		local mine = screenToken
		drawn.Visible = true
		drawn.BackgroundColor3 = BLACK
		-- Four small lights circle you, one for each Echo that could wake up.
		local colors = {
			Theme.elementColor("Gale"),
			Theme.elementColor("Void"),
			Theme.elementColor("Blaze"),
			Theme.elementColor("Frost"),
		}
		local lights: { Frame } = {}
		for i, c in colors do
			local l = circle(drawn, "Light" .. i, c, 22, UDim2.fromScale(0.5, 0.5))
			local glow = Instance.new("UIStroke")
			glow.Color = c
			glow.Thickness = 6
			glow.Transparency = 0.5
			glow.Parent = l
			table.insert(lights, l)
		end
		local started = os.clock()
		task.spawn(function()
			while mine == screenToken do
				local t = os.clock() - started
				local r = 0.3 - math.min(t, 6) * 0.025
				for i, l in lights do
					local a = t * 1.6 + (i - 1) * math.pi / 2
					l.Position = UDim2.fromScale(0.5 + math.cos(a) * r * 0.6, 0.5 + math.sin(a) * r)
				end
				RunService.RenderStepped:Wait()
			end
		end)
	end

	-- Runs one shot to its end (or until skipped).
	local function runShot(shot: any)
		clearText()
		clearDrawn()
		black.BackgroundTransparency = if shot.black then 0 else 1
		if shot.music then
			player:SetAttribute("IntroMusic", shot.music)
		end
		if shot.evening then
			Lighting.ClockTime = 17.7
			Lighting.Brightness = math.min(oldBrightness, 1.4)
		else
			Lighting.ClockTime = oldClock
			Lighting.Brightness = oldBrightness
		end
		-- The player's own figure: walking up to school, then alone in the classroom.
		if shot.id == "frontDoor" then
			placeFigure(character, WALK_FROM, WALK_TO)
			setFigureVisible(character, true)
			if humanoid then
				humanoid.WalkSpeed = 8
				humanoid:MoveTo(WALK_TO)
			end
		elseif shot.id == "classroom" then
			placeFigure(character, DESK_SPOT, DESK_SPOT + Vector3.new(0, 0, -10))
			setFigureVisible(character, true)
		else
			setFigureVisible(character, false)
		end
		if shot.screen == "underside" then
			drawUnderside(shot)
		elseif shot.screen == "hollow" then
			drawHollow()
		elseif shot.screen == "spark" then
			drawSpark()
		end
		-- Timed cues.
		local cues = table.clone(shot.cues or {})
		table.sort(cues, function(a, b)
			return a.at < b.at
		end)
		local start = os.clock()
		local nextCue = 1
		local flickerUntil = 0
		while not skipped do
			local t = os.clock() - start
			if t >= shot.duration then
				break
			end
			while nextCue <= #cues and cues[nextCue].at <= t do
				local cue = cues[nextCue]
				if cue.sound then
					SoundController.play(cue.sound)
					if shot.flicker and cue.sound == "bell_after" then
						flickerUntil = t + 1.6
					end
				end
				if cue.text then
					showText(cue.text, cue.style or "card")
				end
				nextCue += 1
			end
			if shot.camera then
				local from, at = Intro.cameraAt(shot.camera, t / shot.duration)
				camera.CFrame = CFrame.lookAt(v3(from), v3(at))
				camera.FieldOfView = shot.camera.fov or 70
			end
			-- The lights stutter when the Afterbell rings.
			if t < flickerUntil then
				black.BackgroundTransparency = if math.random() < 0.35 then 0.15 else 1
			elseif shot.flicker and not shot.black then
				black.BackgroundTransparency = 1
			end
			RunService.RenderStepped:Wait()
		end
	end

	for _, shot in IntroData do
		if skipped then
			break
		end
		runShot(shot)
	end

	-- Wrap up: fade to black, put everything back, then the Echo pick.
	black.BackgroundTransparency = 1
	tween(black, 0.4, { BackgroundTransparency = 0 })
	task.wait(0.45)
	clearText()
	clearDrawn()
	player:SetAttribute("IntroMusic", nil)
	Lighting.ClockTime = oldClock
	Lighting.Brightness = oldBrightness
	if humanoid then
		humanoid.WalkSpeed = 16
	end
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn and character then
		placeFigure(character, spawn.Position + Vector3.new(0, 4, 0), spawn.Position + Vector3.new(10, 4, 0))
	end
	setFigureVisible(character, true)
	camera.CameraType = Enum.CameraType.Custom
	if humanoid then
		camera.CameraSubject = humanoid
	end
	guiAdded:Disconnect()
	for g, was in hidden do
		if g.Parent then
			g.Enabled = was
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
	if controls then
		pcall(function()
			controls:Enable()
		end)
	end
	gui:Destroy()
	IntroGate.finish()
end

-- After the pick: your Echo bursts out. A white flash and a big hit.
local function burst(player: Player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "EchoBurst"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 45
	gui.Parent = player:WaitForChild("PlayerGui")
	local white = frame(gui, "Flash", WHITE, UDim2.fromScale(1, 1))
	local l = label(gui, "YOUR ECHO IS AWAKE.", Theme.Fonts.Title, Theme.Colors.Ink)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Size = UDim2.fromScale(0.9, 0.12)
	l.Rotation = SLAM_ROT
	l.TextStrokeTransparency = 1
	SoundController.play("echo_burst")
	task.wait(1.1)
	tween(white, 1.2, { BackgroundTransparency = 1 })
	tween(l, 0.8, { TextTransparency = 1 })
	task.wait(1.3)
	gui:Destroy()
end

function IntroController.start()
	local player = Players.LocalPlayer
	local waited = 0
	while player:GetAttribute("NeedsEcho") == nil and waited < WAIT_FOR_SAVE do
		waited += task.wait(0.25)
	end
	if not Intro.shouldPlay(player:GetAttribute("NeedsEcho")) then
		IntroGate.finish()
		return
	end
	-- The pick screen comes after the intro; when it's made, the Echo bursts out.
	player:GetAttributeChangedSignal("NeedsEcho"):Connect(function()
		if player:GetAttribute("NeedsEcho") == false then
			task.spawn(burst, player)
		end
	end)
	if player.Character == nil then
		player.CharacterAdded:Wait()
	end
	task.wait(0.5) -- let the hub and the other screens finish loading
	local ok, err = pcall(play, player)
	if not ok then
		warn("[IntroController] The intro stopped early:", err)
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom
		player:SetAttribute("IntroMusic", nil)
		IntroGate.finish()
	end
end

return IntroController
