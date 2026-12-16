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
-- `firstBossClear`: true if this fight was the player's first win against this world's boss.
function EchoJoin.roll(
	defeated: { string },
	owns: (string) -> boolean,
	firstBossClear: boolean,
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
	if firstBossClear then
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

-- Open asks, waiting for the player's Yes / Not now on the Victory screen. One per player (UserId).
-- Tied to the battle id, so an answer can only take the ask from that fight.
export type Pending = { [number]: { battle: number, ask: Ask } }

function EchoJoin.newPending(): Pending
	return {}
end

-- Opens an ask. A newer win replaces an unanswered older one.
function EchoJoin.offer(pending: Pending, userId: number, battleId: number, ask: Ask)
	pending[userId] = { battle = battleId, ask = ask }
end

-- The player's answer (straight from the client, so anything goes). A real answer for the right battle
-- closes the ask either way. Returns the ask only when they said yes.
function EchoJoin.answer(pending: Pending, userId: number, battleId: any, accept: any): Ask?
	local open = pending[userId]
	if open == nil or type(battleId) ~= "number" or battleId ~= open.battle or type(accept) ~= "boolean" then
		return nil
	end
	pending[userId] = nil
	return if accept then open.ask else nil
end

-- Drops any open ask (the player left).
function EchoJoin.forget(pending: Pending, userId: number)
	pending[userId] = nil
end

return EchoJoin
