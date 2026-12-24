--!strict
-- What a hit looks like, per element. Each element has its own shape: Blaze flames lick up, Frost shards
-- stab in and stick, Volt is a zigzag bolt from above with sparks, Gale is a rising swirl, Radiant fires
-- rays out in a star, Void opens a dark hole that sucks bits in, Physical is a plain impact star.
-- Pure logic: returns plain "bits" that BattleView turns into glowing parts. Offsets are in studs from
-- the middle of whoever got hit, with +Z toward the camera side. Change the recipes freely: tests check
-- every element has one and that it fits in the time a hit gets on screen (Logic/BattlePace).

local ElementFx = {}

export type Bit = {
	shape: string, -- "Ball", "Block", "Wedge" or "Cylinder"
	size: { number }, -- x, y, z at the start
	grow: number, -- size multiplier by the end (0.2 = shrinks away, 2 = swells)
	path: { { number } }, -- offsets it moves through, start to end (at least 2)
	rot: { number }, -- how it's turned at the start, in degrees (x, y, z)
	turn: { number }, -- degrees it turns by the end, on top of rot
	tone: string, -- "main" (the element color), "light" (a pale version) or "dark" (near black)
	delay: number, -- seconds after the hit lands
	life: number, -- seconds it takes to go through its path, fading out at the end
}

ElementFx.MAX_SECONDS = 0.5 -- every bit is gone by then (a hit gets BattlePace.EVENT_SECONDS)

local TAU = math.pi * 2

local function bit(
	shape: string,
	size: { number },
	path: { { number } },
	tone: string,
	delay: number,
	life: number,
	grow: number?,
	turn: { number }?,
	rot: { number }?
): Bit
	return {
		shape = shape,
		size = size,
		grow = grow or 0.3,
		path = path,
		rot = rot or { 0, 0, 0 },
		turn = turn or { 0, 0, 0 },
		tone = tone,
		delay = delay,
		life = life,
	}
end

-- Flames: tongues that rise from the feet, wobble and shrink, plus a few embers.
local function blaze(k: number, n: number): { Bit }
	local out = {}
	for i = 1, n do
		local a = i / n * TAU
		local r = 1.2 * k
		local x, z = math.cos(a) * r, math.sin(a) * r
		local tall = (3 + (i % 3) * 0.8) * k
		table.insert(
			out,
			bit("Wedge", { 1.2 * k, tall, 1.2 * k }, {
				{ x, -2 * k, z },
				{ x * 0.8 + 0.3 * k, 0, z * 0.8 },
				{ x * 0.5 - 0.3 * k, 2.2 * k, z * 0.5 },
			}, if i % 2 == 0 then "light" else "main", (i % 3) * 0.04, 0.34, 0.2, { 0, 40, 0 })
		)
	end
	for i = 1, math.ceil(n / 2) do
		local a = i / math.ceil(n / 2) * TAU + 0.5
		table.insert(
			out,
			bit("Ball", { 0.35, 0.35, 0.35 }, {
				{ math.cos(a) * 0.6 * k, 0, math.sin(a) * 0.6 * k },
				{ math.cos(a) * 1.6 * k, 3.4 * k, math.sin(a) * 1.6 * k },
			}, "light", 0.1, 0.38)
		)
	end
	return out
end

-- Ice shards: long thin spikes that fly in from around the target, stick, then fade.
local function frost(k: number, n: number): { Bit }
	local out = {}
	for i = 1, n do
		local a = i / n * TAU
		local dx, dy = math.cos(a), math.sin(a) * 0.7
		local stick = { dx * 0.9 * k, dy * 0.9 * k, 0.4 * k }
		table.insert(
			out,
			bit("Block", { 0.4 * k, 0.4 * k, 2.6 * k }, {
				{ dx * 5 * k, dy * 5 * k, 3 * k },
				stick,
				stick,
			}, if i % 2 == 0 then "light" else "main", (i % 2) * 0.05, 0.4, 0.6, nil, { 0, 0, math.deg(a) })
		)
	end
	table.insert(out, bit("Ball", { 1, 1, 1 }, { { 0, 0, 0 }, { 0, 0, 0 } }, "light", 0.1, 0.3, 4.5))
	return out
