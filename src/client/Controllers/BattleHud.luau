--!strict
-- Battle screen. The server (CombatService) sends a snapshot plus the events since last time.
-- This plays the events (damage numbers, WEAK, ONE MORE), then lets the player pick for each party
-- member who's waiting, from a 2 x 3 grid: Attack, Skill, Item, Guard, Swap. Actions that need a target
-- ask you to tap one. Swap (when you own more than one Echo) opens a picker; it's free once per turn and
-- you still pick an action after.
-- The server checks every pick; this screen never decides anything.
-- Timing tap: picking a skill marked `timing` shows a shrinking ring. Tap anywhere when it meets the
-- circle. The server judges the tap (Logic/TimingTap); a good one shows NICE! on the hit.
-- Notebook Riot v2 (mockup boards "v2 Battle", "v2 RUSH! splash", "v2 Victory"): the night page in the
-- Underside world's own colors (Theme.world), a slanted YOUR MOVE banner and big outlined timer top left,
-- the NEXT turn order strip under it, enemies as outlined cards top right (Collectors in flat grey),
-- party as slanted chips bottom left with HP and SP numbers, and the commands fanned bottom right. Nothing
-- is pre-selected: Echo Skill and RUSH! are big because they matter. Big moments stamp in.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local PortraitView = require(script.Parent.Parent.PortraitView)
local BattleView = require(script.Parent.Parent.BattleView)
local Portraits = require(ReplicatedStorage.Shared.Data.Portraits)
local Portrait = require(ReplicatedStorage.Shared.Logic.Portrait)
local SoundController = require(script.Parent.SoundController)
local SoundCues = require(ReplicatedStorage.Shared.Logic.SoundCues)
local TimingTap = require(ReplicatedStorage.Shared.Logic.TimingTap)
local BattlePace = require(ReplicatedStorage.Shared.Logic.BattlePace)
local CombatMath = require(ReplicatedStorage.Shared.Logic.CombatMath)
local BattleFrame = require(ReplicatedStorage.Shared.Logic.BattleFrame)

local BattleHud = {}

local FONTS = Theme.Riot.Fonts
local STILLWATER = Theme.Riot.Day.Stillwater
-- The world's night colors (Theme.world). Set when a fight starts, from the run you're in.
local W = Theme.world(1)
local INK = Theme.Riot.Day.Ink
local PAPER = W.text
local DIM = Color3.fromRGB(120, 110, 140)
local HP_COLOR = W.main
local WEAK_COLOR = W.third
local ONE_MORE_COLOR = W.second
local LATE_COLOR = Theme.elementColor("Frost") -- Tardy's Detention
local PUNISH_COLOR = Theme.elementColor("Blaze") -- Vandal's double damage
local STYLE_COLOR = Theme.Colors.Stats.Style -- Drip's Style stacks and crits
local STYLE_MAX = 3 -- matches BattleResolver.STYLE_MAX
local ENCORE_COLOR = Theme.elementColor("Volt") -- Reverb's Encore
local MARK_COLOR = Theme.elementColor("Radiant") -- Bookmark's Dog-ear
local REMIX_COLOR = Theme.elementColor("Gale") -- Mixtape's BPM
local HYPE_COLOR = Theme.elementColor("Blaze") -- Fanfare's party hype
local COVER_COLOR = Theme.elementColor("Gale") -- Laurel stepping in front of a hit
local BATON_COLOR = Theme.elementColor("Volt") -- Shuffle passing the baton
local FADE_COLOR = Theme.elementColor("Void") -- Wisp fading out
local ERASE_COLOR = Color3.fromRGB(150, 150, 150) -- The Quiet Architect erasing the crew's color
local VOICE_COLOR = Theme.elementColor("Radiant") -- a rallied friend's voice bringing it back
local TIMING_COLOR = Theme.Colors.Talk -- the timing tap ring and NICE! popup
local RING_TARGET = 150 -- the circle you're aiming for, in pixels
local RING_START = 3 -- the ring starts this many times bigger than the target

-- Sizes live in Logic/BattleFrame, which tests check against phone screens so the HUD never hides the fight.
local ACTION_HEIGHT = BattleFrame.ACTION_HEIGHT
local ACTION_WIDTH = BattleFrame.ACTION_WIDTH
local ENEMY_WIDTH = BattleFrame.ENEMY_WIDTH
local ENEMY_HEIGHT = BattleFrame.ENEMY_HEIGHT -- tall screens; phones get BattleFrame.enemyHeight
local PARTY_ROW = BattleFrame.PARTY_ROW
local TOP = BattleFrame.TOP -- the enemy row's top
local ACTIONS_TOP = TOP + ENEMY_HEIGHT + 52 -- the command fan starts below the enemies and the banner
local RUSH_TIME = BattlePace.RUSH_SECONDS -- seconds the Rush splash stays up
-- Comic sound-effect words that burst over the enemies during a Rush. Add or change freely.
local RUSH_WORDS = { "POW!", "WHAM!", "BONK!", "ZING!", "KA-BLAM!", "THWACK!", "BOING!", "SPLAT!" }

type SkillView = {
	id: string,
	name: string,
	element: string,
	spCost: number?,
	target: string,
	timing: boolean?, -- shows the timing tap ring
	notSelf: boolean?, -- Refill's Sip: only a friend can be picked, not yourself
}
type FighterView = {
	id: string,
	name: string,
	side: string,
	hp: number,
	maxHp: number,
	sp: number,
	maxSp: number,
	down: boolean,
	guarding: boolean,
	delayed: boolean?,
	style: number?, -- Drip's Style stacks
	marked: boolean?, -- Bookmark's Dog-ear: HP rewinds at round end
	faded: boolean?, -- Wisp faded out: enemies can't pick it until its next turn
	erased: boolean?, -- world 8's boss erased their color: hits softer until a friend's voice brings it back
	weak: string?, -- Grandpa Joe's scout perk: "Frost, Blaze"
	rare: boolean?, -- a Collector
	look: string?, -- enemies: Data/Enemies id, for the 3D stage (BattleView)
	skills: { SkillView },
}
type ItemView = { id: string, name: string, count: number, target: string, effect: string }
type Event = {
	kind: string,
	effect: string?,
	actor: string?,
	target: string?,
	skillName: string?,
	amount: number?,
	affinity: string?,
	knockdown: boolean?,
	punish: boolean?,
	crit: boolean?,
	timing: boolean?, -- the timing tap bonus kicked in
	line: string?, -- "voice": what the friend shouts
}
-- (FighterView.rare: a Collector, painted Stillwater grey.)
type SwapOption = { id: string, name: string, element: string, level: number }
type SwapView = { used: boolean, options: { SwapOption } }
type JoinAsk = { echo: string, name: string, level: number }
type Reward = {
	xp: number,
	level: number,
	levelUp: boolean,
	newSkills: { string },
	joinAsk: JoinAsk?,
	marks: number?,
	drops: { string }?,
	bagFull: { string }?,
	gear: string?,
}
type Snapshot = {
	id: number, -- which battle this is
	you: string, -- this player's own fighter id
	phase: string,
	round: number,
	score: number?, -- Perfect Ten: hits counted so far, nil without it
	waitingOn: { string },
	secondsLeft: number, -- from when it was sent, so the time spent playing `events` is in here too
	receivedAt: number?, -- os.clock() when it got here (set by this screen)
	canRush: boolean,
	turnOrder: { string }?, -- who's likely to move next round (BattleResolver.previewOrder)
	items: { ItemView },
	fighters: { FighterView },
	reward: Reward?, -- only on a win: your XP and any level-up
	swap: SwapView?, -- only when you own more than one Echo
	events: { Event },
}

type Card = {
	frame: GuiObject,
	baseStroke: Color3?, -- enemies keep an outline; party chips only get one when highlighted
	hpFill: Frame,
	spFill: Frame?,
	status: TextLabel,
	weak: TextLabel?, -- enemies only: Grandpa Joe's scout perk
	numbers: TextLabel?,
}

local corner = Theme.corner

-- Switches every color to a world's night palette (Theme.world).
local function setWorld(world: any)
	W = Theme.world(world)
	PAPER = W.text
	HP_COLOR = W.main
	WEAK_COLOR = W.third
	ONE_MORE_COLOR = W.second
end

