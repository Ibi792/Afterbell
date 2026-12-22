--!strict
-- Underside HUD: which floor you're on, short notices ("Found a Juice Box!"), and a Head home button
-- bottom-right (where the calendar's Next button sits in the hub). The server sends UndersideState:
-- { floor, host, notice? } while you're in a run, and nil (plus a goodbye notice) when you leave.
-- Notices wait while a battle or the Morning quiz covers the screen, so "You beat ..." isn't missed.
-- Placeholder styling. Isaac owns the final UI look.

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

	local floorLabel = Instance.new("TextLabel")
	floorLabel.Name = "Floor"
	floorLabel.AnchorPoint = Vector2.new(0.5, 0)
	floorLabel.Position = UDim2.new(0.5, 0, 0, 76)
	floorLabel.Size = UDim2.new(0, 220, 0, 36)
	floorLabel.BackgroundColor3 = Theme.Colors.Night
	floorLabel.Font = Theme.Fonts.Title
	floorLabel.TextColor3 = Theme.Colors.Paper
	floorLabel.TextSize = 20
	floorLabel.Visible = false
	floorLabel.Parent = gui
	Theme.corner(floorLabel, 10)

	local notice = Instance.new("TextLabel")
	notice.Name = "Notice"
	notice.AnchorPoint = Vector2.new(0.5, 0)
	notice.Position = UDim2.new(0.5, 0, 0, 120)
	notice.Size = UDim2.new(1, -40, 0, 0)
	notice.AutomaticSize = Enum.AutomaticSize.Y
	notice.BackgroundColor3 = Theme.Colors.Ink
	notice.BackgroundTransparency = 0.15
	notice.Font = Theme.Fonts.Bold
	notice.TextColor3 = Theme.Colors.Paper
	notice.TextSize = 18
	notice.TextWrapped = true
	notice.Visible = false
	notice.Parent = gui
	Theme.corner(notice, 10)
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
	leave.Size = UDim2.new(0, 180, 0, 64)
	leave.BackgroundColor3 = Theme.Colors.Button
	leave.Font = Theme.Fonts.Bold
	leave.TextColor3 = Theme.Colors.Paper
	leave.TextSize = 20
	leave.Text = "Head home"
	leave.Visible = false
	leave.Parent = gui
	Theme.corner(leave, 14)

	-- Two taps so nobody bails by accident: the first asks, the second leaves.
	local armed = false
	local hostRun = true
	leave.Activated:Connect(function()
		if armed then
			armed = false
			leaveRemote:FireServer()
			return
		end
		armed = true
		leave.Text = if hostRun then "Sure? Ends the night" else "Sure? Tap again"
		task.delay(3, function()
			if armed then
				armed = false
				leave.Text = "Head home"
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
			leave.Text = "Head home"
			show(goodbye)
			return
		end
		hostRun = state.host == true
		if type(state.sound) == "string" then
			SoundController.play(state.sound)
		end
		floorLabel.Text = state.floor
		floorLabel.Visible = true
		leave.Visible = true
		show(state.notice)
	end)

	requestRemote:FireServer()
end

return UndersideHud