end

-- Lightning: a zigzag bolt from above down to the target, then sparks jumping out.
local function volt(k: number, n: number): { Bit }
	local out = {}
	local points = { { 0, 9 * k }, { 1.2 * k, 6.5 * k }, { -1 * k, 4.5 * k }, { 0.9 * k, 2.2 * k }, { 0, 0 } }
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local mid = { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0.5 }
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local length = math.sqrt(dx * dx + dy * dy)
		local angle = math.deg(math.atan2(dx, dy))
		table.insert(
			out,
			bit(
				"Block",
				{ 0.45 * k, length, 0.45 * k },
				{ mid, mid },
				"light",
				(i - 1) * 0.025,
				0.28,
				1,
				nil,
				{ 0, 0, -angle }
			)
		)
	end
	for i = 1, n do
		local a = i / n * TAU
		table.insert(
			out,
			bit("Block", { 0.25, 0.25, 0.9 }, {
				{ 0, 0, 0.5 },
				{ math.cos(a) * 3 * k, math.sin(a) * 2.4 * k, 1 },
				{ math.cos(a) * 3.6 * k, math.sin(a) * 2 * k - 1, 1 },
			}, "main", 0.12, 0.3, 0.2, { 0, 0, 180 })
		)
	end
	return out
end

-- Wind: bits that spiral up around the target in a ring.
local function gale(k: number, n: number): { Bit }
	local out = {}
	for i = 1, n do
		local start = i / n * TAU
		local path = {}
		for step = 0, 5 do
			local a = start + step * 0.9
			local r = (2.4 - step * 0.25) * k
			table.insert(path, { math.cos(a) * r, (-1.5 + step * 0.8) * k, math.sin(a) * r })
		end
		table.insert(
			out,
			bit(
				"Wedge",
				{ 0.45 * k, 1 * k, 2.4 * k },
				path,
				if i % 2 == 0 then "light" else "main",
				(i % 3) * 0.03,
				0.42,
				0.4,
				{ 0, 300, 0 }
			)
		)
	end
	return out
end

-- Light: long rays that shoot out in a star, and a flash in the middle.
local function radiant(k: number, n: number): { Bit }
	local out = {}
	for i = 1, n do
		local a = i / n * TAU + 0.2
		local dx, dy = math.cos(a), math.sin(a)
		-- A long thin beam laid along its direction, shooting outward.
		table.insert(
			out,
			bit("Block", { 0.3 * k, 4.5 * k, 0.3 * k }, {
				{ dx * 0.6 * k, dy * 0.6 * k, 0.6 },
				{ dx * 3.2 * k, dy * 3.2 * k, 0.6 },
			}, "light", 0, 0.32, 1, nil, { 0, 0, -math.deg(math.atan2(dx, dy)) })
		)
	end
	table.insert(out, bit("Ball", { 1.4, 1.4, 1.4 }, { { 0, 0, 0.5 }, { 0, 0, 0.5 } }, "main", 0, 0.25, 3.5))
	return out
end

-- Void: a dark hole opens on the target and bits get sucked into it.
local function void(k: number, n: number): { Bit }
	local out = {}
	-- Cylinders run along X, so the discs are turned to face the camera.
	local facing = { 0, 90, 0 }
	table.insert(
		out,
		bit("Cylinder", { 0.2, 1, 1 }, { { 0, 0, 1 }, { 0, 0, 1 } }, "dark", 0, 0.45, 4.5, nil, facing)
	)
	table.insert(
		out,
		bit("Cylinder", { 0.15, 1.4, 1.4 }, { { 0, 0, 0.9 }, { 0, 0, 0.9 } }, "main", 0, 0.45, 4, nil, facing)
	)
	for i = 1, n do
		local a = i / n * TAU
		local r = 4 * k
		table.insert(
			out,
			bit("Ball", { 0.45, 0.45, 0.45 }, {
				{ math.cos(a) * r, math.sin(a) * r, 1.2 },
				{ math.cos(a + 0.8) * r * 0.5, math.sin(a + 0.8) * r * 0.5, 1.2 },
				{ 0, 0, 1.2 },
			}, "main", 0.05 + (i % 3) * 0.03, 0.36, 0.1)
		)
	end
	return out