local function label(parent: Instance, name: string, font: Enum.Font, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = W.text
	l.Parent = parent
	return l
end

-- An ink outline around the letters (or the box, for a button), for text over busy art.
local function outline(gui: GuiObject, color: Color3, thickness: number, contextual: boolean?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = if contextual
		then Enum.ApplyStrokeMode.Contextual
		else Enum.ApplyStrokeMode.Border
	stroke.Parent = gui
	return stroke
end

local function bar(parent: Instance, y: number, color: Color3): Frame
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.new(0, 10, 0, y)
	track.Size = UDim2.new(1, -20, 0, 10)
	track.BackgroundColor3 = Color3.new(0, 0, 0)
	track.BackgroundTransparency = 0.7
	track.BorderSizePixel = 0
	track.Parent = parent
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track
	return fill
end

local function setFill(fill: Frame, value: number, max: number)
	local share = if max > 0 then math.clamp(value / max, 0, 1) else 0
	fill.Size = UDim2.fromScale(share, 1)
end

local function actionButton(
	parent: Instance,
	name: string,
	text: string,
	color: Color3,
	order: number
): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, ACTION_HEIGHT)
	b.AutoButtonColor = false
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = FONTS.Display
	b.TextSize = 24
	-- Light fills get dark words, dark fills get light ones.
	local light = color.R * 0.3 + color.G * 0.59 + color.B * 0.11 > 0.5
	b.TextColor3 = if light then W.bg else W.text
	b.Text = string.upper(text)
	b.Parent = parent
	Theme.stampOnTap(b)
	return b
end

-- An outline-only button (Guard, Item, Swap, Back): the color is the frame and the words.
local function outlineButton(
	parent: Instance,
	name: string,
	text: string,
	color: Color3,
	order: number
): TextButton
	local b = actionButton(parent, name, text, color, order)
	b.BackgroundTransparency = 1
	b.TextColor3 = color
	outline(b, color, 3)
	return b
end

-- The main command fan: three tilted rows in the right thumb's reach. `from` and `width` are shares of the
-- row (0 to 1); row 1 is the top. Echo Skill gets the whole top row because it's the big move.
local GRID_GAP = BattleFrame.GRID_GAP
local function gridButton(
	grid: Frame,
	name: string,
	text: string,
	color: Color3,
	row: number,
	from: number,
	width: number,
	outlined: boolean?
): TextButton
	local b = if outlined
		then outlineButton(grid, name, text, color, 0)
		else actionButton(grid, name, text, color, 0)
	b.Size = UDim2.new(width, -GRID_GAP, 0, ACTION_HEIGHT)
	b.Position =
		UDim2.new(from, if from > 0 then GRID_GAP / 2 else 0, 0, (row - 1) * (ACTION_HEIGHT + GRID_GAP))
	return b
end

function BattleHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local updateRemote = remotes:WaitForChild("BattleUpdate") :: RemoteEvent
	local actionRemote = remotes:WaitForChild("BattleAction") :: RemoteEvent
	local requestRemote = remotes:WaitForChild("RequestBattle") :: RemoteEvent
	local tapRemote = remotes:WaitForChild("BattleTap") :: RemoteEvent
	local joinRemote = remotes:WaitForChild("EchoJoinAnswer") :: RemoteEvent
	local swapRemote = remotes:WaitForChild("BattleSwap") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "BattleHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 18
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = W.bg
	backdrop.BackgroundTransparency = 0.04
	backdrop.Parent = gui
	-- Wide diagonal stripes across the page.
	local stripes: { Frame } = {}
	for i = 0, 9 do
		local stripe = Instance.new("Frame")
		stripe.Name = "Stripe"
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.Position = UDim2.new(-0.2 + i * 0.16, 0, 0.5, 0)
		stripe.Size = UDim2.new(0, 46, 2.2, 0)
		stripe.Rotation = 35
		stripe.BackgroundColor3 = W.stripe
		stripe.BorderSizePixel = 0
		stripe.Parent = backdrop
		table.insert(stripes, stripe)
	end

	-- Top left: the slanted YOUR MOVE banner, the big outlined timer, and the round in hand-writing.
	local moveBanner = Instance.new("Frame")
	moveBanner.Name = "MoveBanner"
	moveBanner.Position = UDim2.fromOffset(-14, 12)
	moveBanner.Size = UDim2.fromOffset(300, 54)
	moveBanner.Rotation = -Theme.Riot.Slant
	moveBanner.BackgroundColor3 = W.main
	moveBanner.BorderSizePixel = 0
	moveBanner.Parent = gui
	local moveText = label(moveBanner, "MoveText", FONTS.Display, 42)
	moveText.Position = UDim2.fromOffset(26, 4)
	moveText.Size = UDim2.new(1, -30, 1, -4)
	moveText.TextXAlignment = Enum.TextXAlignment.Left
	moveText.TextScaled = true
	moveText.TextColor3 = W.bg
	moveText.Text = "ROUND 1"

	local timerLabel = label(gui, "Timer", FONTS.Display, 54)
	timerLabel.Position = UDim2.fromOffset(300, 6)
	timerLabel.Size = UDim2.fromOffset(84, 60)
	timerLabel.Rotation = -Theme.Riot.Slant
	timerLabel.TextColor3 = W.bg
	local timerStroke = outline(timerLabel, W.second, 2.5, true)

	local roundLabel = label(gui, "Round", FONTS.Hand, 18)
	roundLabel.Position = UDim2.fromOffset(16, 66)
	roundLabel.Size = UDim2.new(0, 280, 0, 24)
	roundLabel.TextXAlignment = Enum.TextXAlignment.Left
	roundLabel.TextColor3 = W.second

	-- Under it: who's likely to move next (NEXT strip).
	local turnStrip = Instance.new("Frame")
	turnStrip.Name = "TurnOrder"
	turnStrip.BackgroundTransparency = 1
	turnStrip.Position = UDim2.fromOffset(14, 94)
	turnStrip.Size = UDim2.new(0.45, 0, 0, 30)
	turnStrip.Rotation = -3
	turnStrip.Parent = gui
	local turnLayout = Instance.new("UIListLayout")
	turnLayout.FillDirection = Enum.FillDirection.Horizontal
	turnLayout.Padding = UDim.new(0, 4)
	turnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	turnLayout.SortOrder = Enum.SortOrder.LayoutOrder
	turnLayout.Parent = turnStrip

	local enemyRow = Instance.new("Frame")
	enemyRow.Name = "Enemies"
	enemyRow.BackgroundTransparency = 1
	enemyRow.AnchorPoint = Vector2.new(1, 0)
	enemyRow.Position = UDim2.new(1, -16, 0, TOP)
	enemyRow.Size = UDim2.new(0.55, 0, 0, ENEMY_HEIGHT)
	enemyRow.Parent = gui
	local enemyLayout = Instance.new("UIListLayout")
	enemyLayout.FillDirection = Enum.FillDirection.Horizontal
	enemyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	enemyLayout.Padding = UDim.new(0, 14)
	enemyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	enemyLayout.Parent = enemyRow

	-- One line of story text under the enemies: "Party Popper used Pop!", "Tap an enemy", ...
	local banner = label(gui, "Banner", FONTS.Body, 18)
	banner.AnchorPoint = Vector2.new(1, 0)
	banner.Position = UDim2.new(1, -16, 0, TOP + ENEMY_HEIGHT + 6)
	banner.Size = UDim2.new(0.55, 0, 0, 44)
	banner.TextWrapped = true
	banner.TextXAlignment = Enum.TextXAlignment.Right
	outline(banner, W.bg, 2, true)

	-- (The Victory screen draws its own rewards; this stays for the losing line.)
	local rewardLabel = label(gui, "Reward", FONTS.Body, 18)
	rewardLabel.AnchorPoint = Vector2.new(0, 0)
	rewardLabel.Position = UDim2.new(0, 16, 0, 140)
	rewardLabel.Size = UDim2.new(0.45, 0, 0, 56)
	rewardLabel.TextWrapped = true
	rewardLabel.TextXAlignment = Enum.TextXAlignment.Left
	rewardLabel.TextYAlignment = Enum.TextYAlignment.Top
	rewardLabel.Text = ""

	local partyList = Instance.new("Frame")
	partyList.Name = "Party"
	partyList.BackgroundTransparency = 1
	partyList.AnchorPoint = Vector2.new(0, 1)
	partyList.Position = UDim2.new(0, 16, 1, -14)
	partyList.Size = UDim2.new(0.38, 0, 0, 0)
	partyList.AutomaticSize = Enum.AutomaticSize.Y
	partyList.Rotation = -4
	partyList.Parent = gui
	local partyWidth = Instance.new("UISizeConstraint")
	partyWidth.MaxSize = Vector2.new(300, math.huge)
	partyWidth.Parent = partyList
	local partyLayout = Instance.new("UIListLayout")
	partyLayout.Padding = UDim.new(0, 6)
	partyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	partyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	partyLayout.Parent = partyList

	-- Bottom-right thumb zone. Scrolls if a long skill list doesn't fit.
	local actions = Instance.new("ScrollingFrame")
	actions.Name = "Actions"
	actions.BackgroundTransparency = 1
	actions.BorderSizePixel = 0
	actions.AnchorPoint = Vector2.new(1, 1)
	actions.Position = UDim2.new(1, -16, 1, -12)
	actions.Size = UDim2.new(0, ACTION_WIDTH, 1, -ACTIONS_TOP)
	actions.CanvasSize = UDim2.new()
	actions.AutomaticCanvasSize = Enum.AutomaticSize.Y
	actions.ScrollBarThickness = 4
	actions.ZIndex = 9 -- above the Victory screen's art
	actions.Parent = gui
	local actionsWidth = Instance.new("UISizeConstraint")
	actionsWidth.MaxSize = Vector2.new(ACTION_WIDTH, math.huge)
	actionsWidth.Parent = actions
	local actionsLayout = Instance.new("UIListLayout")
	actionsLayout.Padding = UDim.new(0, 8)
	actionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	actionsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	actionsLayout.Parent = actions

	-- Repaints the fixed parts in the world's colors (a new fight in another world).
	-- With the 3D stage up, the page goes see-through so the fight shows behind the HUD.
	local function showStage(on: boolean)
		backdrop.BackgroundTransparency = if on then 1 else 0.04
		for _, stripe in stripes do
			stripe.Visible = not on
		end
	end

	local function repaint()
		backdrop.BackgroundColor3 = W.bg
		for _, stripe in stripes do
			stripe.BackgroundColor3 = W.stripe
		end
		moveBanner.BackgroundColor3 = W.main
		moveText.TextColor3 = W.bg
		timerLabel.TextColor3 = W.bg
		timerStroke.Color = W.second
		roundLabel.TextColor3 = W.second
		banner.TextColor3 = W.text
		rewardLabel.TextColor3 = W.text
	end

	local cards: { [string]: Card } = {}
	local fighters: { [string]: FighterView } = {}
	local snapshot: Snapshot? = nil
	local myId = "" -- this player's own fighter, shown as "You"
	local queue: { Snapshot } = {}
	local playing = false
	local pickQueue: { string } = {} -- party members this screen still has to pick for
	local targeting: { kind: string, skill: string?, item: string?, side: string, skip: string? }? = nil
	local deadline = 0
	-- Echoes still waiting for a Yes / Not now, oldest first. A crewmate can start the next fight before
	-- you've answered, so these wait for the end of that one.
	local asks: { { battle: number, ask: JoinAsk } } = {}

	local function clearActions()
		for _, child in actions:GetChildren() do
			if child:IsA("GuiButton") or child.Name == "Grid" then
				child:Destroy()
			end
		end
	end

	local function popup(id: string, text: string, color: Color3)
		local card = cards[id]
		if card == nil then
			return
		end
		local abs = card.frame.AbsolutePosition
		local size = card.frame.AbsoluteSize
		if text == "WEAK!" then
			-- WEAK! slams down on the card as a tilted stamp.
			local stamp = label(gui, "WeakStamp", FONTS.Display, 40)
			stamp.Text = "WEAK!"
			stamp.TextColor3 = W.bg
			stamp.BackgroundTransparency = 0
			stamp.BackgroundColor3 = W.third
			stamp.AnchorPoint = Vector2.new(0.5, 0.5)
			stamp.Position = UDim2.fromOffset(abs.X + size.X / 2, abs.Y + size.Y * 0.4)
			stamp.Size = UDim2.fromOffset(150, 50)
			stamp.Rotation = -14
			stamp.ZIndex = 6
			outline(stamp, W.bg, 4)
			Theme.stampIn(stamp)
			task.delay(1.1, function()
				stamp:Destroy()
			end)
			return
		end
		local pop = label(gui, "Popup", FONTS.Display, 34)
		pop.Text = text
		pop.TextColor3 = color
		outline(pop, W.bg, 3, true)
		pop.AnchorPoint = Vector2.new(0.5, 0.5)
		pop.Position = UDim2.fromOffset(abs.X + size.X / 2, abs.Y + size.Y / 2)
		pop.Size = UDim2.fromOffset(220, 44)
		pop.Rotation = math.random(-8, 8)
		pop.ZIndex = 5
		Theme.stampIn(pop)
		local tween = TweenService:Create(
			pop,
			TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.25),
			{
				Position = pop.Position - UDim2.fromOffset(0, 40),
				TextTransparency = 1,
			}
		)
		tween:Play()
		task.delay(1, function()
			pop:Destroy()
		end)
	end

	-- RUSH!: the screen bursts in the world's color, the crew cut in as slanted strips with their faces,
	-- then RUSH!! slams down and sound-effect words pop around it (mockup "v2 RUSH! splash").
	local function rushSplash(crew: { FighterView })
		local splash = Instance.new("Frame")
		splash.Name = "RushSplash"
		splash.BackgroundColor3 = W.main
		splash.BorderSizePixel = 0
		splash.Size = UDim2.fromScale(1, 1)
		splash.ZIndex = 30
		splash.ClipsDescendants = true
		splash.Parent = gui
		-- Burst lines from the middle.
		for i = 0, 11 do
			local ray = Instance.new("Frame")
			ray.AnchorPoint = Vector2.new(0.5, 0.5)
			ray.Position = UDim2.fromScale(0.5, 0.5)
			ray.Size = UDim2.new(2, 0, 0, 34)
			ray.Rotation = i * 15
			ray.BackgroundColor3 = W.text
			ray.BackgroundTransparency = 0.82
			ray.BorderSizePixel = 0
			ray.ZIndex = 30
			ray.Parent = splash
		end
		-- One strip per crewmate, slashing in one after another.
		local count = math.max(#crew, 1)
		local width = 1 / count
		for i, f in crew do
			local strip = Instance.new("Frame")
			strip.Name = "CutIn"
			strip.AnchorPoint = Vector2.new(0.5, 0.5)
			strip.Position = UDim2.fromScale((i - 0.5) * width, 0.5)
			strip.Size = UDim2.new(width, -12, 1.3, 0)
			strip.Rotation = 12
			strip.BackgroundColor3 = W.bg
			strip.BorderSizePixel = 0
			strip.ClipsDescendants = true
			strip.ZIndex = 31
			strip.Parent = splash
			outline(strip, W.text, 5)
			local isMe = f.id == myId
			local def = Portraits[f.name] or Portrait.plain(if isMe then { 255, 246, 228 } else nil)
			local face = Instance.new("Frame")
			face.Name = "Face"
			face.BackgroundTransparency = 1
			face.AnchorPoint = Vector2.new(0.5, 0.5)
			face.Position = UDim2.fromScale(0.5, 0.5)
			face.Size = UDim2.fromOffset(Portrait.WIDTH, Portrait.HEIGHT)
			face.Rotation = -12
			face.ZIndex = 32
			face.Parent = strip
			local faceScale = Instance.new("UIScale")
			faceScale.Scale = math.clamp(gui.AbsoluteSize.Y * 0.8 / Portrait.HEIGHT, 0.5, 1.4)
			faceScale.Parent = face
			PortraitView.drawFor(face, f.name, def, "smirk")
			local tag = label(strip, "Name", FONTS.Display, 26)
			tag.Text = if isMe then "YOU" else string.upper(f.name)
			tag.AnchorPoint = Vector2.new(0.5, 1)
			tag.Position = UDim2.new(0.5, 0, 0.86, 0)
			tag.Size = UDim2.new(1, 0, 0, 34)
			tag.Rotation = -12
			tag.TextColor3 = W.text
			tag.BackgroundColor3 = W.bg
			tag.BackgroundTransparency = 0
			tag.ZIndex = 40
			Theme.slideIn(strip, Vector2.new(-900, 0), (i - 1) * 0.08)
		end
		-- RUSH!! slams down over everyone.
		task.delay(0.35, function()
			if splash.Parent == nil then
				return
			end
			local title = label(splash, "Title", FONTS.Display, 120)
			title.Text = "RUSH!!"
			title.AnchorPoint = Vector2.new(0.5, 0.5)
			title.Position = UDim2.fromScale(0.5, 0.48)
			title.Size = UDim2.fromScale(0.9, 0.42)
			title.TextScaled = true
			title.Rotation = -10
			title.TextColor3 = W.third
			title.ZIndex = 50
			outline(title, W.bg, 6, true)
			Theme.stampIn(title)
		end)
		-- Sound-effect words popping around the edges.
		local rng = Random.new()
		for i = 1, 6 do
			task.delay(0.45 + 0.12 * i, function()
				if splash.Parent == nil then
					return
				end
				local word = label(splash, "Sfx", FONTS.Hand, rng:NextInteger(34, 50))
				word.Text = RUSH_WORDS[rng:NextInteger(1, #RUSH_WORDS)]
				word.TextColor3 = if i % 2 == 0 then W.third else W.text
				outline(word, W.bg, 3, true)
				word.AnchorPoint = Vector2.new(0.5, 0.5)
				local left = i % 2 == 1
				word.Position = UDim2.fromScale(
					if left then rng:NextNumber(0.08, 0.3) else rng:NextNumber(0.7, 0.92),
					rng:NextNumber(0.12, 0.88)
				)
				word.Size = UDim2.fromOffset(240, 64)
				word.Rotation = rng:NextInteger(-20, 20)
				word.ZIndex = 51
				Theme.stampIn(word)
			end)
		end
		task.delay(RUSH_TIME, function()
			splash:Destroy()
		end)
	end

	local function refreshCard(f: FighterView)
		local card = cards[f.id]
		if card == nil then
			return
		end
		setFill(card.hpFill, f.hp, f.maxHp)
		if card.spFill then
			setFill(card.spFill, f.sp, f.maxSp)
		end
		if card.numbers then
			card.numbers.Text = string.format("%d/%d  ·  %d SP", f.hp, f.maxHp, f.sp)
		end
		local status = ""
		if f.hp <= 0 then
			status = "OUT"
		elseif f.down then
			status = "DOWN"
		elseif f.guarding then
			status = "GUARD"
		elseif f.delayed then
			status = "LATE"
		elseif f.marked then
			status = "MARKED"
		elseif f.faded then
			status = "FADED"
		elseif f.erased then
			status = "ERASED"
		elseif (f.style or 0) >= STYLE_MAX then
			status = "STYLE MAX"
		elseif (f.style or 0) > 0 then
			status = "STYLE " .. tostring(f.style)
		end
		if card.weak then
			card.weak.Text = if f.weak then "Weak to " .. f.weak else ""
		end
		card.status.Text = status
		if f.side == "enemy" then
			card.status.TextColor3 = if string.sub(status, 1, 5) == "STYLE" then STYLE_COLOR else WEAK_COLOR
			card.frame.BackgroundTransparency = if f.hp <= 0 then 0.75 else 1
		else
			card.status.TextColor3 = W.bg
			card.frame.BackgroundTransparency = if f.hp <= 0 then 0.6 else 0
		end
	end

	local sendPick: (kind: string, skill: string?, target: string?, item: string?) -> ()

	local function onCardTapped(id: string)
		local f = fighters[id]
		if targeting == nil or f == nil or f.hp <= 0 or f.side ~= targeting.side or id == targeting.skip then
			return
		end
		local t = targeting
		targeting = nil
		sendPick(t.kind, t.skill, id, t.item)
	end

	local function buildCards(list: { FighterView })
		for _, card in cards do
			card.frame:Destroy()
		end
		cards = {}
		-- Phones held sideways get short enemy cards (no stand-in shape: the 3D enemy is on screen).
		local screenHeight = workspace.CurrentCamera.ViewportSize.Y
		local short = BattleFrame.compact(screenHeight)
		local cardHeight = BattleFrame.enemyHeight(screenHeight)
		enemyRow.Size = UDim2.new(0.55, 0, 0, cardHeight)
		banner.Position = UDim2.new(1, -16, 0, TOP + cardHeight + 6)
		actions.Size = UDim2.new(0, ACTION_WIDTH, 1, -(TOP + cardHeight + 52))
		local enemyOrder, partyOrder = 0, 0
		for _, f in list do
			local isEnemy = f.side == "enemy"
			local frame = Instance.new("TextButton")
			frame.Name = f.id
			frame.Text = ""
			frame.AutoButtonColor = false
			frame.BorderSizePixel = 0
			local card: Card
			if isEnemy then
				-- Outlined card, tilted, the enemy's name at the bottom. Collectors are flat Stillwater grey.
				enemyOrder += 1
				local edge = if f.rare then STILLWATER else W.main
				frame.LayoutOrder = enemyOrder
				frame.Size = UDim2.fromOffset(ENEMY_WIDTH, cardHeight)
				frame.Rotation = if enemyOrder % 2 == 1 then -5 else 4
				frame.BackgroundColor3 = W.bg
				frame.BackgroundTransparency = 1
				local stroke = outline(frame, edge, 3)
				stroke.Name = "Edge"
				if not short then
					local mark = Instance.new("Frame") -- a simple shape standing in for the enemy
					mark.Name = "Mark"
					mark.AnchorPoint = Vector2.new(0.5, 0)
					mark.Position = UDim2.new(0.5, 0, 0, 8)
					mark.Size = UDim2.fromOffset(34, 34)
					mark.BackgroundTransparency = 1
					mark.Parent = frame
					outline(mark, edge, 3)
					if not f.rare then
						corner(mark, 17)
					end
				end
				local name = label(frame, "Name", FONTS.Body, 16)
				name.TextColor3 = if f.rare then Color3.fromRGB(201, 205, 212) else W.text
				name.Position = UDim2.new(0, 6, 0, if short then 16 else 46)
				name.Size = UDim2.new(1, -12, 0, 20)
				name.TextTruncate = Enum.TextTruncate.AtEnd
				name.Text = f.name
				local status = label(frame, "Status", FONTS.Display, 16)
				status.TextColor3 = WEAK_COLOR
				status.AnchorPoint = Vector2.new(1, 0)
				status.Position = UDim2.new(1, -4, 0, 2)
				status.Size = UDim2.new(0, 70, 0, 18)
				status.TextXAlignment = Enum.TextXAlignment.Right
				local weak = label(frame, "Weak", FONTS.Body, 16)
				weak.TextColor3 = W.second
				weak.AnchorPoint = Vector2.new(0.5, 0)
				weak.Position = UDim2.new(0.5, 0, 1, 4)
				weak.Size = UDim2.new(1, 20, 0, 18)
				weak.TextTruncate = Enum.TextTruncate.AtEnd
				weak.Text = ""
				card = {
					frame = frame,
					baseStroke = edge,
					hpFill = bar(frame, cardHeight - 18, if f.rare then STILLWATER else W.main),
					status = status,
					weak = weak,
				}
				frame.Parent = enemyRow
			else
				-- A slanted paper chip: the name big, HP and SP as numbers and bars.
				partyOrder += 1
				frame.LayoutOrder = partyOrder
				frame.Size = UDim2.new(1, 0, 0, PARTY_ROW)
				frame.BackgroundColor3 = W.text
				local name = label(frame, "Name", FONTS.Display, 20)
				name.TextColor3 = W.bg
				name.TextXAlignment = Enum.TextXAlignment.Left
				name.Position = UDim2.new(0, 10, 0, 4)
				name.Size = UDim2.new(0.5, -10, 0, 24)
				name.TextTruncate = Enum.TextTruncate.AtEnd
				name.Text = if f.id == myId then "YOU" else string.upper(f.name)
				local numbers = label(frame, "Numbers", FONTS.Body, 16)
				numbers.TextColor3 = W.bg
				numbers.AnchorPoint = Vector2.new(1, 0)
				numbers.Position = UDim2.new(1, -10, 0, 6)
				numbers.Size = UDim2.new(0.5, 0, 0, 20)
				numbers.TextXAlignment = Enum.TextXAlignment.Right
				local status = label(frame, "Status", FONTS.Display, 16)
				status.TextColor3 = W.bg
				status.Position = UDim2.new(0.42, 0, 0, 6)
				status.Size = UDim2.new(0, 90, 0, 20)
				status.TextXAlignment = Enum.TextXAlignment.Left
				card = {
					frame = frame,
					hpFill = bar(frame, PARTY_ROW - 24, W.main),
					spFill = bar(frame, PARTY_ROW - 11, W.second),
					status = status,
					numbers = numbers,
				}
				card.hpFill.Parent.Size = UDim2.new(1, -20, 0, 9)
				if card.spFill then
					card.spFill.Parent.Size = UDim2.new(1, -20, 0, 5)
				end
				frame.Parent = partyList
			end
			frame.Activated:Connect(function()
				onCardTapped(f.id)
			end)
			cards[f.id] = card
		end
	end

	-- Targets light up in the world's third color; whoever is picking gets the main color.
	local function highlight(id: string?)
		for fid, card in cards do
			local stroke = card.frame:FindFirstChild("Highlight") :: UIStroke?
			if card.baseStroke then
				stroke = card.frame:FindFirstChild("Edge") :: UIStroke?
			elseif stroke == nil then
				local new = outline(card.frame, W.main, 4)
				new.Name = "Highlight"
				stroke = new
			end
			local s = stroke :: UIStroke
			local f = fighters[fid]
			local isTarget = targeting ~= nil
				and f ~= nil
				and f.hp > 0
				and f.side == targeting.side
				and fid ~= targeting.skip
			if isTarget then
				s.Color, s.Thickness, s.Enabled = W.third, 5, true
			elseif fid == id then
				s.Color, s.Thickness, s.Enabled = W.main, 4, true
			elseif card.baseStroke then
				s.Color, s.Thickness, s.Enabled = card.baseStroke, 3, true
			else
				s.Enabled = false
			end
		end
	end

	-- The timing tap ring. Covers the whole screen so any tap counts (big target, no aiming).
	local ringOverlay: GuiObject? = nil

	local function closeRing()
		if ringOverlay then
			ringOverlay:Destroy()
			ringOverlay = nil
		end
	end

	local function showRing(actorId: string, skillName: string)
		closeRing()
		local started = os.clock()
		local overlay = Instance.new("TextButton")
		overlay.Name = "TimingRing"
		overlay.Text = ""
		overlay.AutoButtonColor = false
		overlay.BackgroundColor3 = INK
		overlay.BackgroundTransparency = 0.55
		overlay.Size = UDim2.fromScale(1, 1)
		overlay.ZIndex = 20
		overlay.Parent = gui
		ringOverlay = overlay

		local function circle(name: string, size: number, thickness: number, transparency: number): Frame
			local c = Instance.new("Frame")
			c.Name = name
			c.AnchorPoint = Vector2.new(0.5, 0.5)
			c.Position = UDim2.fromScale(0.5, 0.5)
			c.Size = UDim2.fromOffset(size, size)
			c.BackgroundColor3 = TIMING_COLOR
			c.BackgroundTransparency = transparency
			c.ZIndex = 21
			c.Parent = overlay
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(0.5, 0)
			round.Parent = c
			local stroke = Instance.new("UIStroke")
			stroke.Color = TIMING_COLOR
			stroke.Thickness = thickness
			stroke.Parent = c
			return c
		end
		local target = circle("Target", RING_TARGET, 6, 0.75)
		local ring = circle("Ring", RING_TARGET * RING_START, 4, 1)

		local word = label(target, "Word", Theme.Fonts.Title, 34)
		word.Size = UDim2.fromScale(1, 1)
		word.Text = "TAP!"
		word.TextColor3 = PAPER
		word.TextStrokeTransparency = 0.4
		word.ZIndex = 22

		local hint = label(overlay, "Hint", Theme.Fonts.Bold, 18)
		hint.AnchorPoint = Vector2.new(0.5, 0)
		hint.Position = UDim2.new(0.5, 0, 0.5, RING_TARGET / 2 + 16)
		hint.Size = UDim2.new(1, -32, 0, 26)
		hint.Text = skillName .. ": tap when the ring hits the circle (optional)"
		hint.TextWrapped = true
		hint.ZIndex = 22

		TweenService:Create(ring, TweenInfo.new(TimingTap.RING_SECONDS, Enum.EasingStyle.Linear), {
			Size = UDim2.fromOffset(RING_TARGET, RING_TARGET),
		}):Play()

		local tapped = false
		overlay.Activated:Connect(function()
			if tapped then
				return
			end
			tapped = true
			tapRemote:FireServer(actorId)
			-- Quick local read. The server has the final say (and gives laggy phones more room).
			local elapsed = os.clock() - started
			local good = elapsed >= TimingTap.RING_SECONDS - TimingTap.EARLY
				and elapsed <= TimingTap.RING_SECONDS + TimingTap.LATE
			word.Text = if good then "NICE!" else "OK!"
			ring.Visible = false
			task.delay(0.35, function()
				if ringOverlay == overlay then
					closeRing()
				end
			end)
		end)
		-- No tap: it just goes away. Not tapping is fine.
		task.delay(TimingTap.WINDOW_END, function()
			if ringOverlay == overlay and not tapped then
				closeRing()
			end
		end)
	end

	local showActions: () -> ()

	local function showSkills(actor: FighterView)
		clearActions()
		for i, skill in actor.skills do
			local cost = skill.spCost or 0
			local b = actionButton(
				actions,
				skill.id,
				string.format("%s  %d SP", skill.name, cost),
				Theme.elementColor(skill.element),
				i
			)
			b.TextColor3 = INK
			b.TextSize = 19
			if actor.sp < cost then
				b.AutoButtonColor = false
				b.BackgroundTransparency = 0.6
			else
				b.Activated:Connect(function()
					if skill.target == "all" or skill.target == "self" then
						sendPick("skill", skill.id, nil)
					else
						targeting = {
							kind = "skill",
							skill = skill.id,
							side = if skill.target == "ally" then "party" else "enemy",
							skip = if skill.notSelf then actor.id else nil,
						}
						banner.Text = if skill.notSelf
							then "Tap a friend"
							elseif skill.target == "ally" then "Tap an ally"
							else "Tap an enemy"
						highlight(actor.id)
						clearActions()
						outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
							targeting = nil
							showSkills(actor)
						end)
					end
				end)
			end
		end
		outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
			showActions()
		end)
	end

	local function showItems(actor: FighterView)
		clearActions()
		local items = if snapshot then snapshot.items else {}
		for i, item in items do
			local b =
				actionButton(actions, item.id, string.format("%s  x%d", item.name, item.count), PAPER, i)
			b.TextColor3 = INK
			b.TextSize = 19
			b.Activated:Connect(function()
				if item.target == "party" then
					sendPick("item", nil, nil, item.id)
					return
				end
				targeting = { kind = "item", item = item.id, side = "party" }
				banner.Text = "Tap an ally"
				highlight(actor.id)
				clearActions()
				outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
					targeting = nil
					showItems(actor)
				end)
			end)
		end
		outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
			showActions()
		end)
	end

	-- The Echoes you can switch to. Tapping one swaps right away; then you pick an action as usual.
	local function showSwap(actor: FighterView, options: { SwapOption })
		clearActions()
		banner.Text = "Swap to which Echo?"
		highlight(actor.id)
		for i, option in options do
			local b = actionButton(
				actions,
				"Swap_" .. option.id,
				string.format("%s  Lv %d", option.name, option.level),
				Theme.elementColor(option.element),
				i
			)
			b.TextColor3 = INK
			b.TextSize = 19
			b.Activated:Connect(function()
				clearActions()
				banner.Text = "Swapping..."
				swapRemote:FireServer(actor.id, option.id) -- the server answers with a fresh snapshot
			end)
		end
		outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
			showActions()
		end)
	end

	showActions = function()
		clearActions()
		targeting = nil
		local id = pickQueue[1]
		local actor = if id then fighters[id] else nil
		if actor == nil then
			highlight(nil)
			banner.Text = if snapshot and (snapshot.phase == "choosing" or snapshot.phase == "oneMore")
				then "Waiting for your crew..."
				else ""
			if snapshot then
				moveText.Text = "ROUND " .. tostring(snapshot.round)
			end
			return
		end
		local who = if actor.id == myId then "You" else actor.name
		local isOneMore = snapshot ~= nil and snapshot.phase == "oneMore"
		moveText.Text = if isOneMore
			then "ONE MORE!"
			elseif actor.id == myId then "YOUR MOVE"
			else string.upper(actor.name) .. "'S MOVE"
		banner.Text = if isOneMore then who .. ", go again!" else who .. ": pick a move"
		highlight(actor.id)
		if isOneMore and snapshot and snapshot.canRush then
			banner.Text = "Everyone's down! RUSH?"
			local rushButton = actionButton(actions, "Rush", "RUSH!", W.third, 0)
			rushButton.Size = UDim2.new(1, 0, 0, ACTION_HEIGHT + 10)
			rushButton.TextSize = 34
			rushButton.Rotation = -4
			-- It pulses: the biggest move in the game.
			TweenService:Create(
				rushButton,
				TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ BackgroundColor3 = W.text }
			):Play()
			rushButton.Activated:Connect(function()
				sendPick("rush", nil, nil)
			end)
			Theme.slideIn(rushButton, Vector2.new(500, 0))
		end
		-- The fan: Echo Skill across the top, then Guard + Attack, then Item + Swap. Tilted, sliding in.
		local grid = Instance.new("Frame")
		grid.Name = "Grid"
		grid.LayoutOrder = 1
		grid.BackgroundTransparency = 1
		grid.Size = UDim2.new(1, 0, 0, ACTION_HEIGHT * 3 + GRID_GAP * 2)
		grid.Rotation = -5
		grid.Parent = actions
		local hasSkills = #actor.skills > 0
		local buttons: { GuiObject } = {}
		if hasSkills then
			local cheapest = math.huge
			for _, skill in actor.skills do
				cheapest = math.min(cheapest, skill.spCost or 0)
			end
			local skillButton = gridButton(grid, "Skill", "Echo Skill", W.main, 1, 0.12, 0.88)
			skillButton.TextSize = 28
			if cheapest > 0 and cheapest < math.huge then
				skillButton.Text = string.format("ECHO SKILL  %d+ SP", cheapest)
			end
			skillButton.Activated:Connect(function()
				showSkills(actor)
			end)
			table.insert(buttons, skillButton)
		end
		local guardButton = gridButton(grid, "Guard", "Guard +3 SP", W.second, 2, 0, 0.42, true)
		guardButton.TextSize = 20
		guardButton.Activated:Connect(function()
			sendPick("guard", nil, nil)
		end)
		table.insert(buttons, guardButton)
		local attackButton = gridButton(
			grid,
			"Attack",
			"Attack",
			W.text,
			if hasSkills then 2 else 1,
			if hasSkills then 0.42 else 0.12,
			if hasSkills then 0.58 else 0.88
		)
		attackButton.Activated:Connect(function()
			targeting = { kind = "attack", side = "enemy" }
			banner.Text = "Tap an enemy"
			highlight(actor.id)
			clearActions()
			outlineButton(actions, "Back", "Back", W.text, 99).Activated:Connect(function()
				showActions()
			end)
		end)
		table.insert(buttons, attackButton)
		if snapshot and #snapshot.items > 0 then
			local itemButton = gridButton(grid, "Item", "Item", W.second, 3, 0.5, 0.5, true)
			itemButton.Activated:Connect(function()
				showItems(actor)
			end)
			table.insert(buttons, itemButton)
		end
		local swap = if snapshot and actor.id == myId then snapshot.swap else nil
		if swap and #swap.options > 0 then
			local swapButton = gridButton(grid, "Swap", "Swap", W.third, 3, 0.08, 0.42, true)
			if swap.used then
				swapButton.TextTransparency = 0.6
				local edge = swapButton:FindFirstChildOfClass("UIStroke")
				if edge then
					edge.Transparency = 0.6
				end
			else
				swapButton.Activated:Connect(function()
					showSwap(actor, swap.options)
				end)
			end
			table.insert(buttons, swapButton)
		end
		for i, b in buttons do
			Theme.slideIn(b, Vector2.new(460, 0), (i - 1) * 0.05)
		end
	end

	sendPick = function(kind: string, skill: string?, target: string?, item: string?)
		local id = table.remove(pickQueue, 1)
		if id == nil then
			return
		end
		actionRemote:FireServer(id, { kind = kind, skill = skill, target = target, item = item })
		local actor = fighters[id]
		if kind == "skill" and actor then
			for _, def in actor.skills do
				if def.id == skill and def.timing then
					showRing(id, def.name) -- starts now, same moment the pick goes out
				end
			end
		end
		showActions()
	end

	-- The Victory (or knocked-out) screen's art. Lives under the buttons, cleared with the screen.
	local victory: Frame? = nil

	local function clearVictory()
		if victory then
			victory:Destroy()
			victory = nil
		end
		enemyRow.Visible = true
		turnStrip.Visible = true
		moveBanner.Visible = true
		partyList.Visible = true
	end

	-- CLEARED! on a slanted band, your XP, a LEVEL UP! stamp, and the loot as tickets (mockup "v2 Victory").
	local function showVictory(won: boolean, reward: Reward?)
		clearVictory()
		enemyRow.Visible = false
		turnStrip.Visible = false
		moveBanner.Visible = false
		partyList.Visible = not won
		local v = Instance.new("Frame")
		v.Name = "Victory"
		v.BackgroundTransparency = 1
		v.Size = UDim2.fromScale(1, 1)
		v.ZIndex = 8
		v.Parent = gui
		victory = v
		local band = Instance.new("Frame")
		band.Name = "Band"
		band.Position = UDim2.fromOffset(-20, 40)
		band.Size = UDim2.new(0.62, 0, 0, 92)
		band.Rotation = -8
		band.BackgroundColor3 = if won then W.main else STILLWATER
		band.BorderSizePixel = 0
		band.ZIndex = 8
		band.Parent = v
		local title = label(band, "Title", FONTS.Display, 80)
		title.Position = UDim2.fromOffset(40, 4)
		title.Size = UDim2.new(1, -50, 1, -4)
		title.TextScaled = true
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = W.bg
		title.Text = if won then "CLEARED!" else "KNOCKED OUT"
		title.ZIndex = 9
		Theme.stampIn(band)
		if not won or reward == nil then
			return
		end
		-- Your XP on a paper strip, filling up.
		local xpChip = Instance.new("Frame")
		xpChip.Name = "Xp"
		xpChip.Position = UDim2.fromOffset(20, 150)
		xpChip.Size = UDim2.new(0.42, 0, 0, 54)
		xpChip.Rotation = -3
		xpChip.BackgroundColor3 = W.text
		xpChip.BorderSizePixel = 0
		xpChip.ZIndex = 8
		xpChip.Parent = v
		local who = label(xpChip, "Who", FONTS.Display, 22)
		who.Position = UDim2.fromOffset(12, 4)
		who.Size = UDim2.new(0.6, 0, 0, 26)
		who.TextXAlignment = Enum.TextXAlignment.Left
		who.TextColor3 = W.bg
		who.Text = "YOU"
		who.ZIndex = 9
		local gain = label(xpChip, "Gain", FONTS.Display, 22)
		gain.AnchorPoint = Vector2.new(1, 0)
		gain.Position = UDim2.new(1, -12, 0, 4)
		gain.Size = UDim2.new(0.4, 0, 0, 26)
		gain.TextXAlignment = Enum.TextXAlignment.Right
		gain.TextColor3 = W.bg
		gain.Text = string.format("+%d XP", reward.xp)
		gain.ZIndex = 9
		local fill = bar(xpChip, 36, W.main)
		fill.ZIndex = 10
		fill.Size = UDim2.fromScale(0, 1)
		TweenService:Create(fill, TweenInfo.new(1, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, 1) })
			:Play()
		Theme.slideIn(xpChip, Vector2.new(-500, 0), 0.2)
		if reward.levelUp then
			task.delay(1.1, function()
				if victory ~= v then
					return
				end
				local stamp = label(v, "LevelUp", FONTS.Display, 30)
				stamp.Text = string.format("LEVEL %d!", reward.level)
				stamp.Position = UDim2.new(0.3, 0, 0, 190)
				stamp.Size = UDim2.fromOffset(190, 44)
				stamp.Rotation = 10
				stamp.BackgroundTransparency = 0
				stamp.BackgroundColor3 = W.third
				stamp.TextColor3 = W.bg
				stamp.ZIndex = 11
				outline(stamp, W.bg, 3)
				Theme.stampIn(stamp)
				if #reward.newSkills > 0 then
					local skills = label(v, "NewSkills", FONTS.Hand, 18)
					skills.Text = "new skill: " .. table.concat(reward.newSkills, ", ")
					skills.Position = UDim2.fromOffset(24, 234)
					skills.Size = UDim2.new(0.45, 0, 0, 24)
					skills.TextXAlignment = Enum.TextXAlignment.Left
					skills.TextColor3 = W.second
					skills.ZIndex = 9
				end
			end)
		end
		-- The loot, as tickets down the left under the XP.
		local tickets: { { text: string, color: Color3 } } = {}
		if reward.marks and reward.marks > 0 then
			table.insert(tickets, { text = string.format("%d Marks", reward.marks), color = W.third })
		end
		for _, drop in reward.drops or {} do
			table.insert(tickets, { text = drop, color = W.second })
		end
		if reward.gear then
			table.insert(tickets, { text = "New gear: " .. reward.gear, color = W.main })
		end
		if reward.bagFull and #reward.bagFull > 0 then
			table.insert(
				tickets,
				{ text = "Bag full: " .. table.concat(reward.bagFull, ", "), color = STILLWATER }
			)
		end
		for i, t in tickets do
			if i > 3 then
				break -- the phone screen fits three; the rest are already in your bag
			end
			local ticket = label(v, "Ticket", FONTS.Body, 18)
			ticket.Text = t.text
			ticket.Position = UDim2.new(0, 20 + (i - 1) * 6, 0, 266 + (i - 1) * 38)
			ticket.Size = UDim2.new(0.4, 0, 0, 34)
			ticket.Rotation = if i % 2 == 1 then -2 else 1.5
			ticket.BackgroundTransparency = 0
			ticket.BackgroundColor3 = t.color
			ticket.TextColor3 = W.bg
			ticket.TextXAlignment = Enum.TextXAlignment.Left
			ticket.TextTruncate = Enum.TextTruncate.AtEnd
			ticket.ZIndex = 9
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 12)
			pad.Parent = ticket
			Theme.slideIn(ticket, Vector2.new(-500, 0), 0.5 + i * 0.1)
		end
	end

	local function closeScreen()
		BattleView.close()
		showStage(false)
		clearActions()
		clearVictory()
		rewardLabel.Text = ""
		gui.Enabled = false
		-- After a night's last fight the Morning quiz is already open under this screen. It turns the
		-- prompts back on itself when it closes.
		ProximityPromptService.Enabled = player:GetAttribute("InQuiz") ~= true
		snapshot = nil
		banner.TextColor3 = PAPER
	end

	local showNextAsk: () -> ()

	local function showContinue()
		clearActions()
		actionButton(actions, "Continue", "Continue", W.main, 1).Activated:Connect(function()
			if #asks > 0 then
				rewardLabel.Text = ""
				showNextAsk()
			else
				closeScreen()
			end
		end)
	end

	-- A beaten enemy's Echo asks to join (Swap). Yes / Not now, then the usual Continue.
	showNextAsk = function()
		SoundController.play("echo_join")
		clearActions()
		local battleId, ask = asks[1].battle, asks[1].ask
		banner.TextColor3 = WEAK_COLOR
		banner.Text = ask.name .. " wants to join you!"
		local answered = false
		local function answer(accept: boolean)
			if answered then
				return
			end
			answered = true
			table.remove(asks, 1)
			joinRemote:FireServer(battleId, accept)
			banner.Text = if accept
				then string.format("%s joined you! (Lv %d)", ask.name, ask.level)
				else "Maybe next time, " .. ask.name .. "."
			showContinue()
		end
		local yes = actionButton(actions, "JoinYes", "Yes!", W.main, 1)
		yes.TextSize = 30
		yes.Activated:Connect(function()
			answer(true)
		end)
		outlineButton(actions, "JoinNo", "Not now", W.text, 2).Activated:Connect(function()
			answer(false)
		end)
	end

	local function finish(won: boolean, reward: Reward?)
		SoundController.play(SoundCues.forBattleEnd(won))
		BattleView.finish(won)
		if won and reward and reward.levelUp then
			task.delay(2.2, SoundController.play, "level_up")
		end
		clearActions()
		highlight(nil)
		banner.Text = if won then "" else "Knocked out... you'll get them next time."
		banner.TextColor3 = W.text
		rewardLabel.Text = ""
		timerLabel.Text = ""
		showVictory(won, reward)
		local ask = if won and reward then reward.joinAsk else nil
		if ask and snapshot then
			table.insert(asks, { battle = snapshot.id, ask = ask })
		end
		if #asks > 0 then
			showNextAsk()
		else
			showContinue()
		end
	end

	local function describe(e: Event): string?
		local actor = if e.actor then fighters[e.actor] else nil
		local name = if actor == nil then "" elseif actor.id == myId then "You" else actor.name
		if
			e.kind == "hit"
			or e.kind == "heal"
			or e.kind == "item"
			or e.kind == "refill"
			or e.kind == "delay"
			or e.kind == "mark"
		then
			return string.format("%s used %s!", name, e.skillName or "a skill")
		elseif e.kind == "encore" then
			if e.effect == "fizzle" then
				return name .. " used Encore, but nobody has used a skill yet. SP refunded."
			end
			return string.format("%s used Encore: %s!", name, e.skillName or "a skill")
		elseif e.kind == "remix" then
			if e.effect == "fizzle" then
				return name .. " used BPM, but no enemy has hit anyone yet. SP refunded."
			end
			return string.format("%s plays %s backwards!", name, e.skillName or "it")
		elseif e.kind == "chorus" then
			local target = if e.target == myId
				then "you"
				elseif e.target and fighters[e.target] then fighters[e.target].name
				else "a friend"
			return string.format("Singalong's chorus gives %s %d SP for joining in!", target, e.amount or 0)
		elseif e.kind == "fade" then
			return string.format(
				"%s fade%s out! Enemies can't find %s for now.",
				name,
				if name == "You" then "" else "s",
				if name == "You" then "you" else "them"
			)
		elseif e.kind == "baton" then
			local target = if e.target == myId
				then "You"
				elseif e.target and fighters[e.target] then fighters[e.target].name
				else "A friend"
			return string.format(
				"Shuffle passes the baton! %s %s next.",
				target,
				if target == "You" then "go" else "goes"
			)
		elseif e.kind == "cover" then
			local target = if e.target and fighters[e.target] then fighters[e.target].name else "a friend"
			local verb = if name == "You" then "stand" else "stands"
			return string.format("%s %s firm in front of %s! Laurel takes the hit.", name, verb, target)
		elseif e.kind == "light" then
			local target = if e.target == myId
				then "you"
				elseif e.target and fighters[e.target] then fighters[e.target].name
				else "a friend"
			return string.format("Footlight shines on %s! This turn hits harder.", target)
		elseif e.kind == "cheer" then
			local target = if e.target == myId
				then "You pop"
				elseif e.target and fighters[e.target] then fighters[e.target].name .. " pops"
				else "A friend pops"
			return string.format("Hooray cheers! %s right back up!", target)
		elseif e.kind == "perfectTen" then
			return "Perfect Ten holds up a 10! Every enemy falls over!"
		elseif e.kind == "erase" then
			return string.format("%s rubs out your crew's color! Your hits feel soft.", name)
		elseif e.kind == "voice" then
			return string.format('%s, from up on the lake: "%s"', e.skillName or "A friend", e.line or "")
		elseif e.kind == "recolor" then
			local target = if e.target == myId
				then "You find"
				elseif e.target and fighters[e.target] then fighters[e.target].name .. " finds"
				else "A friend finds"
			return target .. " their own color again!"
		elseif e.kind == "hype" then
			return string.format(
				"%s moved first! Fanfare hypes up the party: everyone hits harder this round!",
				name
			)
		elseif e.kind == "swap" then
			return string.format(
				"%s swapped to %s! (Lv %d)",
				name,
				e.skillName or "a new Echo",
				e.amount or 1
			)
		elseif e.kind == "rewind" then
			local target = if e.target then fighters[e.target] else nil
			local who = if target == nil then "" elseif target.id == myId then "your" else target.name .. "'s"
			return string.format("Bookmark flips back to %s page!", who)
		elseif e.kind == "ambush" then
			return if e.effect == "party"
				then "You got the jump on them! They sit out the first round."
				else "Caught from behind! They get a free hit."
		elseif e.kind == "noItem" then
			return name .. " reached for a snack, but the bag was empty."
		elseif e.kind == "guard" then
			return name .. " guards."
		elseif e.kind == "guardSp" then
			return string.format(
				"%s catch%s a breath. +%d SP",
				name,
				if name == "You" then "" else "es",
				e.amount or 0
			)
		elseif e.kind == "getUp" then
			return name .. " gets back up."
		end
		return nil
	end

	local function playEvent(e: Event)
		SoundController.play(SoundCues.forBattleEvent(e))
		BattleView.play(e)
		local text = describe(e)
		if text then
			banner.Text = text
		end
		local target = if e.target then fighters[e.target] else nil
		if e.kind == "hit" and target then
			target.hp = math.max(0, target.hp - (e.amount or 0))
			if e.knockdown then
				target.down = true
			end
			refreshCard(target)
			if e.affinity == "null" then
				popup(target.id, "Blocked", PAPER)
			else
				popup(target.id, "-" .. tostring(e.amount), PAPER)
			end
			if e.affinity == "weak" then
				task.delay(0.15, function()
					popup(target.id, "WEAK!", WEAK_COLOR)
				end)
			elseif e.affinity == "resist" then
				task.delay(0.15, function()
					popup(target.id, "Resist", DIM)
				end)
			end
			if e.punish then
				task.delay(0.3, function()
					popup(target.id, "x2!", PUNISH_COLOR)
				end)
			end
			if e.timing then
				task.delay(0.2, function()
					popup(target.id, "NICE!", TIMING_COLOR)
				end)
			end
			if e.crit then
				task.delay(0.3, function()
					popup(target.id, "CRIT!", STYLE_COLOR)
				end)
				local actor = if e.actor then fighters[e.actor] else nil
				if actor and (actor.style or 0) > 0 then
					actor.style = 0 -- Drip spent his stacks
					refreshCard(actor)
				end
			end
		elseif e.kind == "delay" and target then
			-- "now": sent to the back of this round. "next": goes last next round, so it keeps a LATE tag.
			target.delayed = e.effect == "next"
			refreshCard(target)
			popup(target.id, if e.effect == "next" then "LATE!" else "TO THE BACK!", LATE_COLOR)
		elseif e.kind == "mark" and target then
			target.marked = true
			refreshCard(target)
			popup(target.id, "BOOKMARKED", MARK_COLOR)
		elseif e.kind == "rewind" and target then
			target.hp = math.min(target.maxHp, target.hp + (e.amount or 0))
			target.down = false
			target.marked = false
			refreshCard(target)
			popup(target.id, "REWIND +" .. tostring(e.amount), MARK_COLOR)
		elseif e.kind == "fade" and e.actor and fighters[e.actor] then
			fighters[e.actor].faded = true
			refreshCard(fighters[e.actor])
			popup(e.actor, "FADED", FADE_COLOR)
		elseif e.kind == "baton" and e.target then
			popup(e.target, "YOUR GO!", BATON_COLOR)
		elseif e.kind == "cover" and e.actor then
			popup(e.actor, "STAND FIRM!", COVER_COLOR)
		elseif e.kind == "hype" then
			for id, f in fighters do
				if f.side == "party" then
					popup(id, "HYPED!", HYPE_COLOR)
				end
			end
		elseif e.kind == "swap" and e.actor then
			popup(e.actor, "SWAP!", Theme.Colors.Day)
		elseif e.kind == "remix" and e.actor then
			popup(e.actor, if e.effect == "fizzle" then "NOTHING RECORDED" else "REMIX!", REMIX_COLOR)
		elseif e.kind == "encore" and e.actor then
			popup(e.actor, if e.effect == "fizzle" then "NOTHING TO REPEAT" else "ENCORE!", ENCORE_COLOR)
		elseif e.kind == "style" and e.actor and fighters[e.actor] then
			local f = fighters[e.actor]
			f.style = e.amount
			refreshCard(f)
			popup(f.id, if (e.amount or 0) >= STYLE_MAX then "STYLE MAX!" else "STYLE +1", STYLE_COLOR)
		elseif e.kind == "secondDraft" and e.target then
			-- Second Draft: someone who'd have been knocked out hangs on at 1 HP.
			if target then
				target.hp = 1
				refreshCard(target)
			end
			popup(e.target, "SECOND DRAFT!", STYLE_COLOR)
		elseif e.kind == "light" and e.target then
			popup(e.target, "SPOTLIGHT!", HYPE_COLOR)
		elseif e.kind == "cheer" and target then
			target.hp = e.amount or 1
			target.down = false
			refreshCard(target)
			popup(target.id, "HOORAY!", HYPE_COLOR)
		elseif e.kind == "erase" then
			for id, f in fighters do
				if f.side == "party" then
					f.erased = true
					refreshCard(f)
					popup(id, "ERASED", ERASE_COLOR)
				end
			end
		elseif (e.kind == "voice" or e.kind == "recolor") and target then
			if e.effect == "heal" then
				target.hp = math.min(target.maxHp, target.hp + (e.amount or 0))
				popup(target.id, "+" .. tostring(e.amount or 0), HP_COLOR)
			else
				target.erased = false
				popup(target.id, "COLOR BACK!", VOICE_COLOR)
			end
			refreshCard(target)
		elseif e.kind == "perfectTen" then
			for id, f in fighters do
				if f.side == "enemy" and f.hp > 0 then
					f.down = true
					refreshCard(f)
					popup(id, "10!", STYLE_COLOR)
				end
			end
		elseif e.kind == "rest" and e.actor then
			-- Overtime: guarding built a Rest stack (her next skill hits harder).
			popup(e.actor, if (e.amount or 0) >= 3 then "FULLY RESTED!" else "REST +1", STYLE_COLOR)
		elseif e.kind == "heal" and target then
			target.hp = math.min(target.maxHp, target.hp + (e.amount or 0))
			refreshCard(target)
			popup(target.id, "+" .. tostring(e.amount), HP_COLOR)
		elseif (e.kind == "chorus" or e.kind == "refill" or e.kind == "guardSp") and target then
			target.sp = math.min(target.maxSp, target.sp + (e.amount or 0))
			refreshCard(target)
			popup(target.id, "+" .. tostring(e.amount) .. " SP", Theme.Colors.Quiz)
		elseif e.kind == "item" and target then
			if e.effect == "sp" then
				target.sp = math.min(target.maxSp, target.sp + (e.amount or 0))
				popup(target.id, "+" .. tostring(e.amount) .. " SP", Theme.Colors.Quiz)
			else
				target.hp = math.min(target.maxHp, target.hp + (e.amount or 0))
				popup(target.id, "+" .. tostring(e.amount), HP_COLOR)
			end
			refreshCard(target)
		elseif e.kind == "getUp" and e.actor and fighters[e.actor] then
			fighters[e.actor].down = false
			refreshCard(fighters[e.actor])
		elseif e.kind == "defeated" and target then
			target.hp = 0
			refreshCard(target)
		elseif e.kind == "rush" then
			local crew: { FighterView } = {}
			for _, f in fighters do
				if f.side == "party" and f.hp > 0 then
					table.insert(crew, f)
				end
			end
			table.sort(crew, function(x, y)
				if (x.id == myId) ~= (y.id == myId) then
					return x.id == myId -- you first
				end
				return x.name < y.name
			end)
			banner.Text = "RUSH!"
			SoundController.play("rush")
			rushSplash(crew)
		elseif e.kind == "oneMore" and e.actor then
			banner.Text = "ONE MORE!"
			banner.TextColor3 = ONE_MORE_COLOR
			popup(e.actor, "ONE MORE!", ONE_MORE_COLOR)
		end
		if e.kind ~= "oneMore" then
			banner.TextColor3 = PAPER
		end
	end

	-- NEXT: who's likely to move next round, as small slanted chips (you in the main color, Collectors grey).
	local function showTurnOrder(order: { string }?)
		for _, child in turnStrip:GetChildren() do
			if child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		if order == nil or #order == 0 then
			return
		end
		local head = label(turnStrip, "Next", FONTS.Hand, 16)
		head.Text = "NEXT"
		head.Size = UDim2.fromOffset(46, 26)
		head.TextColor3 = W.text
		head.LayoutOrder = 0
		for i, id in order do
			if i > 5 then
				break
			end
			local f = fighters[id]
			if f then
				local chip = label(turnStrip, "Chip", FONTS.Body, 16)
				chip.LayoutOrder = i
				chip.Text = if id == myId then "YOU" else string.upper(f.name)
				chip.Size = UDim2.fromOffset(0, 26)
				chip.AutomaticSize = Enum.AutomaticSize.X
				chip.BackgroundTransparency = 0
				chip.BackgroundColor3 = if id == myId then W.main elseif f.rare then STILLWATER else W.text
				chip.TextColor3 = W.bg
				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 8)
				pad.PaddingRight = UDim.new(0, 8)
				pad.Parent = chip
			end
		end
	end

	local function apply(s: Snapshot)
		if s.phase == "cancelled" then
			-- The run ended under us (the host left): just close the screen, unless an Echo is still asking.
			closeRing()
			closeScreen()
			if #asks > 0 then
				pickQueue = {}
				highlight(nil)
				timerLabel.Text = ""
				gui.Enabled = true
				ProximityPromptService.Enabled = false
				showNextAsk()
			end
			return
		end
		-- A new battle id means a new fight, even if the last Victory screen is still up.
		local fresh = snapshot == nil or (snapshot :: Snapshot).id ~= s.id
		snapshot = s
		myId = s.you
		-- The server's clock has been running since it sent this, not since the round finished playing.
		deadline = (s.receivedAt or os.clock()) + s.secondsLeft
		if fresh then
			rewardLabel.Text = ""
			clearVictory()
			-- Paint the screen in this Underside world's colors.
			local worldId = if player:GetAttribute("InUnderside") == true
				then player:GetAttribute("UndersideWorld")
				else 1
			setWorld(worldId)
			repaint()
			-- The fight plays out on a 3D stage behind the HUD. If it can't build, keep the plain backdrop.
			showStage(BattleView.open(s.fighters :: any, tonumber(worldId) or 1))
			fighters = {}
			for _, f in s.fighters do
				fighters[f.id] = table.clone(f)
			end
			buildCards(s.fighters)
			gui.Enabled = true
			ProximityPromptService.Enabled = false
		end
		-- Play the round out before showing the new state.
		clearActions()
		pickQueue = {}
		for _, e in s.events do
			local seconds = BattlePace.seconds(e.kind)
			if seconds > 0 then
				playEvent(e)
				task.wait(seconds)
			end
		end
		for _, f in s.fighters do
			fighters[f.id] = table.clone(f)
			refreshCard(f)
		end
		BattleView.settle(s.fighters :: any)
		roundLabel.Text = "round " .. s.round
		if s.score then -- Perfect Ten is counting hits
			roundLabel.Text ..= string.format(" · score %d/10", s.score)
		end
		showTurnOrder(s.turnOrder)
		if s.phase == "won" or s.phase == "lost" then
			finish(s.phase == "won", s.reward)
			return
		end
		pickQueue = table.clone(s.waitingOn)
		showActions()
	end

	local function pump()
		if playing then
			return
		end
		playing = true
		while #queue > 0 do
			apply(table.remove(queue, 1) :: Snapshot)
		end
		playing = false
	end

	updateRemote.OnClientEvent:Connect(function(s: Snapshot)
		s.receivedAt = os.clock()
		table.insert(queue, s)
		task.spawn(pump)
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			if gui.Enabled and snapshot and (snapshot.phase == "choosing" or snapshot.phase == "oneMore") then
				local left = math.ceil(deadline - os.clock())
				timerLabel.Text = tostring(math.clamp(left, 0, CombatMath.TURN_TIMER_SECONDS))
			end
		end
	end)

	requestRemote:FireServer()
end

return BattleHud
