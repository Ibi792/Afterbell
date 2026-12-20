--!strict
-- Crews: real players teaming up (Logic/Crew). Tap someone in the hub to invite them, they tap Team up.
-- When anyone in a crew heads into the Underside, everyone else in it who's free comes along as a guest
-- (UndersideService asks this service through setCrewProvider).
-- Only names and buttons go between players. No typed messages: chat stays Roblox's filtered chat.
--
-- Remotes:
--   CrewInvite (client -> server): (targetUserId: number)
--   CrewRespond (client -> server): (accept: boolean)
--   CrewLeave (client -> server)
--   CrewUpdate (server -> client): { members: { { userId, name, host } }, invite: { userId, name, seconds }?,
--     notice: string? }
--   RequestCrew (client -> server)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crew = require(ReplicatedStorage.Shared.Logic.Crew)
local UndersideService = require(script.Parent.UndersideService)

local CrewService = {}

local INVITE_COOLDOWN = 2 -- seconds between invites from one player
local state = Crew.new()
local updateRemote: RemoteEvent
local lastInvite: { [Player]: number } = {}

local function now(): number
	return os.clock()
end

local function byId(userId: number): Player?
	return Players:GetPlayerByUserId(userId)
end

local function push(player: Player, notice: string?)
	local crew = Crew.get(state, player.UserId)
	local members = {}
	if crew then
		for _, id in crew.members do
			local p = byId(id)
			if p then
				table.insert(members, { userId = id, name = p.DisplayName, host = id == crew.host })
			end
		end
	end
	local invite = nil
	local pending = Crew.pendingFor(state, player.UserId, now())
	if pending then
		local from = byId(pending.from)
		if from then
			invite = {
				userId = pending.from,
				name = from.DisplayName,
				seconds = math.max(1, math.floor(pending.expires - now())),
			}
		end
	end
	updateRemote:FireClient(player, { members = members, invite = invite, notice = notice })
end

local function pushIds(ids: { number }, notice: string?)
	for _, id in ids do
		local p = byId(id)
		if p then
			push(p, notice)
		end
	end
end

-- The rest of the player's crew, as Players (for UndersideService).
function CrewService.others(player: Player): { Player }
	local out = {}
	for _, id in Crew.others(state, player.UserId) do
		local p = byId(id)
		if p then
			table.insert(out, p)
		end
	end
	return out
end

local REFUSED = {
	self = "That's you!",
	taken = "%s is already in a crew.",
	full = "Your crew is full.",
	busy = "%s is thinking about another invite. Try again in a bit.",
}

-- `player` just joined a crew: tell everyone in it, and anyone whose invite went away because it's full.
local function announceJoin(player: Player, dropped: { number }?)
	local crew = Crew.get(state, player.UserId)
	if crew then
		pushIds(crew.members, player.DisplayName .. " teamed up!")
	end
	pushIds(dropped or {}, "That crew filled up.")
end

local function onInvite(player: Player, targetId: any)
	if type(targetId) ~= "number" then
		return
	end
	local t = now()
	if lastInvite[player] and t - lastInvite[player] < INVITE_COOLDOWN then
		return
	end
	lastInvite[player] = t
	local target = byId(targetId)
	if target == nil then
		return
	end
	if UndersideService.isInRun(player) or UndersideService.isInRun(target) then
		push(player, "You can only team up in the hub.")
		return
	end
	local ok, why, dropped = Crew.invite(state, player.UserId, target.UserId, t)
	if not ok then
		push(player, string.format(REFUSED[why or ""] or "Can't invite right now.", target.DisplayName))
		return
	end
	if why == "joined" then
		announceJoin(player, dropped) -- they had already invited you
		return
	end
	push(player, "Invite sent to " .. target.DisplayName .. ".")
	push(target)
end

local function onRespond(player: Player, accept: any)
	if accept == true then
		local ok, why, dropped = Crew.accept(state, player.UserId, now())
		if not ok then
			push(player, if why == "expired" then "That invite ran out." else "Couldn't join that crew.")
			return
		end
		announceJoin(player, dropped)
	else
		local from = Crew.decline(state, player.UserId)
		push(player)
		local inviter = if from then byId(from) else nil
		if inviter then
			push(inviter, player.DisplayName .. " said no thanks.")
		end
	end
end

local function onLeave(player: Player)
	local changed = Crew.leave(state, player.UserId)
	pushIds(changed, player.DisplayName .. " left the crew.")
	if player.Parent ~= nil and not table.find(changed, player.UserId) then
		push(player)
	end
end

function CrewService.start(remotes: Folder)
	local invite = Instance.new("RemoteEvent")
	invite.Name = "CrewInvite"
	invite.Parent = remotes
	invite.OnServerEvent:Connect(onInvite)

	local respond = Instance.new("RemoteEvent")
	respond.Name = "CrewRespond"
	respond.Parent = remotes
	respond.OnServerEvent:Connect(onRespond)

	local leave = Instance.new("RemoteEvent")
	leave.Name = "CrewLeave"
	leave.Parent = remotes
	leave.OnServerEvent:Connect(onLeave)

	updateRemote = Instance.new("RemoteEvent")
	updateRemote.Name = "CrewUpdate"
	updateRemote.Parent = remotes

	local request = Instance.new("RemoteEvent")
	request.Name = "RequestCrew"
	request.Parent = remotes
	request.OnServerEvent:Connect(function(player: Player)
		push(player)
	end)

	UndersideService.setCrewProvider(CrewService.others)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastInvite[player] = nil
		local changed = Crew.leave(state, player.UserId)
		local others = {}
		for _, id in changed do
			if id ~= player.UserId then
				table.insert(others, id)
			end
		end
		pushIds(others, player.DisplayName .. " left the game.")
	end)
end

return CrewService
