--!strict
-- Side Bonds: people with their own storylines who never join the night party (see Logic/SideBonds).
-- Each one has a stat they care about (gates), a weekly-ish schedule, a story beat per rank, and perks.
-- Their scenes are normal Data/Dialogue files; the speaker id is the key here ("Rosa").
-- Friendship only, never romance (CLAUDE.md content rules). The top rank is a "best friends" scene.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local SideBonds = if script
	then require(script.Parent.Parent.Logic.SideBonds)
	else require("../Logic/SideBonds")

local Defs: { [string]: SideBonds.Def } = {
	Rosa = {
		id = "Rosa",
		name = "Rosa Quintero",
		role = "Art club senior",
		look = "Paint on her sneakers, a cardigan covered in pins, a pencil behind each ear",
		problem = "Hasn't finished a single piece in months because she's scared it won't be good enough",
		color = { 240, 120, 170 },
		-- Art corner, Courtyard, then a day off, repeating. Theo is never at the Courtyard the same day.
		schedule = { "Art corner", "Courtyard", false },
		chat = "RosaChat",
		intro = "RosaIntro",
		story = { "RosaRank1", "RosaRank2", "RosaRank3", "RosaRank4" },
		casual = { "RosaDoodleDuel", "RosaSwatches" },
		finale = "RosaFinale",
		gates = {
			{ atRank = 0, stat = "Style", need = 1, dialogue = "RosaNotYet" },
			{ atRank = 3, stat = "Style", need = 2, dialogue = "RosaSketchbookShy" },
		},
		perks = {
			[2] = {
				id = "freshEyes",
				name = "Fresh Eyes",
				text = "Every time you gain Style, you get 1 extra point.",
				kind = "statBonus",
				stat = "Style",
				amount = 1,
			},
			[3] = {
				id = "colorTheory",
				name = "Color Theory",
				text = "Your Echo skills cost 1 less SP in battle.",
				kind = "spDiscount",
				amount = 1,
			},
			[4] = {
				id = "rosaTitle",
				name = "Rosa's Muse",
				text = "You get the title Rosa's Muse over your head.",
				kind = "title",
				title = "Rosa's Muse",
			},
			[5] = {
				id = "masterpiece",
				name = "Masterpiece",
				text = "Rush hits 25% harder. Strike a pose!",
				kind = "rushBoost",
				amount = 25,
			},
		},
	},
}

return Defs
