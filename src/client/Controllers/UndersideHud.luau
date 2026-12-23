--!strict
-- Underside HUD: which floor you're on, short notices ("Found a Juice Box!"), and a Head home button
-- bottom-right (where the calendar's Next button sits in the hub). The server sends UndersideState:
-- { floor, host, notice? } while you're in a run, and nil (plus a goodbye notice) when you leave.
-- Notices wait while a battle or the Morning quiz covers the screen, so "You beat ..." isn't missed.
-- Notebook Riot v2, in the night colors of the world you're in (Theme.world): the floor on a slanted
-- banner top left, notices as tilted neon strips, and HEAD HOME as an outlined cut strip bottom right.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local SoundController = require(script.Parent.SoundController)

local UndersideHud = {}

local NOTICE_SECONDS = 4

function UndersideHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local stateRemote = remotes:WaitForChild("UndersideState") :: RemoteEvent
	local leaveRemote = remotes:WaitForChild("LeaveUnderside") :: RemoteEvent
	local requestRemote = remotes:WaitForChild("RequestUnderside") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "UndersideHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	local FONTS = Theme.Riot.Fonts
	local W = Theme.world(1)

	local floorLabel = Instance.new("TextLabel")
	floorLabel.Name = "Floor"
	floorLabel.Position = UDim2.new(0, -12, 0, 30)
	floorLabel.Size = UDim2.new(0, 280, 0, 46)
	floorLabel.Rotation = -Theme.Riot.Slant
	floorLabel.BackgroundColor3 = W.main
	floorLabel.BorderSizePixel = 0
	floorLabel.Font = FONTS.Display
	floorLabel.TextColor3 = W.bg
	floorLabel.TextScaled = true
	floorLabel.TextXAlignment = Enum.TextXAlignment.Left
	floorLabel.Visible = false
	floorLabel.Parent = gui
	local floorPad = Instance.new("UIPadding")
	floorPad.PaddingLeft = UDim.new(0, 28)
	floorPad.PaddingRight = UDim.new(0, 12)
	floorPad.PaddingTop = UDim.new(0, 6)
	floorPad.PaddingBottom = UDim.new(0, 4)
	floorPad.Parent = floorLabel

	local notice = Instance.new("TextLabel")
	notice.Name = "Notice"
	notice.AnchorPoint = Vector2.new(0.5, 0)
	notice.Position = UDim2.new(0.5, 0, 0, 120)
	notice.Size = UDim2.new(1, -40, 0, 0)
	notice.AutomaticSize = Enum.AutomaticSize.Y
	notice.BackgroundColor3 = W.bg
	notice.BackgroundTransparency = 0.05
	notice.BorderSizePixel = 0
	notice.Rotation = -2
	notice.Font = FONTS.Body
	notice.TextColor3 = W.text
	notice.TextSize = 18
	notice.TextWrapped = true
	notice.Visible = false
	notice.Parent = gui
	local noticeEdge = Instance.new("UIStroke")
	noticeEdge.Color = W.second
	noticeEdge.Thickness = 3
	noticeEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	noticeEdge.Parent = notice
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = notice
	local noticeWidth = Instance.new("UISizeConstraint")
	noticeWidth.MaxSize = Vector2.new(460, math.huge)
	noticeWidth.Parent = notice

	local leave = Instance.new("TextButton")
	leave.Name = "LeaveButton"
	leave.AnchorPoint = Vector2.new(1, 1)
	leave.Position = UDim2.new(1, -20, 1, -20)
	leave.Size = UDim2.new(0, 210, 0, 64)
	leave.Rotation = -5
	leave.AutoButtonColor = false
	leave.BackgroundColor3 = W.bg
	leave.BorderSizePixel = 0
	leave.Font = FONTS.Display
	leave.TextColor3 = W.text
	leave.TextSize = 24
	leave.Text = "HEAD HOME"
	leave.Visible = false
	leave.Parent = gui
	local leaveEdge = Instance.new("UIStroke")
	leaveEdge.Color = W.text
	leaveEdge.Thickness = 3
	leaveEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	leaveEdge.Parent = leave
	Theme.stampOnTap(leave)

	local armed = false

	-- Paints everything in the colors of the world you're in.
	local function paint()
		W = Theme.world(player:GetAttribute("UndersideWorld"))
		floorLabel.BackgroundColor3 = W.main
		floorLabel.TextColor3 = W.bg
		notice.BackgroundColor3 = W.bg
		notice.TextColor3 = W.text
		noticeEdge.Color = W.second
		leave.BackgroundColor3 = if armed then W.third else W.bg
		leave.TextColor3 = if armed then W.bg else W.text
		leaveEdge.Color = W.text
	end
	player:GetAttributeChangedSignal("UndersideWorld"):Connect(paint)

	-- Two taps so nobody bails by accident: the first asks, the second leaves.
	local hostRun = true
	leave.Activated:Connect(function()
		if armed then
			armed = false
			leaveRemote:FireServer()
			return
		end
		armed = true
		leave.Text = if hostRun then "SURE? ENDS THE NIGHT" else "SURE? TAP AGAIN"
		paint()
		task.delay(3, function()
			if armed then
				armed = false
				leave.Text = "HEAD HOME"
				paint()
			end
		end)
	end)

	-- A battle (its Victory screen included) or the quiz is covering the notice.
	local playerGui = player:WaitForChild("PlayerGui")
	local function covered(): boolean
		for _, name in { "BattleHud", "QuizHud" } do
			local screen = playerGui:FindFirstChild(name)
			if screen and screen:IsA("ScreenGui") and screen.Enabled then
				return true
			end
		end
		return false
	end

	local noticeToken = 0
	local function show(text: string?)
		if text == nil or text == "" then
			return
		end
		noticeToken += 1
		local token = noticeToken
		notice.Text = text
		task.spawn(function()
			local left = NOTICE_SECONDS -- only counts down while you can see it
			while noticeToken == token and left > 0 do
				local hidden = covered()
				notice.Visible = not hidden
				local dt = task.wait(0.1)
				if not hidden then
					left -= dt
				end
			end
			if noticeToken == token then
				notice.Visible = false
			end
		end)
	end

	stateRemote.OnClientEvent:Connect(function(state, goodbye: string?)
		if state == nil then
			floorLabel.Visible = false
			leave.Visible = false
			armed = false
			leave.Text = "HEAD HOME"
			paint()
			show(goodbye)
			return
		end
		hostRun = state.host == true
		if type(state.sound) == "string" then
			SoundController.play(state.sound)
		end
		floorLabel.Text = string.upper(tostring(state.floor))
		if not floorLabel.Visible then
			paint()
			Theme.slideIn(floorLabel, Vector2.new(-320, 0))
		end
		floorLabel.Visible = true
		leave.Visible = true
		show(state.notice)
	end)

	requestRemote:FireServer()
end

return UndersideHud
