--!strict
-- Teaming up with real players. Tap another player in the hub and a card asks "Team up with <name>?".
-- If someone invites you, a card says "<name> wants to team up!" with Team up / No thanks.
-- While you're in a crew, a small panel lists who's in it with a Leave crew button.
-- Everything sits top center under the date, away from the thumbstick (bottom-left) and the Next button
-- (bottom-right). The crew panel is a small chip; tap it to show Leave crew. Names and buttons only, no typing.
-- Placeholder styling. Isaac owns the final UI look.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Theme)

local CrewHud = {}

local WIDTH = 280
local BUTTON_HEIGHT = 56
local NOTICE_SECONDS = 4

local INK = Theme.Colors.Ink
local PAPER = Theme.Colors.Paper

local function text(parent: Instance, name: string, size: number, order: number): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.Font = Theme.Fonts.Bold
	l.TextSize = size
	l.TextColor3 = PAPER
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = order
	l.Parent = parent
	return l
end

local function button(parent: Instance, name: string, label: string, color: Color3, order: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT)
	b.BackgroundColor3 = color
	b.Font = Theme.Fonts.Bold
	b.TextSize = 18
	b.TextColor3 = PAPER
	b.Text = label
	b.LayoutOrder = order
	b.Parent = parent
	Theme.corner(b, 12)
	return b
end

local function card(parent: Instance, name: string, order: number): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundColor3 = INK
	f.BackgroundTransparency = 0.1
	f.LayoutOrder = order
	f.Visible = false
	f.Parent = parent
	Theme.corner(f, 12)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = f
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = f
	return f
end

function CrewHud.start()
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local inviteRemote = remotes:WaitForChild("CrewInvite") :: RemoteEvent
	local respondRemote = remotes:WaitForChild("CrewRespond") :: RemoteEvent
	local leaveRemote = remotes:WaitForChild("CrewLeave") :: RemoteEvent
	local updateRemote = remotes:WaitForChild("CrewUpdate") :: RemoteEvent
	local requestRemote = remotes:WaitForChild("RequestCrew") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "CrewHud"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 4
	gui.Parent = player:WaitForChild("PlayerGui")

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.BackgroundTransparency = 1
	column.AnchorPoint = Vector2.new(0.5, 0)
	column.Position = UDim2.new(0.5, 0, 0, 120)
	column.Size = UDim2.new(0, WIDTH, 0, 0)
	column.AutomaticSize = Enum.AutomaticSize.Y
	column.Parent = gui
	local columnList = Instance.new("UIListLayout")
	columnList.Padding = UDim.new(0, 8)
	columnList.SortOrder = Enum.SortOrder.LayoutOrder
	columnList.VerticalAlignment = Enum.VerticalAlignment.Top
	columnList.Parent = column

	local notice = text(column, "Notice", 16, 1)
	notice.Visible = false

	-- "Team up with <name>?" after tapping someone.
	local ask = card(column, "Ask", 2)
	local askText = text(ask, "Text", 18, 1)
	local askYes = button(ask, "Invite", "Team up", Theme.Colors.Night, 2)
	local askNo = button(ask, "Cancel", "Never mind", Theme.Colors.Button, 3)

	-- "<name> wants to team up!"
	local incoming = card(column, "Incoming", 3)
	local incomingText = text(incoming, "Text", 18, 1)
	local accept = button(incoming, "Accept", "Team up", Theme.Colors.Night, 2)
	local decline = button(incoming, "Decline", "No thanks", Theme.Colors.Button, 3)

	-- Your crew: a small chip. Tap it to show Leave crew (so a stray tap can't break up the crew).
	local crewPanel = card(column, "Crew", 0)
	local crewText = button(crewPanel, "Members", "", Theme.Colors.Night, 1)
	crewText.TextSize = 16
	local leave = button(crewPanel, "Leave", "Leave crew", Theme.Colors.Button, 2)
	leave.Visible = false
	crewText.Activated:Connect(function()
		leave.Visible = not leave.Visible
	end)

	local target: Player? = nil
	local noticeToken = 0

	local function showNotice(message: string?)
		if message == nil or message == "" then
			return
		end
		noticeToken += 1
		local token = noticeToken
		notice.Text = message
		notice.Visible = true
		task.delay(NOTICE_SECONDS, function()
			if noticeToken == token then
				notice.Visible = false
			end
		end)
	end

	local function inHub(): boolean
		return player:GetAttribute("InUnderside") ~= true
	end

	askYes.Activated:Connect(function()
		if target then
			inviteRemote:FireServer(target.UserId)
		end
		target = nil
		ask.Visible = false
	end)
	askNo.Activated:Connect(function()
		target = nil
		ask.Visible = false
	end)
	accept.Activated:Connect(function()
		incoming.Visible = false
		respondRemote:FireServer(true)
	end)
	decline.Activated:Connect(function()
		incoming.Visible = false
		respondRemote:FireServer(false)
	end)
	leave.Activated:Connect(function()
		leave.Visible = false
		leaveRemote:FireServer()
	end)

	local inCrew = false

	-- Tapped (or clicked) a spot in the world: if it's another player, offer to team up.
	local function pickAt(ray: Ray)
		if not inHub() or inCrew then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, params)
		if hit == nil then
			return
		end
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		local other = if model then Players:GetPlayerFromCharacter(model) else nil
		if other == nil or other == player then
			return
		end
		target = other
		askText.Text = "Team up with " .. other.DisplayName .. "?"
		ask.Visible = true
	end

	UserInputService.TouchTapInWorld:Connect(function(position: Vector2, processedByUI: boolean)
		local camera = workspace.CurrentCamera
		if processedByUI or camera == nil then
			return
		end
		pickAt(camera:ViewportPointToRay(position.X, position.Y))
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		local camera = workspace.CurrentCamera
		if processed or camera == nil or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		pickAt(camera:ScreenPointToRay(input.Position.X, input.Position.Y))
	end)

	local inviteToken = 0
	updateRemote.OnClientEvent:Connect(function(data)
		showNotice(data.notice)
		inCrew = #data.members > 0
		if inCrew then
			local names = {}
			for _, m in data.members do
				local name = if m.userId == player.UserId then "You" else m.name
				table.insert(names, if m.host then name .. " (host)" else name)
			end
			crewText.Text = "Crew: " .. table.concat(names, " + ")
			ask.Visible = false
		end
		crewPanel.Visible = inCrew and inHub()
		if data.invite then
			incomingText.Text = data.invite.name .. " wants to team up!"
			incoming.Visible = inHub()
			inviteToken += 1
			local token = inviteToken
			task.delay(data.invite.seconds, function()
				if inviteToken == token then
					incoming.Visible = false
				end
			end)
		else
			inviteToken += 1
			incoming.Visible = false
		end
	end)

	-- Hide crew buttons during a run; the Underside HUD owns the screen then.
	player:GetAttributeChangedSignal("InUnderside"):Connect(function()
		if not inHub() then
			ask.Visible = false
			incoming.Visible = false
		end
		crewPanel.Visible = inCrew and inHub()
	end)

	requestRemote:FireServer()
end

return CrewHud
