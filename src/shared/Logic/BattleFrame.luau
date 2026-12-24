--!strict
-- Can you see the fight on a phone? The battle HUD (BattleHud) covers parts of the screen: the round and
-- timer top left, the enemy cards top right, the crew chips bottom left and the commands bottom right.
-- This works out where those boxes sit on a screen of any size, where a point on the 3D stage lands on
-- that screen through a camera shot, and so whether the enemies show between the boxes. Pure logic:
-- BattleHud reads its sizes from here, and tests check the cameras against real phone screens.

local BattleFrame = {}

export type Box = { name: string, x0: number, y0: number, x1: number, y1: number }
export type Shot = { from: { number }, at: { number }, fov: number }

-- HUD sizes in pixels (BattleHud uses these, so the two can't drift apart).
BattleFrame.ACTION_HEIGHT = 56
BattleFrame.GRID_GAP = 8
BattleFrame.ACTION_WIDTH = 420
BattleFrame.ENEMY_WIDTH = 124
BattleFrame.ENEMY_HEIGHT = 92
BattleFrame.ENEMY_HEIGHT_COMPACT = 60 -- short screens: no stand-in shape, the 3D enemy is right there
BattleFrame.SHORT = 500 -- screens shorter than this (phones held sideways) use the compact layout
BattleFrame.ENEMY_GAP = 14
BattleFrame.PARTY_ROW = 54
BattleFrame.PARTY_GAP = 6
BattleFrame.PARTY_WIDTH = 300
BattleFrame.TOP = 44 -- the enemy cards' top
BattleFrame.EDGE = 16 -- space from the screen's sides
BattleFrame.INFO_WIDTH = 384 -- YOUR MOVE banner plus the timer
BattleFrame.INFO_HEIGHT = 124 -- down to the bottom of the NEXT strip

-- Screens to check, in points, held sideways. A small phone, a common phone, a tablet.
BattleFrame.SCREENS = {
	{ name = "small phone", w = 667, h = 375 },
	{ name = "phone", w = 844, h = 390 },
	{ name = "tablet", w = 1024, h = 768 },
}

-- True on short screens (phones held sideways): the enemy cards drop their stand-in shape.
function BattleFrame.compact(h: number): boolean
	return h < BattleFrame.SHORT
end

-- How tall an enemy card is on a screen h pixels tall.
function BattleFrame.enemyHeight(h: number): number
	return if BattleFrame.compact(h) then BattleFrame.ENEMY_HEIGHT_COMPACT else BattleFrame.ENEMY_HEIGHT
end

-- The command grid: three rows of buttons (Attack and Skill, Item and Guard, Swap).
function BattleFrame.commandsHeight(): number
	return BattleFrame.ACTION_HEIGHT * 3 + BattleFrame.GRID_GAP * 2
end

-- The HUD's boxes on a w x h screen. `enemies` and `party` are how many cards and chips show, and
-- `picking` is true while the command grid is up (during the replay of a round it's empty).
function BattleFrame.hud(w: number, h: number, enemies: number, party: number, picking: boolean): { Box }
	local F = BattleFrame
	local boxes: { Box } = {
		{ name = "info", x0 = 0, y0 = 0, x1 = F.INFO_WIDTH, y1 = F.INFO_HEIGHT },
	}
	if enemies > 0 then
		local width = math.min(enemies * F.ENEMY_WIDTH + (enemies - 1) * F.ENEMY_GAP, w * 0.55)
		table.insert(boxes, {
			name = "enemy cards",
			x0 = w - F.EDGE - width,
			y0 = F.TOP,
			x1 = w - F.EDGE,
			y1 = F.TOP + F.enemyHeight(h) + 22, -- the weakness line under each card
		})
	end
	if party > 0 then
		local height = party * F.PARTY_ROW + (party - 1) * F.PARTY_GAP
		table.insert(boxes, {
			name = "crew",
			x0 = F.EDGE,
			y0 = h - 14 - height,
			x1 = F.EDGE + math.min(F.PARTY_WIDTH, w * 0.38),
			y1 = h - 14,
		})
	end
	if picking then
		table.insert(boxes, {
			name = "commands",
			x0 = w - F.EDGE - math.min(F.ACTION_WIDTH, w - 2 * F.EDGE),
			y0 = h - 12 - BattleFrame.commandsHeight(),
			x1 = w - F.EDGE,
			y1 = h - 12,
		})
	end
	return boxes
end

local function sub(a: { number }, b: { number }): { number }
	return { a[1] - b[1], a[2] - b[2], a[3] - b[3] }
end
local function dot(a: { number }, b: { number }): number
	return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end
local function cross(a: { number }, b: { number }): { number }
	return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end
local function unit(a: { number }): { number }
	local n = math.sqrt(dot(a, a))
	return { a[1] / n, a[2] / n, a[3] / n }
end

-- Where a point lands on a w x h screen through `shot` (Roblox's FieldOfView is the vertical angle).
-- Returns x and y in pixels from the top left, and false if the point is behind the camera.
function BattleFrame.project(shot: Shot, point: { number }, w: number, h: number): (number, number, boolean)
	local forward = unit(sub(shot.at, shot.from))
	local right = unit(cross(forward, { 0, 1, 0 }))
	local up = cross(right, forward)
	local d = sub(point, shot.from)
	local depth = dot(d, forward)
	if depth <= 0.01 then
		return 0, 0, false
	end
	local t = math.tan(math.rad(shot.fov) / 2)
	local nx = dot(d, right) / (depth * t * (w / h))
	local ny = dot(d, up) / (depth * t)
	return (nx + 1) / 2 * w, (1 - ny) / 2 * h, true
end

-- The name of the first box that covers pixel (x, y), or nil if it's in the clear. Off screen counts as
-- covered too.
function BattleFrame.coveredBy(boxes: { Box }, x: number, y: number, w: number, h: number): string?
	if x < 0 or y < 0 or x > w or y > h then
		return "off screen"
	end
	for _, b in boxes do
		if x >= b.x0 and x <= b.x1 and y >= b.y0 and y <= b.y1 then
			return b.name
		end
	end
	return nil
end

return BattleFrame
