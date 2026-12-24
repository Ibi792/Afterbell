--!strict
-- Where a battle happens on screen: a stage far above the map (built on the client only), who stands
-- where, and where the camera looks. Pure logic: positions are plain { x, y, z } tables.
-- Data/BattleStages has the stage for each world, Data/EnemyLooks what each enemy looks like.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Decor) else require("./Decor")
-- selene: allow(incorrect_standard_library_use)
local BattleFrame = if script then require(script.Parent.BattleFrame) else require("./BattleFrame")

local BattleStage = {}

export type Vec = { number }
export type Spot = { pos: Vec, yaw: number }
export type Shot = { from: Vec, at: Vec, fov: number }
export type Who = { id: string, side: string, big: boolean? }

BattleStage.ORIGIN = { 0, 900, 0 } -- high above everything, so nothing in the world gets in the way
BattleStage.PARTY_Z = 10 -- the crew stands here, looking toward -Z
BattleStage.ENEMY_Z = -6 -- enemies stand here, facing the crew
BattleStage.PARTY_GAP = 5
BattleStage.ENEMY_GAP = 10
BattleStage.BIG_GAP = 22 -- a boss takes up the room of two
BattleStage.SCALE = 1.4 -- enemies are drawn small in Data/EnemyLooks and blown up on the stage
BattleStage.BIG_SCALE = 1.15 -- bosses are drawn big already
BattleStage.MAX_HEIGHT = 18 -- tallest a look may be (bosses)
BattleStage.MAX_WIDTH = 11 -- widest a normal enemy may be, so neighbors don't overlap much
BattleStage.MAX_BIG_WIDTH = 23

-- The camera over the crew's shoulders, looking at the enemies. Offsets from ORIGIN.
BattleStage.WIDE = { from = { -8, 11, 26 }, at = { 1.5, 6, -6 }, fov = 50 }
-- Phones held sideways (Logic/BattleFrame.compact): the HUD leaves a band across the middle of the screen,
-- so the camera sits further back and aims lower to put the enemies in it. Tests check real phone sizes.
BattleStage.PHONE_WIDE = { from = { -8, 15, 30 }, at = { 1.5, 3.5, -6 }, fov = 50 }

local function add(a: Vec, b: Vec): Vec
	return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
end

-- x positions for a row of `widths`, centered on 0, each slot as wide as its width.
function BattleStage.row(widths: { number }): { number }
	local total = 0
	for _, w in widths do
		total += w
	end
	local out = {}
	local x = -total / 2
	for _, w in widths do
		table.insert(out, x + w / 2)
		x += w
	end
	return out
end

-- Where each fighter stands. Party ids keep the order given (left to right), enemies too.
function BattleStage.layout(fighters: { Who }): { [string]: Spot }
	local sides: { [string]: { Who } } = { party = {}, enemy = {} }
	for _, f in fighters do
		local list = sides[f.side]
		if list then
			table.insert(list, f)
		end
	end
	local out: { [string]: Spot } = {}
	for side, list in sides do
		local widths = {}
		for _, f in list do
			table.insert(
				widths,
				if side == "party"
					then BattleStage.PARTY_GAP
					elseif f.big then BattleStage.BIG_GAP
					else BattleStage.ENEMY_GAP
			)
		end
		local xs = BattleStage.row(widths)
		for i, f in list do
			local z = if side == "party" then BattleStage.PARTY_Z else BattleStage.ENEMY_Z
			out[f.id] = {
				pos = add(BattleStage.ORIGIN, { xs[i], 0, z }),
				yaw = if side == "party" then 180 else 0,
			}
		end
	end
	return out
end

-- The camera for the whole fight, on a screen `screenHeight` pixels tall (leave it out for the big one).
function BattleStage.wide(screenHeight: number?): Shot
	local w = if screenHeight and BattleFrame.compact(screenHeight)
		then BattleStage.PHONE_WIDE
		else BattleStage.WIDE
	return { from = add(BattleStage.ORIGIN, w.from), at = add(BattleStage.ORIGIN, w.at), fov = w.fov }
end

-- A closer camera for one move: behind and above whoever acts, looking at who they hit.
function BattleStage.focus(actor: Vec, target: Vec): Shot
	local dx, dz = actor[1] - target[1], actor[3] - target[3]
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 0.01 then
		dx, dz, length = 0, 1, 1
	end
	dx, dz = dx / length, dz / length
	-- Back off from the actor, step to its right a little, and look between the two (nearer the target).
	local from = { actor[1] + dx * 8 - dz * 4, actor[2] + 6, actor[3] + dz * 8 + dx * 4 }
	local at = {
		target[1] * 0.7 + actor[1] * 0.3,
		target[2] + 3.5,
		target[3] * 0.7 + actor[3] * 0.3,
	}
	return { from = from, at = at, fov = 45 }
