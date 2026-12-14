--!strict
-- Crews: real players teaming up for the Underside. (Not the night party, which is classmates.)
-- Tap a player in the hub to invite them; they get a Team up / No thanks choice. Invites run out.
-- Pure logic keyed by UserId. Changes the state in place; each call says who needs a fresh HUD.

local Crew = {}

Crew.MAX_SIZE = 2 -- players per crew. The design allows up to 4 later.
Crew.INVITE_SECONDS = 30

export type CrewData = { host: number, members: { number } }
export type Invite = { from: number, expires: number }

export type State = {
	crews: { [number]: CrewData },
	crewOf: { [number]: number }, -- UserId -> crew id
	invites: { [number]: Invite }, -- invited UserId -> their (one) pending invite
	nextId: number,
}

function Crew.new(): State
	return { crews = {}, crewOf = {}, invites = {}, nextId = 1 }
end

-- The crew a player is in, or nil if they're on their own.
function Crew.get(state: State, userId: number): CrewData?
	local id = state.crewOf[userId]
	return if id then state.crews[id] else nil
end

-- Everyone else in the player's crew (empty when solo).
function Crew.others(state: State, userId: number): { number }
	local out = {}
	local crew = Crew.get(state, userId)
	if crew then
		for _, id in crew.members do
			if id ~= userId then
				table.insert(out, id)
			end
		end
	end
	return out
end

-- A live invite waiting for this player, if any.
function Crew.pendingFor(state: State, userId: number, now: number): Invite?
	local invite = state.invites[userId]
	if invite and invite.expires > now then
		return invite
	end
	return nil
end

-- Returns ok and a reason when it's refused.
function Crew.invite(state: State, from: number, to: number, now: number): (boolean, string?)
	if from == to then
		return false, "self"
	end
	if Crew.get(state, to) ~= nil then
		return false, "taken" -- they're already in a crew
	end
	local mine = Crew.get(state, from)
	if mine and #mine.members >= Crew.MAX_SIZE then
		return false, "full"
	end
	local pending = Crew.pendingFor(state, to, now)
	if pending and pending.from ~= from then
		return false, "busy" -- someone else's invite is waiting on them
	end
	state.invites[to] = { from = from, expires = now + Crew.INVITE_SECONDS }
	return true, nil
end

function Crew.decline(state: State, to: number): number?
	local invite = state.invites[to]
	state.invites[to] = nil
	return if invite then invite.from else nil
end

-- Accept the waiting invite. The inviter hosts a new crew, or adds you to theirs.
-- Returns ok and a reason when it fails.
function Crew.accept(state: State, to: number, now: number): (boolean, string?)
	local invite = Crew.pendingFor(state, to, now)
	state.invites[to] = nil
	if invite == nil then
		return false, "expired"
	end
	if Crew.get(state, to) ~= nil then
		return false, "taken"
	end
	local crew = Crew.get(state, invite.from)
	if crew == nil then
		local id = state.nextId
		state.nextId += 1
		crew = { host = invite.from, members = { invite.from } }
		state.crews[id] = crew
		state.crewOf[invite.from] = id
	end
	local c = crew :: CrewData
	if #c.members >= Crew.MAX_SIZE then
		return false, "full"
	end
	table.insert(c.members, to)
	state.crewOf[to] = state.crewOf[invite.from]
	return true, nil
end

-- Leave your crew (or the game). Returns everyone whose crew changed, including you.
-- A crew of one isn't a crew, so it breaks up. If the host leaves a bigger crew, the next member hosts.
function Crew.leave(state: State, userId: number): { number }
	-- Invites to or from this player are off.
	state.invites[userId] = nil
	for to, invite in state.invites do
		if invite.from == userId then
			state.invites[to] = nil
		end
	end
	local id = state.crewOf[userId]
	if id == nil then
		return {}
	end
	local crew = state.crews[id]
	local changed = table.clone(crew.members)
	local i = table.find(crew.members, userId)
	if i then
		table.remove(crew.members, i)
	end
	state.crewOf[userId] = nil
	if #crew.members <= 1 then
		for _, other in crew.members do
			state.crewOf[other] = nil
		end
		state.crews[id] = nil
	elseif crew.host == userId then
		crew.host = crew.members[1]
	end
	return changed
end

return Crew
