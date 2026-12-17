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

return Theme
