--!strict
-- One place for the UI look: colors, fonts, corner sizes. Every HUD reads from here.
-- Placeholder values. Isaac owns the final look, so change these freely and everything follows.

local Theme = {}

Theme.Colors = {
	Ink = Color3.fromRGB(20, 20, 28), -- dark panels and dark text
	Paper = Color3.fromRGB(250, 246, 238), -- light panels and light text
	Button = Color3.fromRGB(45, 45, 60), -- plain choice buttons
	Dim = Color3.fromRGB(90, 90, 110), -- empty pips and bar tracks
	Muted = Color3.fromRGB(120, 120, 140), -- hint text

	Day = Color3.fromRGB(64, 120, 255), -- the Next button
	Night = Color3.fromRGB(150, 70, 230), -- the Underside button
	Talk = Color3.fromRGB(255, 200, 90), -- dialogue name tag and gain notes
	Quiz = Color3.fromRGB(70, 170, 255), -- quiz tag
	Right = Color3.fromRGB(60, 190, 110),
	Wrong = Color3.fromRGB(230, 80, 80),

	Stats = {
		Nerve = Color3.fromRGB(255, 120, 70),
		Heart = Color3.fromRGB(255, 95, 150),
		Style = Color3.fromRGB(170, 110, 255),
		Smarts = Color3.fromRGB(70, 170, 255),
	} :: { [string]: Color3 },

	-- Element colors (Echo pick cards, battle skill buttons).
	Elements = {
		Blaze = Color3.fromRGB(255, 110, 60),
		Frost = Color3.fromRGB(110, 200, 255),
		Volt = Color3.fromRGB(255, 220, 60),
		Gale = Color3.fromRGB(110, 230, 150),
		Radiant = Color3.fromRGB(255, 240, 170),
		Void = Color3.fromRGB(160, 100, 220),
		Physical = Color3.fromRGB(200, 200, 210),
	} :: { [string]: Color3 },

	-- Classmate signature colors (placeholder NPC bodies and their Bond rows).
	Classmates = {
		Juno = Color3.fromRGB(255, 200, 90),
		Theo = Color3.fromRGB(110, 200, 160),
		Priya = Color3.fromRGB(120, 150, 255),
	} :: { [string]: Color3 },
	ClassmateFallback = Color3.fromRGB(200, 200, 220),

	NpcLegs = Color3.fromRGB(60, 60, 80),
	NpcSkin = Color3.fromRGB(240, 220, 200),
	NpcName = Color3.fromRGB(255, 255, 255),
}

Theme.Fonts = {
	Title = Enum.Font.GothamBlack,
	Bold = Enum.Font.GothamBold,
	Body = Enum.Font.GothamMedium,
}

Theme.Radius = {
	Small = 8,
	Medium = 12,
	Large = 14,
}

-- Rounds a UI element's corners.
function Theme.corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function Theme.elementColor(element: string): Color3
	return Theme.Colors.Elements[element] or Theme.Colors.Elements.Physical
end

function Theme.classmateColor(id: string): Color3
	return Theme.Colors.Classmates[id] or Theme.Colors.ClassmateFallback
end

-- Notebook Riot (the UI direction, 2026-12-23; DESIGN.md "UI direction", mockup linked there).
-- Day: a doodled student notebook. Cream paper, thick ink outlines, riso pink, teal, highlighter yellow,
-- tilted stickers with hard offset shadows. Night (the Underside): the same notebook under blacklight,
-- black paper and glowing neon lines. Isaac can veto or retune any of it here.
Theme.Riot = {
	Day = {
		Paper = Color3.fromRGB(255, 246, 228),
		Ink = Color3.fromRGB(27, 21, 48),
		Pink = Color3.fromRGB(255, 79, 154),
		Teal = Color3.fromRGB(18, 181, 176),
		Highlighter = Color3.fromRGB(255, 225, 77),
		Rule = Color3.fromRGB(185, 214, 234), -- notebook lines
		Margin = Color3.fromRGB(255, 143, 184), -- the red margin line
		Stillwater = Color3.fromRGB(169, 174, 184), -- the villain's flat grey
	},
	Night = {
		Page = Color3.fromRGB(20, 12, 36),
		Rule = Color3.fromRGB(34, 22, 58),
		Text = Color3.fromRGB(244, 236, 255),
		Pink = Color3.fromRGB(255, 95, 210),
		Cyan = Color3.fromRGB(79, 240, 255),
		Lime = Color3.fromRGB(200, 255, 77),
	},
	Fonts = {
		Display = Enum.Font.LuckiestGuy, -- titles, big buttons, slams. Always caps
		Hand = Enum.Font.PermanentMarker, -- hand notes: places, gains, hints, timers
		Body = Enum.Font.FredokaOne, -- dialogue, options, menus
	},
	Outline = 3, -- px, ink outline on every sticker
	Shadow = 5, -- px, hard offset shadow (4 to 7; the main button gets 7)
	Tilts = { -2.5, 1.5, -1, 2, -1.5, 1 }, -- degrees; neighbors never share one
	PopScale = 1.3, -- sticker pop: scale from this to 1 with a little overshoot
	PopTime = 0.2,
}

