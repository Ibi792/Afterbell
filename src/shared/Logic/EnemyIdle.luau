--!strict
-- Little idle moves for enemies on the battle stage: the Jukebox's record spins, the curtain trembles,
-- the Applause Sign's bulbs blink. Data/EnemyIdles says which parts of each look (Data/EnemyLooks, by
-- piece name) move and how; this works out the pose at any moment. Pure logic: BattleView applies it.

local EnemyIdle = {}

export type Move = {
	part: string, -- piece name in the look; every piece with that name moves
	kind: string, -- see KINDS
	axis: string?, -- "x", "y" or "z" for spin and sway (default "z", facing the crew)
	speed: number?, -- turns per second for spin, swings per second for the rest (default 1)
	amount: number?, -- degrees for sway, studs for bob and tremble (defaults per kind)
	around: string?, -- turn around the middle of this piece instead of the part's own middle
}

-- What each kind does. Amount defaults are in the table.
EnemyIdle.KINDS = {
	spin = 0, -- keeps turning round
	sway = 12, -- rocks back and forth, in degrees
	bob = 0.25, -- floats up and down, in studs
	tremble = 0.08, -- quick little shakes, in studs
	blink = 0, -- flicks on and off (bulbs, glints)
} :: { [string]: number }

export type Pose = {
	offset: { number }, -- studs to move
	angles: { number }, -- degrees to turn (x, y, z), around the pivot
	hidden: boolean, -- blink: off right now
}

local AXES = { x = 1, y = 2, z = 3 }

-- The pose of one move at time `t` seconds. `phase` (0 to 1) keeps copies of a part out of step.
function EnemyIdle.pose(move: Move, t: number, phase: number?): Pose
	local speed = move.speed or 1
	local amount = move.amount or EnemyIdle.KINDS[move.kind] or 0
	local axis = AXES[move.axis or "z"] or 3
	local p = (phase or 0) * math.pi * 2
	local offset = { 0, 0, 0 }
	local angles = { 0, 0, 0 }
	local hidden = false
	if move.kind == "spin" then
		angles[axis] = (t * speed * 360) % 360
	elseif move.kind == "sway" then
		angles[axis] = math.sin(t * speed * math.pi * 2 + p) * amount
	elseif move.kind == "bob" then
		offset[2] = math.sin(t * speed * math.pi * 2 + p) * amount
	elseif move.kind == "tremble" then
		-- Fast and a little uneven, so it reads as nerves and not a machine.
		local f = t * speed * 23 + p
		offset[1] = math.sin(f) * amount
		offset[3] = math.sin(f * 1.7 + 1) * amount * 0.5
	elseif move.kind == "blink" then
		hidden = ((t * speed + (phase or 0)) % 1) > 0.6
	end
	return { offset = offset, angles = angles, hidden = hidden }
end

-- Checks the idle moves against the looks. Every enemy needs at least one move, and every move names
-- real pieces. Returns a list of problems (empty = fine).
function EnemyIdle.validate(
	idles: { [string]: { Move } },
	looks: { [string]: { { name: string } } },
	enemies: { [string]: any }
): { string }
	local problems = {}
	for id in enemies do
		local moves = idles[id]
		if moves == nil or #moves == 0 then
			table.insert(problems, "No idle moves for " .. id)
		end
	end
	for id, moves in idles do
		local look = looks[id]
		if look == nil then
			table.insert(problems, "Idle moves for an enemy with no look: " .. id)
			continue
		end
		local names = {}
		for _, piece in look do
			names[piece.name] = true
		end
		for i, move in moves do
			local where = string.format("%s move %d", id, i)
			if not names[move.part] then
				table.insert(problems, where .. " names a piece that isn't in the look: " .. move.part)
			end
			if move.around and not names[move.around] then
				table.insert(
					problems,
					where .. " turns around a piece that isn't in the look: " .. move.around
				)
			end
			if EnemyIdle.KINDS[move.kind] == nil then
				table.insert(problems, where .. " has an unknown kind: " .. tostring(move.kind))
			end
			if move.axis and AXES[move.axis] == nil then
				table.insert(problems, where .. " has an unknown axis: " .. move.axis)
			end
			if move.speed and not (move.speed > 0 and move.speed <= 4) then
				table.insert(problems, where .. " should have a speed between 0 and 4")
			end
		end
	end
	return problems
end

return EnemyIdle
