--!strict
-- After a won fight, sometimes a defeated enemy's Echo asks to join you (Swap).
-- Isaac: about a 1 in 4 chance per win, and the boss always asks the first time you clear it.
-- Every crew player rolls on their own. Pure logic: the caller passes in a random number function.

local EchoJoin = {}

EchoJoin.CHANCE_PERCENT = 25

export type Rng = (min: number, max: number) -> number -- like math.random(min, max)

export type Ask = {
	echo: string, -- Data/Echoes id
	level: number, -- joins at its enemy's level
}

-- The Echo won from this enemy, if any.
function EchoJoin.echoFor(enemyId: string, echoes: { [string]: any }): string?
	for id, echo in echoes do
		if echo.joinsFrom == enemyId then
			return id
		end
	end
	return nil
end

-- Decides whether an Echo asks to join after a win.
-- `defeated`: Data/Enemies ids beaten in this fight (repeats are fine).
-- `owns(echoId)`: true if the player already has that Echo (it won't ask again).
-- `bossAsk`: true if this world's boss still owes its sure ask (first clear, see OwnedEchoes.recordWin).
function EchoJoin.roll(
	defeated: { string },
	owns: (string) -> boolean,
	bossAsk: boolean,
	echoes: { [string]: any },
	enemies: { [string]: any },
	rng: Rng
): Ask?
	local candidates: { string } = {}
	local seen: { [string]: boolean } = {}
	for _, enemyId in defeated do
		local def = enemies[enemyId]
		local echoId = if def then EchoJoin.echoFor(enemyId, echoes) else nil
		if echoId and not seen[enemyId] and not owns(echoId) then
			seen[enemyId] = true
			table.insert(candidates, enemyId)
		end
	end
	if #candidates == 0 then
		return nil
	end
	table.sort(candidates) -- same seed, same answer

	local pick: string? = nil
	if bossAsk then
		for _, enemyId in candidates do
			if enemies[enemyId].boss then
				pick = enemyId
				break
			end
		end
	end
	if pick == nil then
		if rng(1, 100) > EchoJoin.CHANCE_PERCENT then
			return nil
		end
		pick = candidates[rng(1, #candidates)]
	end

	local enemyId = pick :: string
	return {
		echo = EchoJoin.echoFor(enemyId, echoes) :: string,
		level = math.max(1, math.floor(enemies[enemyId].level or 1)),
	}
end

-- Open asks, waiting for the player's Yes / Not now on the Victory screen: UserId -> battle id -> ask.
-- Tied to the battle id, so an answer can only take the ask from that fight. A player can have more than
-- one open: in co-op, a crewmate can start the next fight before you've answered.
export type Pending = { [number]: { [number]: Ask } }

function EchoJoin.newPending(): Pending
	return {}
end

-- Opens an ask. Older unanswered ones stay open.
function EchoJoin.offer(pending: Pending, userId: number, battleId: number, ask: Ask)
	local mine = pending[userId] or {}
	mine[battleId] = ask
	pending[userId] = mine
end

-- Whether this Echo is already waiting for this player's answer (so it doesn't ask twice).
function EchoJoin.isAsking(pending: Pending, userId: number, echoId: string): boolean
	for _, ask in pending[userId] or {} do
		if ask.echo == echoId then
			return true
		end
	end
	return false
end

-- The player's answer (straight from the client, so anything goes). A real answer for the right battle
-- closes the ask either way. Returns the ask only when they said yes.
function EchoJoin.answer(pending: Pending, userId: number, battleId: any, accept: any): Ask?
	local mine = pending[userId]
	if mine == nil or type(battleId) ~= "number" or type(accept) ~= "boolean" then
		return nil
	end
	local ask = mine[battleId]
	if ask == nil then
		return nil
	end
	mine[battleId] = nil
	if next(mine) == nil then
		pending[userId] = nil
	end
	return if accept then ask else nil
end

-- Drops every open ask (the player left).
function EchoJoin.forget(pending: Pending, userId: number)
	pending[userId] = nil
end

return EchoJoin
