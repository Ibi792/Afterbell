--!strict
-- Builds a portrait (Data/Portraits) for a mood into a flat list of shapes, back to front, on the
-- 300 x 330 canvas. The client turns each shape into a UI frame (PortraitView).
-- Anyone without a drawn portrait (side Bond people) gets a plain one in their own color.

local Portrait = {}

Portrait.WIDTH = 300
Portrait.HEIGHT = 330
Portrait.MOODS = { "normal", "smirk", "worried", "shocked" }

local PAPER = { 255, 246, 228 }
local INK = { 27, 21, 48 }
local BLUSH = { 255, 143, 184 }

export type Shape = {
	x: number,
	y: number,
	w: number,
	h: number,
	color: { number },
	corner: number?,
	round: boolean?,
	rot: number?,
	ring: number?,
	edge: number?,
	alpha: number?, -- 0 = solid, 1 = invisible
}

type Face = {
	browY: number,
	browYR: number,
	browL: number,
	browR: number,
	eyeW: number,
	eyeH: number,
	eyeHR: number,
	mouthW: number,
	mouthH: number,
	mouthR: number,
	mouthRot: number,
	mouthY: number,
}

-- Same numbers as the mockup's Portrait board.
local FACES: { [string]: Face } = {
	normal = {
		browY = 126,
		browYR = 126,
		browL = 0,
		browR = 0,
		eyeW = 13,
		eyeH = 20,
		eyeHR = 20,
		mouthW = 28,
		mouthH = 7,
		mouthR = 4,
		mouthRot = 0,
		mouthY = 192,
	},
	smirk = {
		browY = 128,
		browYR = 120,
		browL = 0,
		browR = -14,
		eyeW = 13,
		eyeH = 20,
		eyeHR = 10,
		mouthW = 32,
		mouthH = 7,
		mouthR = 4,
		mouthRot = -12,
		mouthY = 190,
	},
	worried = {
		browY = 124,
		browYR = 124,
		browL = -18,
		browR = 18,
		eyeW = 12,
		eyeH = 16,
		eyeHR = 16,
		mouthW = 22,
		mouthH = 12,
		mouthR = 10,
		mouthRot = 0,
		mouthY = 192,
	},
	shocked = {
		browY = 116,
		browYR = 116,
		browL = -10,
		browR = 10,
		eyeW = 17,
		eyeH = 26,
		eyeHR = 26,
		mouthW = 24,
		mouthH = 28,
		mouthR = 14,
		mouthRot = 0,
		mouthY = 186,
	},
}

function Portrait.isMood(mood: any): boolean
	return type(mood) == "string" and FACES[mood] ~= nil
end

-- A plain portrait for someone without drawn art: short dark hair, a top in their color.
function Portrait.plain(color: { number }?): any
	return {
		skin = { 232, 196, 164 },
		top = color or { 200, 200, 220 },
		back = { { x = 74, y = 66, w = 152, h = 120, color = { 60, 40, 32 }, corner = 60 } },
		front = { { x = 82, y = 66, w = 136, h = 46, color = { 60, 40, 32 }, corner = 30 } },
	}
end

-- The shapes for a portrait in a mood (unknown moods fall back to "normal").
function Portrait.build(def: any, mood: string?): { Shape }
	local f = FACES[mood or "normal"] or FACES.normal
	local shift = def.browY or 0
	local out: { Shape } = {}
	local function add(s: any)
		table.insert(out, table.clone(s))
	end
	-- Body, then whatever sits behind the head, then the neck and head.
	add({ x = 34, y = 226, w = 232, h = 130, color = def.top, corner = 70, edge = 6 })
	for _, s in def.back do
		add(s)
	end
	add({ x = 128, y = 196, w = 44, h = 46, color = def.skin })
	add({ x = 84, y = 78, w = 132, h = 142, color = def.skin, round = true })
	for _, s in def.front do
		add(s)
	end
	-- The face.
	add({ x = 106, y = f.browY + shift, w = 30, h = 7, color = INK, corner = 4, rot = f.browL })
	add({ x = 164, y = f.browYR + shift, w = 30, h = 7, color = INK, corner = 4, rot = f.browR })
	local eyeY = 144 + shift
	add({ x = 124 - f.eyeW / 2, y = eyeY, w = f.eyeW, h = f.eyeH, color = INK, corner = 8 })
	add({ x = 176 - f.eyeW / 2, y = eyeY, w = f.eyeW, h = f.eyeHR, color = INK, corner = 8 })
	add({ x = 104, y = 172, w = 18, h = 10, color = BLUSH, round = true, alpha = 0.3 })
	add({ x = 178, y = 172, w = 18, h = 10, color = BLUSH, round = true, alpha = 0.3 })
	add({
		x = 150 - f.mouthW / 2,
		y = f.mouthY,
		w = f.mouthW,
		h = f.mouthH,
		color = INK,
		corner = f.mouthR,
		rot = f.mouthRot,
	})
	return out
end

-- For whoever is speaking: their drawn portrait, a plain one in `color`, or nil (the Narrator).
function Portrait.forSpeaker(portraits: { [string]: any }, speaker: string, color: { number }?): any?
	if speaker == "Narrator" then
		return nil
	end
	return portraits[speaker] or Portrait.plain(color)
end

-- Checks a portrait's shapes stay on the canvas and are well formed (tests).
function Portrait.validate(def: any): { string }
	local problems = {}
	for _, mood in Portrait.MOODS do
		for i, s in Portrait.build(def, mood) do
			for _, k in { "x", "y", "w", "h" } do
				if type(s[k]) ~= "number" then
					table.insert(problems, string.format("%s shape %d: %s missing", mood, i, k))
				end
			end
			if s.w <= 0 or s.h <= 0 then
				table.insert(problems, string.format("%s shape %d: empty", mood, i))
			end
			if s.x + s.w < 0 or s.x > Portrait.WIDTH or s.y + s.h < 0 or s.y > Portrait.HEIGHT then
				table.insert(problems, string.format("%s shape %d: off the canvas", mood, i))
			end
			if type(s.color) ~= "table" or #s.color ~= 3 then
				table.insert(problems, string.format("%s shape %d: bad color", mood, i))
			end
		end
	end
	return problems
end

Portrait.PAPER = PAPER
Portrait.INK = INK

return Portrait