end

-- A plain hit: an impact star.
local function physical(k: number, n: number): { Bit }
	local out = { bit("Ball", { 1, 1, 1 }, { { 0, 0, 0 }, { 0, 0, 0 } }, "main", 0, 0.35, 6 * k) }
	for i = 1, n do
		local a = i / n * TAU
		local o = { math.cos(a) * 4 * k, (math.sin(a) * 0.8 + 0.3) * 4 * k, math.sin(a * 2) * 1.6 }
		table.insert(
			out,
			bit("Block", { 0.6, 0.6, 0.6 }, { { 0, 0, 0 }, o }, "main", 0, 0.4, 0.3, { math.deg(a), 90, 0 })
		)
	end
	return out
end

local RECIPES: { [string]: (number, number) -> { Bit } } = {
	Blaze = blaze,
	Frost = frost,
	Volt = volt,
	Gale = gale,
	Radiant = radiant,
	Void = void,
	Physical = physical,
}

-- Whether an element has its own effect (anything else uses Physical's).
function ElementFx.has(element: string): boolean
	return RECIPES[element] ~= nil
end

-- The bits for one hit. `big` (a weakness or a crit) makes it larger with more bits.
function ElementFx.bits(element: string, big: boolean): { Bit }
	local recipe = RECIPES[element] or physical
	local k = if big then 1.4 else 1
	local n = if big then 10 else 6
	return recipe(k, n)
end

export type FigurePiece = { name: string, pos: { number }, size: { number }, shape: string?, rot: { number }? }

-- The Echo that rises behind its user when they use a skill: a tall glowing figure with its arms up.
-- Offsets are from the user's feet, +Z behind them (the crew always faces -Z on the stage). BattleView
-- colors it in the skill's element and makes it see-through, like the design doc's Echoes.
function ElementFx.echoFigure(): { FigurePiece }
	-- A step to the right of its user: the close-up camera sits to the left, so the Echo doesn't block
	-- the view of whoever gets hit.
	return {
		{ name = "Trail", pos = { 2, 3.4, 1.5 }, size = { 2.2, 2.2, 2.2 }, shape = "Ball" },
		{ name = "Body", pos = { 2, 6, 1.5 }, size = { 3.2, 4.2, 1.6 } },
		{ name = "Head", pos = { 2, 9.2, 1.5 }, size = { 2.6, 2.6, 2.6 }, shape = "Ball" },
		{ name = "Arm", pos = { -0.6, 7.6, 1.5 }, size = { 0.9, 3.6, 0.9 }, rot = { 0, 0, -35 } },
		{ name = "Arm", pos = { 4.6, 7.6, 1.5 }, size = { 0.9, 3.6, 0.9 }, rot = { 0, 0, 35 } },
		{ name = "Eye", pos = { 1.45, 9.4, 0.3 }, size = { 0.5, 0.7, 0.3 } },
		{ name = "Eye", pos = { 2.55, 9.4, 0.3 }, size = { 0.5, 0.7, 0.3 } },
	}
end

-- Whether a party hit or heal should call up the user's Echo (skills do; a plain attack or the Rush don't).
function ElementFx.callsEcho(skill: string?): boolean
	return skill ~= nil and skill ~= "attack" and skill ~= "rush"
end

-- The longest any bit of this effect lasts, delay included.
function ElementFx.duration(bits: { Bit }): number
	local longest = 0
	for _, b in bits do
		longest = math.max(longest, b.delay + b.life)
	end
	return longest
end

return ElementFx
