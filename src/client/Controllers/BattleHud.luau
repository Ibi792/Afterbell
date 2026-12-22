--!strict
-- Battle screen. The server (CombatService) sends a snapshot plus the events since last time.
-- This plays the events (damage numbers, WEAK, ONE MORE), then lets the player pick for each party
-- member who's waiting, from a 2 x 3 grid: Attack, Skill, Item, Guard, Swap. Actions that need a target
-- ask you to tap one. Swap (when you own more than one Echo) opens a picker; it's free once per turn and
-- you still pick an action after.
-- The server checks every pick; this screen never decides anything.
-- Timing tap: picking a skill marked `timing` shows a shrinking ring. Tap anywhere when it meets the
-- circle. The server judges the tap (Logic/TimingTap); a good one shows NICE! on the hit.
-- Phone layout (landscape): enemies across the top, party bottom-left, actions bottom-right.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)
local SoundCues = require(ReplicatedStorage.Shared.Logic.SoundCues)
local TimingTap = require(ReplicatedStorage.Shared.Logic.TimingTap)
local BattlePace = require(ReplicatedStorage.Shared.Logic.BattlePace)
local CombatMath = require(ReplicatedStorage.Shared.Logic.CombatMath)

local BattleHud = {}

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper
local BUTTON = Theme.Colors.Button
local DIM = Theme.Colors.Dim
local HP_COLOR = Theme.Colors.Right
local WEAK_COLOR = Theme.Colors.Talk
local ONE_MORE_COLOR = Theme.Colors.Night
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
local TIMING_COLOR = Theme.Colors.Talk -- the timing tap ring and NICE! popup
local RING_TARGET = 150 -- the circle you're aiming for, in pixels
local RING_START = 3 -- the ring starts this many times bigger than the target

local ACTION_HEIGHT = 60
local ACTION_WIDTH = 220
local ENEMY_WIDTH = 150
local ENEMY_HEIGHT = 92
local PARTY_ROW = 50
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
	weak: string?, -- Grandpa Joe's scout perk: "Frost, Blaze"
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
}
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
	items: { ItemView },
	fighters: { FighterView },
	reward: Reward?, -- only on a win: your XP and any level-up
	swap: SwapView?, -- only when you own more than one Echo
	events: { Event },
}

type Card = {
	frame: GuiObject,
	hpFill: Frame,
	spFill: Frame?,
	status: TextLabel,
	weak: TextLabel?, -- enemies only: Grandpa Joe's scout perk
	numbers: TextLabel?,
}

local corner = Theme.corner

local function label(parent: Instance, name: string, font: Enum.Font, size: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = font
	l.TextSize = size
	l.TextColor3 = PAPER
	l.Parent = parent
	return l
end

local function bar(parent: Instance, y: number, color: Color3): Frame
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.new(0, 8, 0, y)
	track.Size = UDim2.new(1, -16, 0, 8)
	track.BackgroundColor3 = DIM
	track.BorderSizePixel = 0
	track.Parent = parent
	corner(track, 4)
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 4)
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
	b.BackgroundColor3 = color
	b.Font = Theme.Fonts.Title
	b.TextSize = 22
	b.TextColor3 = PAPER
	b.Text = text
	b.Parent = parent
	corner(b, Theme.Radius.Medium)
	return b
end