end

-- How much an enemy is blown up on the stage.
function BattleStage.scaleOf(def: any): number
	return if def and def.boss then BattleStage.BIG_SCALE else BattleStage.SCALE
end

-- Every part of a stage or a look, placed at `pos` turned `yaw` degrees and grown `scale` times.
function BattleStage.place(pieces: { Decor.Piece }, pos: Vec, yaw: number, scale: number?): { Decor.Spec }
	local k = scale or 1
	local kit = pieces
	if k ~= 1 then
		kit = {}
		for _, p in pieces do
			local big = table.clone(p)
			big.pos = { p.pos[1] * k, p.pos[2] * k, p.pos[3] * k }
			big.size = { p.size[1] * k, p.size[2] * k, p.size[3] * k }
			table.insert(kit, big)
		end
	end
	return Decor.place(
		{ look = kit },
		{ kit = "look", zone = "Battle", x = pos[1], z = pos[3], yaw = yaw },
		pos[2]
	)
end

-- The box a look takes up, standing at the origin and grown `scale` times: width (x), height (y),
-- lowest point.
function BattleStage.extent(pieces: { Decor.Piece }, scale: number?): (number, number, number)
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	for _, spec in BattleStage.place(pieces, { 0, 0, 0 }, 0, scale) do
		local b = Decor.bounds(spec)
		x0 = math.min(x0, b.pos[1] - b.size[1] / 2)
		x1 = math.max(x1, b.pos[1] + b.size[1] / 2)
		y0 = math.min(y0, b.pos[2] - b.size[2] / 2)
		y1 = math.max(y1, b.pos[2] + b.size[2] / 2)
	end
	return x1 - x0, y1, y0
end

-- Checks the looks and stages. Returns a list of problems (empty = fine).
function BattleStage.validate(
	looks: { [string]: { Decor.Piece } },
	enemies: { [string]: any },
	stages: { [number]: { Decor.Piece } },
	worlds: { any }
): { string }
	local problems = {}
	local function check(where: string, pieces: { Decor.Piece })
		if #pieces == 0 then
			table.insert(problems, where .. " has no pieces")
		end
		for i, p in pieces do
			if p.shape and not Decor.SHAPES[p.shape] then
				table.insert(problems, string.format("%s piece %d has unknown shape %s", where, i, p.shape))
			end
			for _, n in p.size do
				if not (n > 0) then
					table.insert(
						problems,
						string.format("%s piece %d (%s) has a size of %s", where, i, p.name, tostring(n))
					)
				end
			end
			if #p.pos ~= 3 or #p.size ~= 3 or #p.color ~= 3 then
				table.insert(
					problems,
					string.format("%s piece %d (%s) needs 3 numbers for pos, size, color", where, i, p.name)
				)
			end
			for _, c in p.color do
				if c < 0 or c > 255 then
					table.insert(
						problems,
						string.format("%s piece %d (%s) has a color outside 0 to 255", where, i, p.name)
					)
				end
			end
		end
	end
	for id, def in enemies do
		local look = looks[id]
		if look == nil then
			table.insert(problems, "No look for enemy " .. id)
		else
			check(id, look)
			local width, height, low = BattleStage.extent(look, BattleStage.scaleOf(def))
			local maxWidth = if def.boss then BattleStage.MAX_BIG_WIDTH else BattleStage.MAX_WIDTH
			if width > maxWidth then
				table.insert(problems, string.format("%s is %.1f wide (max %d)", id, width, maxWidth))
			end
			if height > BattleStage.MAX_HEIGHT then
				table.insert(
					problems,
					string.format("%s is %.1f tall (max %d)", id, height, BattleStage.MAX_HEIGHT)
				)
			end
			if low < -0.3 then
				table.insert(problems, string.format("%s sinks %.1f below the floor", id, -low))
			end
		end
	end
	for id in looks do
		if enemies[id] == nil then
			table.insert(problems, "Look for an enemy that doesn't exist: " .. id)
		end
	end
	for _, world in worlds do
		if stages[world.id] == nil then
			table.insert(problems, "No battle stage for world " .. tostring(world.id))
		else
			check("Stage " .. tostring(world.id), stages[world.id])
		end
	end
	return problems
end

return BattleStage