-- v2 (Isaac: "V2 is looking much better", 2026-12-23): steep slants, giant type, misprint shadows, motion.
Theme.Riot.SafeTop = 58 -- Roblox's own buttons live in the top strip: keep it clear
Theme.Riot.MinText = 16 -- nothing smaller on a phone
Theme.Riot.Slant = 7 -- degrees for the big banners (calendar, YOUR MOVE, CLEARED!)

-- At night the UI takes each Underside world's colors (v2 Battle board, "world" tweak).
-- bg/stripe = the page, text = light text, main = the big accent, second and third = the other accents.
Theme.Riot.Worlds = {
	[1] = { -- The After-Party
		bg = Color3.fromRGB(20, 12, 36),
		stripe = Color3.fromRGB(28, 18, 51),
		text = Color3.fromRGB(244, 236, 255),
		main = Color3.fromRGB(255, 95, 210),
		second = Color3.fromRGB(79, 240, 255),
		third = Color3.fromRGB(200, 255, 77),
	},
	[2] = { -- The Endless Exam
		bg = Color3.fromRGB(11, 26, 20),
		stripe = Color3.fromRGB(18, 38, 29),
		text = Color3.fromRGB(242, 245, 232),
		main = Color3.fromRGB(107, 227, 160),
		second = Color3.fromRGB(255, 211, 77),
		third = Color3.fromRGB(255, 246, 168),
	},
	[3] = { -- The Big Stage
		bg = Color3.fromRGB(26, 7, 12),
		stripe = Color3.fromRGB(38, 16, 26),
		text = Color3.fromRGB(255, 243, 214),
		main = Color3.fromRGB(255, 77, 94),
		second = Color3.fromRGB(255, 194, 77),
		third = Color3.fromRGB(255, 243, 214),
	},
	[4] = { -- The Dark Arcade
		bg = Color3.fromRGB(10, 12, 30),
		stripe = Color3.fromRGB(18, 22, 46),
		text = Color3.fromRGB(236, 242, 255),
		main = Color3.fromRGB(255, 160, 50),
		second = Color3.fromRGB(90, 190, 255),
		third = Color3.fromRGB(160, 255, 120),
	},
	[5] = { -- The Library Archive
		bg = Color3.fromRGB(26, 12, 18),
		stripe = Color3.fromRGB(44, 20, 30),
		text = Color3.fromRGB(250, 238, 214),
		main = Color3.fromRGB(240, 200, 120),
		second = Color3.fromRGB(235, 80, 90),
		third = Color3.fromRGB(190, 170, 255),
	},
	[6] = { -- The Still Lake
		bg = Color3.fromRGB(12, 24, 30),
		stripe = Color3.fromRGB(20, 40, 48),
		text = Color3.fromRGB(226, 244, 248),
		main = Color3.fromRGB(255, 170, 80),
		second = Color3.fromRGB(120, 220, 230),
		third = Color3.fromRGB(255, 110, 120),
	},
	[7] = { -- The Blank Canvas
		bg = Color3.fromRGB(28, 30, 36),
		stripe = Color3.fromRGB(42, 44, 52),
		text = Color3.fromRGB(240, 240, 236),
		main = Color3.fromRGB(70, 220, 200),
		second = Color3.fromRGB(255, 210, 90),
		third = Color3.fromRGB(235, 80, 90),
	},
	[8] = { -- The Silent City
		bg = Color3.fromRGB(26, 30, 40),
		stripe = Color3.fromRGB(40, 46, 60),
		text = Color3.fromRGB(236, 240, 246),
		main = Color3.fromRGB(255, 200, 90),
		second = Color3.fromRGB(190, 210, 225),
		third = Color3.fromRGB(240, 120, 170),
	},
}

-- The night palette for a world (falls back to world 1).
function Theme.world(world: any): { [string]: Color3 }
	return Theme.Riot.Worlds[tonumber(world) or 1] or Theme.Riot.Worlds[1]
end

-- A quick stamp when a button is tapped (on a phone nothing is pre-selected; a tap answers back).
function Theme.stampOnTap(button: GuiButton)
	local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = button
	button.Activated:Connect(function()
		scale.Scale = 0.88
		game:GetService("TweenService")
			:Create(
				scale,
				TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
			:Play()
	end)
end

-- Slides a GuiObject in from `offset` pixels away to where it is now (sticker fan-in).
-- Remembers where the object first sat, so a second slide that starts mid-way still lands home.
function Theme.slideIn(gui: GuiObject, offset: Vector2, delay: number?)
	local home = gui:GetAttribute("SlideHome")
	if typeof(home) ~= "UDim2" then
		home = gui.Position
		gui:SetAttribute("SlideHome", home)
	end
	local target = home :: UDim2
	gui.Position = target + UDim2.fromOffset(offset.X, offset.Y)
	game:GetService("TweenService")
		:Create(
			gui,
			TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, delay or 0),
			{ Position = target }
		)
		:Play()
