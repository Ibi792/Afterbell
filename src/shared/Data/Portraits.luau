--!strict
-- Character portraits for talks and big moments (Notebook Riot, DESIGN.md). Flat cut-out art built only
-- from boxes, round shapes and rings, so the game draws it with plain UI frames and nothing is uploaded.
-- Every number is on a 300 x 330 canvas (x right, y down). Logic/Portrait adds the face for a mood.
-- Mockup: https://claude.ai/artifact/T64xecss2rQkUz5mHDtJgu (v2 Portraits row).
--
-- A shape: x, y = top left; w, h = size; color = { r, g, b }; corner = rounded corner radius (px), or
-- round = true for a fully rounded shape; rot = degrees; ring = outline thickness (no fill);
-- edge = a paper outline (the cut-out sticker edge).
-- `back` draws behind the head, `front` over it (hair fringes, glasses). `head` is the face's skin.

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
}

export type Portrait = {
	skin: { number },
	top: { number }, -- shirt, hoodie or jacket
	back: { Shape },
	front: { Shape },
	browY: number?, -- moves the brows and eyes down a little (glasses)
}

local PAPER = { 255, 246, 228 }
local INK = { 27, 21, 48 }

local Portraits: { [string]: Portrait } = {
	-- Juno Vale: choppy plum bob, a teal streak, pink headphones around her neck, yellow hoodie.
	Juno = {
		skin = { 242, 220, 198 },
		top = { 255, 200, 90 },
		back = {
			{ x = 66, y = 206, w = 168, h = 66, color = { 255, 79, 154 }, round = true, ring = 13 },
			{ x = 66, y = 62, w = 168, h = 176, color = { 58, 31, 77 }, corner = 60 },
		},
		front = {
			{ x = 80, y = 66, w = 76, h = 44, color = { 58, 31, 77 }, rot = -16 },
			{ x = 136, y = 60, w = 62, h = 46, color = { 58, 31, 77 }, rot = 8 },
			{ x = 182, y = 74, w = 40, h = 44, color = { 58, 31, 77 }, rot = 26 },
			{ x = 110, y = 66, w = 12, h = 58, color = { 18, 181, 176 }, rot = -16 },
		},
	},
	-- Theo Banks: tall dark quiff, teal shades pushed up on his head, mint jacket.
	Theo = {
		skin = { 141, 90, 59 },
		top = { 110, 200, 160 },
		back = {},
		front = {
			{ x = 86, y = 58, w = 128, h = 54, color = { 43, 26, 20 }, corner = 30 },
			{ x = 120, y = 22, w = 70, h = 64, color = { 43, 26, 20 }, corner = 30, rot = 14 },
			{ x = 96, y = 92, w = 108, h = 14, color = INK, corner = 7 },
			{ x = 104, y = 84, w = 36, h = 26, color = { 18, 181, 176 }, corner = 10, edge = 4 },
			{ x = 160, y = 84, w = 36, h = 26, color = { 18, 181, 176 }, corner = 10, edge = 4 },
		},
	},
	-- Priya Nand: high black ponytail, round glasses, blue blazer with a white collar.
	Priya = {
		skin = { 198, 139, 94 },
		top = { 120, 150, 255 },
		back = {
			{ x = 112, y = 232, w = 38, h = 46, color = PAPER, rot = -30 },
			{ x = 150, y = 232, w = 38, h = 46, color = PAPER, rot = 30 },
			{ x = 186, y = 40, w = 64, h = 64, color = { 30, 20, 36 }, round = true },
			{ x = 200, y = 80, w = 40, h = 150, color = { 30, 20, 36 }, corner = 20, rot = 8 },
		},
		front = {
			{ x = 80, y = 70, w = 140, h = 50, color = { 30, 20, 36 }, corner = 40 },
			{ x = 106, y = 138, w = 36, h = 30, color = INK, round = true, ring = 4 },
			{ x = 158, y = 138, w = 36, h = 30, color = INK, round = true, ring = 4 },
			{ x = 140, y = 150, w = 20, h = 4, color = INK },
		},
		browY = 2,
	},
	-- Ms. Hale (Data/StoryCast): a tight ash-blonde bun, thin square glasses, a slate blazer with a pale
	-- Stillwater pin, and one old fleck of teal paint on her collar she never noticed.
	Hale = {
		skin = { 236, 208, 186 },
		top = { 74, 82, 102 },
		back = {
			{ x = 112, y = 232, w = 38, h = 46, color = PAPER, rot = -30 },
			{ x = 150, y = 232, w = 38, h = 46, color = PAPER, rot = 30 },
			{ x = 196, y = 262, w = 22, h = 22, color = { 214, 222, 230 }, round = true, edge = 3 },
			{ x = 128, y = 262, w = 9, h = 9, color = { 18, 181, 176 }, round = true },
			{ x = 114, y = 18, w = 72, h = 62, color = { 196, 176, 132 }, round = true },
		},
		front = {
			{ x = 84, y = 64, w = 132, h = 50, color = { 196, 176, 132 }, corner = 30 },
			{ x = 84, y = 92, w = 18, h = 66, color = { 196, 176, 132 }, corner = 9 },
			{ x = 198, y = 92, w = 18, h = 66, color = { 196, 176, 132 }, corner = 9 },
			{ x = 104, y = 140, w = 38, h = 24, color = INK, corner = 3, ring = 3 },
			{ x = 158, y = 140, w = 38, h = 24, color = INK, corner = 3, ring = 3 },
			{ x = 142, y = 150, w = 16, h = 3, color = INK },
		},
		browY = 2,
	},
}

return Portraits
