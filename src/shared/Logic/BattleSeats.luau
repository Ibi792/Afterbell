--!strict
-- Who picks for which fighter in a battle. Solo: you pick for yourself and your classmates.
-- Co-op: each player picks for their own fighter; the host also picks for their classmates.
-- Pure logic, keyed by Roblox UserId (numbers) so it's easy to test.

local BattleSeats = {}

export type Seats = {
	owner: { [string]: number }, -- fighter id -> UserId who picks for it
	own: { [number]: string }, -- UserId -> that player's own fighter id
	order: { string }, -- fighter ids in the order they were seated
}

-- A player's own fighter id in battle. UserIds are unique, so two players never clash.
function BattleSeats.fighterId(userId: number): string
	return "p" .. tostring(userId)
end

function BattleSeats.new(): Seats
	return { owner = {}, own = {}, order = {} }
end

-- Seats a player's own fighter. Returns its id.
function BattleSeats.addPlayer(seats: Seats, userId: number): string
	local id = BattleSeats.fighterId(userId)
	assert(seats.owner[id] == nil, "Player seated twice")
	seats.owner[id] = userId
	seats.own[userId] = id
	table.insert(seats.order, id)
	return id
end

-- Seats a classmate (or any extra fighter) that `userId` picks for.
function BattleSeats.addHelper(seats: Seats, fighterId: string, userId: number)
	assert(seats.owner[fighterId] == nil, "Fighter seated twice: " .. fighterId)
	seats.owner[fighterId] = userId
	table.insert(seats.order, fighterId)
end

function BattleSeats.controls(seats: Seats, userId: number, fighterId: string): boolean
	return seats.owner[fighterId] == userId
end

-- The fighters from `waitingOn` (BattleResolver.waitingOn) that this player still has to pick for.
function BattleSeats.waitingFor(seats: Seats, userId: number, waitingOn: { string }): { string }
	local out = {}
	for _, id in waitingOn do
		if seats.owner[id] == userId then
			table.insert(out, id)
		end
	end
	return out
end

-- A player left mid-fight: nobody picks for their fighters now (the timer makes them guard).
function BattleSeats.release(seats: Seats, userId: number)
	for id, owner in seats.owner do
		if owner == userId then
			seats.owner[id] = nil
		end
	end
	seats.own[userId] = nil
end

-- Fighters from `waitingOn` that nobody picks for any more (their player left). They just guard.
function BattleSeats.unowned(seats: Seats, waitingOn: { string }): { string }
	local out = {}
	for _, id in waitingOn do
		if seats.owner[id] == nil then
			table.insert(out, id)
		end
	end
	return out
end

return BattleSeats