-- The main action menu: a 2 x 3 grid with the most used buttons nearest the right thumb.
-- Cells are { column, row }, both from 1; row 3 is the bottom.
local GRID_GAP = 8
local function gridButton(
	grid: Frame,
	name: string,
	text: string,
	color: Color3,
	cell: { number }
): TextButton
	local b = actionButton(grid, name, text, color, 0)
	b.Size = UDim2.new(0.5, -GRID_GAP / 2, 0, ACTION_HEIGHT)
	b.Position = UDim2.new(
		(cell[1] - 1) * 0.5,
		(cell[1] - 1) * GRID_GAP / 2,
		0,
		(cell[2] - 1) * (ACTION_HEIGHT + GRID_GAP)
	)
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
	backdrop.BackgroundColor3 = Color3.fromRGB(30, 18, 50)
	backdrop.BackgroundTransparency = 0.08
	backdrop.Parent = gui

	local roundLabel = label(gui, "Round", Theme.Fonts.Title, 20)
	roundLabel.Position = UDim2.new(0, 16, 0, 10)
	roundLabel.Size = UDim2.new(0, 230, 0, 30)
	roundLabel.TextXAlignment = Enum.TextXAlignment.Left

	local timerLabel = label(gui, "Timer", Theme.Fonts.Title, 24)
	timerLabel.AnchorPoint = Vector2.new(1, 0)
	timerLabel.Position = UDim2.new(1, -16, 0, 10)
	timerLabel.Size = UDim2.new(0, 100, 0, 30)
	timerLabel.TextXAlignment = Enum.TextXAlignment.Right

	local enemyRow = Instance.new("Frame")
	enemyRow.Name = "Enemies"
	enemyRow.BackgroundTransparency = 1
	enemyRow.Position = UDim2.new(0, 0, 0, 46)
	enemyRow.Size = UDim2.new(1, 0, 0, ENEMY_HEIGHT)
	enemyRow.Parent = gui
	local enemyLayout = Instance.new("UIListLayout")
	enemyLayout.FillDirection = Enum.FillDirection.Horizontal
	enemyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	enemyLayout.Padding = UDim.new(0, 12)
	enemyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	enemyLayout.Parent = enemyRow

	-- One line of story text in the middle: "Party Popper used Pop!", "Tap an enemy", ...
	local banner = label(gui, "Banner", Theme.Fonts.Title, 22)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 46 + ENEMY_HEIGHT + 10)
	banner.Size = UDim2.new(1, -32, 0, 30)
	banner.TextWrapped = true

	-- Under the banner after a win: "+34 XP", "Level 3! New skill: Feedback".
	local rewardLabel = label(gui, "Reward", Theme.Fonts.Bold, 18)
	rewardLabel.AnchorPoint = Vector2.new(0.5, 0)
	rewardLabel.Position = UDim2.new(0.5, 0, 0, 46 + ENEMY_HEIGHT + 44)
	rewardLabel.Size = UDim2.new(1, -32, 0, 56)
	rewardLabel.TextScaled = true -- shrinks a little when there's XP, Marks, snacks and a level up to show
	local rewardMax = Instance.new("UITextSizeConstraint")
	rewardMax.MaxTextSize = 18
	rewardMax.MinTextSize = 12
	rewardMax.Parent = rewardLabel
	rewardLabel.TextWrapped = true
	rewardLabel.TextYAlignment = Enum.TextYAlignment.Top
	rewardLabel.Text = ""

	local partyList = Instance.new("Frame")
	partyList.Name = "Party"
	partyList.BackgroundTransparency = 1
	partyList.AnchorPoint = Vector2.new(0, 1)
	partyList.Position = UDim2.new(0, 16, 1, -16)
	partyList.Size = UDim2.new(0.4, 0, 0, 0)
	partyList.AutomaticSize = Enum.AutomaticSize.Y
	partyList.Parent = gui
	local partyWidth = Instance.new("UISizeConstraint")
	partyWidth.MaxSize = Vector2.new(280, math.huge)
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
	actions.Position = UDim2.new(1, -16, 1, -16)
	actions.Size = UDim2.new(0, ACTION_WIDTH, 1, -(46 + ENEMY_HEIGHT + 56))
	actions.CanvasSize = UDim2.new()
	actions.AutomaticCanvasSize = Enum.AutomaticSize.Y
	actions.ScrollBarThickness = 4
	actions.Parent = gui
	local actionsLayout = Instance.new("UIListLayout")
	actionsLayout.Padding = UDim.new(0, 8)
	actionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	actionsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	actionsLayout.Parent = actions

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
		local pop = label(gui, "Popup", Theme.Fonts.Title, 30)
		pop.Text = text
		pop.TextColor3 = color
		pop.TextStrokeTransparency = 0.3
		pop.AnchorPoint = Vector2.new(0.5, 0.5)
		local abs = card.frame.AbsolutePosition
		local size = card.frame.AbsoluteSize
		pop.Position = UDim2.fromOffset(abs.X + size.X / 2, abs.Y + size.Y / 2)
		pop.Size = UDim2.fromOffset(200, 40)
		pop.ZIndex = 5
		local tween =
			TweenService:Create(pop, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = pop.Position - UDim2.fromOffset(0, 40),
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			})
		tween:Play()
		task.delay(1, function()
			pop:Destroy()
		end)
	end

	local function rushSplash(crew: { string })
		local splash = Instance.new("Frame")
		splash.Name = "RushSplash"
		splash.BackgroundTransparency = 1
		splash.Size = UDim2.fromScale(1, 1)
		splash.ZIndex = 10
		splash.Parent = gui

		-- The pose: a slanted band across the screen with everyone's names.
		local band = Instance.new("Frame")
		band.AnchorPoint = Vector2.new(0.5, 0.5)
		band.Position = UDim2.fromScale(0.5, 0.55)
		band.Size = UDim2.new(1.4, 0, 0, 120)
		band.Rotation = -8
		band.BackgroundColor3 = ONE_MORE_COLOR
		band.BorderSizePixel = 0
		band.ZIndex = 10
		band.Parent = splash
		local title = label(band, "Title", Theme.Fonts.Title, 48)
		title.Size = UDim2.new(1, 0, 0, 64)
		title.Text = "ALL OUT RUSH!"
		title.TextColor3 = WEAK_COLOR
		title.TextStrokeTransparency = 0
		title.ZIndex = 11
		local names = label(band, "Crew", Theme.Fonts.Bold, 22)
		names.Position = UDim2.new(0, 0, 0, 66)
		names.Size = UDim2.new(1, 0, 0, 40)
		names.Text = table.concat(crew, " + ")
		names.ZIndex = 11
		local scale = Instance.new("UIScale")
		scale.Scale = 0.2
		scale.Parent = band
		TweenService
			:Create(
				scale,
				TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
			:Play()

		-- Sound-effect words popping over the enemy row.
		local rng = Random.new()
		for i = 1, 6 do
			task.delay(0.12 * i, function()
				if splash.Parent == nil then
					return
				end
				local word = label(splash, "Sfx", Theme.Fonts.Title, rng:NextInteger(30, 46))
				word.Text = RUSH_WORDS[rng:NextInteger(1, #RUSH_WORDS)]
				word.TextColor3 = if i % 2 == 0 then WEAK_COLOR else PAPER
				word.TextStrokeTransparency = 0
				word.AnchorPoint = Vector2.new(0.5, 0.5)
				word.Position =
					UDim2.new(rng:NextNumber(0.15, 0.85), 0, 0, 46 + rng:NextInteger(10, ENEMY_HEIGHT))
				word.Size = UDim2.fromOffset(220, 60)
				word.Rotation = rng:NextInteger(-20, 20)
				word.ZIndex = 12
				local pop = Instance.new("UIScale")
				pop.Scale = 0.3
				pop.Parent = word
				TweenService:Create(
					pop,
					TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{ Scale = 1 }
				):Play()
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
			card.numbers.Text = string.format("HP %d  SP %d", f.hp, f.sp)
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
		elseif (f.style or 0) >= STYLE_MAX then
			status = "STYLE MAX"
		elseif (f.style or 0) > 0 then
			status = "STYLE " .. tostring(f.style)
		end
		if card.weak then
			card.weak.Text = if f.weak then "Weak to " .. f.weak else ""
		end
		card.status.Text = status
		card.status.TextColor3 = if string.sub(status, 1, 5) == "STYLE" then STYLE_COLOR else WEAK_COLOR
		card.frame.BackgroundTransparency = if f.hp <= 0 then 0.6 else 0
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
		local enemyOrder, partyOrder = 0, 0
		for _, f in list do
			local isEnemy = f.side == "enemy"
			local frame = Instance.new("TextButton")
			frame.Name = f.id
			frame.Text = ""
			frame.AutoButtonColor = false
			frame.BackgroundColor3 = if isEnemy then PAPER else INK
			corner(frame, Theme.Radius.Medium)
			local name = label(frame, "Name", Theme.Fonts.Bold, if isEnemy then 17 else 16)
			name.TextColor3 = if isEnemy then INK else PAPER
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Position = UDim2.new(0, 8, 0, 4)
			name.Size = UDim2.new(1, -60, 0, 22)
			name.TextTruncate = Enum.TextTruncate.AtEnd
			name.Text = if f.id == myId then "You" else f.name
			local status = label(frame, "Status", Theme.Fonts.Title, 14)
			status.TextColor3 = WEAK_COLOR
			status.AnchorPoint = Vector2.new(1, 0)
			status.Position = UDim2.new(1, -8, 0, 4)
			status.Size = UDim2.new(0, 56, 0, 22)
			status.TextXAlignment = Enum.TextXAlignment.Right
			local card: Card
			if isEnemy then
				enemyOrder += 1
				frame.LayoutOrder = enemyOrder
				frame.Size = UDim2.fromOffset(ENEMY_WIDTH, ENEMY_HEIGHT)
				local weak = label(frame, "Weak", Theme.Fonts.Body, 12)
				weak.TextColor3 = INK
				weak.TextXAlignment = Enum.TextXAlignment.Left
				weak.Position = UDim2.new(0, 8, 0, 26)
				weak.Size = UDim2.new(1, -16, 0, 14)
				weak.TextTruncate = Enum.TextTruncate.AtEnd
				weak.Text = ""
				card = {
					frame = frame,
					hpFill = bar(frame, ENEMY_HEIGHT - 20, HP_COLOR),
					status = status,
					weak = weak,
				}
				frame.Parent = enemyRow
			else
				partyOrder += 1
				frame.LayoutOrder = partyOrder
				frame.Size = UDim2.new(1, 0, 0, PARTY_ROW)
				local numbers = label(frame, "Numbers", Theme.Fonts.Body, 13)
				numbers.Position = UDim2.new(0, 8, 0, 24)
				numbers.Size = UDim2.new(1, -16, 0, 12)
				numbers.TextXAlignment = Enum.TextXAlignment.Left
				card = {
					frame = frame,
					hpFill = bar(frame, PARTY_ROW - 12, HP_COLOR),
					spFill = nil,
					status = status,
					numbers = numbers,
				}
				frame.Parent = partyList
			end
			frame.Activated:Connect(function()
				onCardTapped(f.id)
			end)
			cards[f.id] = card
		end
	end

	local function highlight(id: string?)
		for fid, card in cards do
			local stroke = card.frame:FindFirstChildOfClass("UIStroke")
			if stroke == nil then
				stroke = Instance.new("UIStroke")
				stroke.Thickness = 3
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Parent = card.frame
			end
			local s = stroke :: UIStroke
			local f = fighters[fid]
			local isTarget = targeting ~= nil
				and f ~= nil
				and f.hp > 0
				and f.side == targeting.side
				and fid ~= targeting.skip
			s.Color = if isTarget then WEAK_COLOR else PAPER
			s.Enabled = isTarget or fid == id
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
						actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
							targeting = nil
							showSkills(actor)
						end)
					end
				end)
			end
		end
		actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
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
				actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
					targeting = nil
					showItems(actor)
				end)
			end)
		end
		actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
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
		actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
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
				then "Waiting..."
				else ""
			return
		end
		local who = if actor.id == myId then "You" else actor.name
		local isOneMore = snapshot ~= nil and snapshot.phase == "oneMore"
		banner.Text = if isOneMore then "ONE MORE! " .. who .. ", go again" else who .. ": pick an action"
		highlight(actor.id)
		if isOneMore and snapshot and snapshot.canRush then
			banner.Text = "Everyone's down! RUSH?"
			local rushButton = actionButton(actions, "Rush", "RUSH!", WEAK_COLOR, 0)
			rushButton.TextColor3 = INK
			rushButton.TextSize = 28
			rushButton.Activated:Connect(function()
				sendPick("rush", nil, nil)
			end)
		end
		local grid = Instance.new("Frame")
		grid.Name = "Grid"
		grid.LayoutOrder = 1
		grid.BackgroundTransparency = 1
		grid.Size = UDim2.new(1, 0, 0, ACTION_HEIGHT * 3 + GRID_GAP * 2)
		grid.Parent = actions
		gridButton(grid, "Guard", "Guard", BUTTON, { 1, 3 }).Activated:Connect(function()
			sendPick("guard", nil, nil)
		end)
		if snapshot and #snapshot.items > 0 then
			gridButton(grid, "Item", "Item", HP_COLOR, { 1, 2 }).Activated:Connect(function()
				showItems(actor)
			end)
		end
		if #actor.skills > 0 then
			gridButton(grid, "Skill", "Skill", Theme.Colors.Night, { 2, 2 }).Activated:Connect(function()
				showSkills(actor)
			end)
		end
		local swap = if snapshot and actor.id == myId then snapshot.swap else nil
		if swap and #swap.options > 0 then
			local swapButton = gridButton(grid, "Swap", "Swap", Theme.Colors.Day, { 1, 1 })
			if swap.used then
				swapButton.AutoButtonColor = false
				swapButton.BackgroundTransparency = 0.6
			else
				swapButton.Activated:Connect(function()
					showSwap(actor, swap.options)
				end)
			end
		end
		gridButton(grid, "Attack", "Attack", Theme.Colors.Wrong, { 2, 3 }).Activated:Connect(function()
			targeting = { kind = "attack", side = "enemy" }
			banner.Text = "Tap an enemy"
			highlight(actor.id)
			clearActions()
			actionButton(actions, "Back", "Back", BUTTON, 99).Activated:Connect(function()
				showActions()
			end)
		end)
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

	local function rewardText(reward: Reward?): string
		if reward == nil then
			return ""
		end
		local text = string.format("+%d XP", reward.xp)
		if reward.marks and reward.marks > 0 then
			text ..= string.format(" · +%d Marks", reward.marks)
		end
		if reward.drops and #reward.drops > 0 then
			text ..= "\nFound: " .. table.concat(reward.drops, ", ")
		end
		if reward.bagFull and #reward.bagFull > 0 then
			text ..= "\nBag full, left behind: " .. table.concat(reward.bagFull, ", ")
		end
		if reward.gear then
			text ..= "\nNew gear: " .. reward.gear .. "!"
		end
		if reward.levelUp then
			text ..= string.format("\nLevel %d!", reward.level)
			if #reward.newSkills > 0 then
				text ..= " New skill: " .. table.concat(reward.newSkills, ", ")
			end
		end
		return text
	end

	local function closeScreen()
		clearActions()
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
		actionButton(actions, "Continue", "Continue", Theme.Colors.Day, 1).Activated:Connect(function()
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
		local yes = actionButton(actions, "JoinYes", "Yes!", WEAK_COLOR, 1)
		yes.TextColor3 = INK
		yes.Activated:Connect(function()
			answer(true)
		end)
		actionButton(actions, "JoinNo", "Not now", BUTTON, 2).Activated:Connect(function()
			answer(false)
		end)
	end

	local function finish(won: boolean, reward: Reward?)
		SoundController.play(SoundCues.forBattleEnd(won))
		if won and reward and reward.levelUp then
			task.delay(2.2, SoundController.play, "level_up")
		end
		clearActions()
		highlight(nil)
		banner.Text = if won then "Victory!" else "Knocked out... you'll get them next time."
		banner.TextColor3 = if won then WEAK_COLOR else PAPER
		rewardLabel.Text = if won then rewardText(reward) else ""
		timerLabel.Text = ""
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
			local crew = {}
			for _, f in fighters do
				if f.side == "party" and f.hp > 0 then
					table.insert(crew, if f.id == myId then "You" else f.name)
				end
			end
			table.sort(crew)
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
		roundLabel.Text = "Round " .. s.round
		if s.score then -- Perfect Ten is counting hits
			roundLabel.Text ..= string.format(" · Score %d/10", s.score)
		end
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
