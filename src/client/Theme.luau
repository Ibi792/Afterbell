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