end

-- Big stamped text: scales down from big with a little overshoot (WEAK!, names, CLEARED!).
function Theme.stampIn(gui: GuiObject, delay: number?)
	local scale = gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = gui
	scale.Scale = 1.8
	game:GetService("TweenService")
		:Create(
			scale,
			TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, delay or 0),
			{ Scale = 1 }
		)
		:Play()
end

-- A label with a hard colored "misprint" copy behind it, like riso printing slightly off.
-- Returns the front label; the copy is its sibling and follows text changes.
function Theme.misprint(label: TextLabel, color: Color3, offset: number?)
	local back = label:Clone()
	back.Name = label.Name .. "Misprint"
	back.TextColor3 = color
	back.TextStrokeTransparency = 1
	back.ZIndex = math.max(label.ZIndex - 1, 1)
	local d = offset or 5
	back.Position = label.Position + UDim2.fromOffset(d, d)
	for _, c in back:GetChildren() do
		if not c:IsA("UIPadding") then
			c:Destroy()
		end
	end
	back.Parent = label.Parent
	label:GetPropertyChangedSignal("Text"):Connect(function()
		back.Text = label.Text
	end)
	label:GetPropertyChangedSignal("Visible"):Connect(function()
		back.Visible = label.Visible
	end)
	label:GetPropertyChangedSignal("Position"):Connect(function()
		back.Position = label.Position + UDim2.fromOffset(d, d)
	end)
	label.Destroying:Connect(function()
		back:Destroy()
	end)
	return label
end

-- The small HUD tabs (Settings, Gear, Echo Book): a hard-edged sticker with an ink outline, caps, a tilt,
-- and a stamp when tapped. Removes any rounded corner the caller added.
function Theme.tab(button: TextButton, fill: Color3, words: Color3, tilt: number)
	button.BackgroundColor3 = fill
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.TextColor3 = words
	button.Font = Theme.Riot.Fonts.Display
	button.TextSize = 20
	button.Text = string.upper(button.Text)
	button.Rotation = tilt
	local stroke = button:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = Theme.Riot.Day.Ink
	stroke.Thickness = 3
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button
	Theme.stampOnTap(button)
	task.defer(function()
		for _, c in button:GetChildren() do
			if c:IsA("UICorner") then
				c:Destroy()
			end
		end
	end)
end

-- A tilt for the i-th sticker in a row, so neighbors never sit at the same angle.
function Theme.tilt(i: number): number
	local tilts = Theme.Riot.Tilts
	return tilts[(i - 1) % #tilts + 1]
end

-- Turns a frame or button into a sticker: fill, ink outline, and a hard offset shadow drawn as a
-- sibling just behind it (so it follows size and position changes). `night` swaps to a neon glow:
-- a colored outline and no shadow. Returns the shadow (nil at night).
function Theme.sticker(gui: GuiObject, fill: Color3?, night: boolean?, shadow: number?): Frame?
	local stroke = gui:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = Theme.Riot.Outline
	stroke.Parent = gui
	if night then
		stroke.Color = fill or Theme.Riot.Night.Pink
		gui.BackgroundTransparency = 1
		return nil
	end
	stroke.Color = Theme.Riot.Day.Ink
	gui.BackgroundColor3 = fill or Theme.Riot.Day.Paper
	gui.BackgroundTransparency = 0
	local offset = shadow or Theme.Riot.Shadow
	local back = Instance.new("Frame")
	back.Name = gui.Name .. "Shadow"
	back.BackgroundColor3 = Theme.Riot.Day.Ink
	back.BorderSizePixel = 0
	back.AnchorPoint = gui.AnchorPoint
	back.Size = gui.Size
	back.Position = gui.Position + UDim2.fromOffset(offset, offset)
	back.Rotation = gui.Rotation
	back.ZIndex = math.max(gui.ZIndex - 1, 1)
	back.Parent = gui.Parent
	local function follow()
		back.Size = gui.Size
		back.Position = gui.Position + UDim2.fromOffset(offset, offset)
		back.Rotation = gui.Rotation
		back.Visible = gui.Visible
	end
	gui:GetPropertyChangedSignal("Size"):Connect(follow)
	gui:GetPropertyChangedSignal("Position"):Connect(follow)
	gui:GetPropertyChangedSignal("Rotation"):Connect(follow)
	gui:GetPropertyChangedSignal("Visible"):Connect(follow)
	gui.Destroying:Connect(function()
		back:Destroy()
	end)
	return back
end

return Theme
