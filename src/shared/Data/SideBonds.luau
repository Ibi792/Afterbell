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
		gifts = { [3] = "RosasBrush" }, -- Data/Gear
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
	Okafor = {
		id = "Okafor",
		name = "Ms. Okafor",
		role = "School librarian",
		look = "Round glasses on a beaded chain, a cardigan with a book pin, always carrying a stack of returns",
		problem = "Retiring at the end of the year and scared nobody will care about the library once she's gone",
		color = { 120, 170, 240 },
		schedule = { "Book cart", false, "Book cart" },
		chat = "OkaforChat",
		intro = "OkaforIntro",
		story = { "OkaforRank1", "OkaforRank2", "OkaforRank3", "OkaforRank4" },
		casual = { "OkaforBookSort", "OkaforRiddle" },
		finale = "OkaforFinale",
		gates = {
			{ atRank = 0, stat = "Smarts", need = 1, dialogue = "OkaforNotYet" },
			{ atRank = 3, stat = "Smarts", need = 2, dialogue = "OkaforArchiveShy" },
		},
		gifts = { [3] = "LibraryCard" }, -- Data/Gear
		perks = {
			[2] = {
				id = "studyBuddy",
				name = "Study Buddy",
				text = "Every time you gain Smarts, you get 1 extra point.",
				kind = "statBonus",
				stat = "Smarts",
				amount = 1,
			},
			[3] = {
				id = "marginNotes",
				name = "Margin Notes",
				text = "The morning quiz greys out one wrong answer.",
				kind = "quizHint",
			},
			[4] = {
				id = "bookworm",
				name = "Bookworm",
				text = "You get 15% more XP from fights.",
				kind = "xpBonus",
				amount = 15,
			},
			[5] = {
				id = "okaforTitle",
				name = "Library Legend",
				text = "You get the title Library Legend over your head.",
				kind = "title",
				title = "Library Legend",
			},
		},
	},
	Dale = {
		id = "Dale",
		name = "Coach Dale",
		role = "Gym coach",
		look = "Whistle, sweatband, a clipboard covered in doodled arrows",
		problem = "Yells to push kids harder, then can't work out why fewer of them come to practice",
		color = { 240, 150, 60 },
		schedule = { false, "Bleachers", "Bleachers" },
		chat = "DaleChat",
		intro = "DaleIntro",
		story = { "DaleRank1", "DaleRank2", "DaleRank3", "DaleRank4" },
		casual = { "DaleDrills", "DaleWaterBreak" },
		finale = "DaleFinale",
		gates = {
			{ atRank = 0, stat = "Nerve", need = 1, dialogue = "DaleNotYet" },
			{ atRank = 3, stat = "Nerve", need = 2, dialogue = "DaleWhistleShy" },
		},
		gifts = { [3] = "CoachWhistle" }, -- Data/Gear
		perks = {
			[2] = {
				id = "pepTalk",
				name = "Pep Talk",
				text = "Every time you gain Nerve, you get 1 extra point.",
				kind = "statBonus",
				stat = "Nerve",
				amount = 1,
			},
			[3] = {
				id = "warmUp",
				name = "Warm-Up",
				text = "You start every fight with 20 more max HP.",
				kind = "hpBonus",
				amount = 20,
			},
			[4] = {
				id = "secondWind",
				name = "Second Wind",
				text = "Every other Underside floor doesn't make you tired.",
				kind = "fatigueGuard",
			},
			[5] = {
				id = "daleTitle",
				name = "Team Captain",
				text = "You get the title Team Captain over your head.",
				kind = "title",
				title = "Team Captain",
			},
		},
	},
	Pip = {
		id = "Pip",
		name = "Pip Alvarez",
		role = "First-year who runs lost and found",
		look = "Oversized hoodie, a lanyard full of found keychains, a checklist for everything",
		problem = "Feels invisible: everyone walks past the lost and found desk without even saying hi",
		color = { 150, 210, 90 },
		schedule = { "Lost and found", "Lost and found", false },
		chat = "PipChat",
		intro = "PipIntro",
		story = { "PipRank1", "PipRank2", "PipRank3", "PipRank4" },
		casual = { "PipSorting", "PipMystery" },
		finale = "PipFinale",
		gates = {
			{ atRank = 0, stat = "Heart", need = 1, dialogue = "PipNotYet" },
			{ atRank = 3, stat = "Heart", need = 2, dialogue = "PipHoodieShy" },
		},
		gifts = { [3] = "LuckyKey" }, -- Data/Gear
		perks = {
			[2] = {
				id = "kindWords",
				name = "Kind Words",
				text = "Every time you gain Heart, you get 1 extra point.",
				kind = "statBonus",
				stat = "Heart",
				amount = 1,
			},
			[3] = {
				id = "findersKeepers",
				name = "Finders Keepers",
				text = "Enemies drop snacks a bit more often.",
				kind = "dropBonus",
				amount = 10,
			},
			[4] = {
				id = "goodDeals",
				name = "Good Deals",
				text = "Snacks cost 20% less at the snack machine.",
				kind = "shopDiscount",
				amount = 20,
			},
			[5] = {
				id = "pipTitle",
				name = "Pip's Hero",
				text = "You get the title Pip's Hero over your head.",
				kind = "title",
				title = "Pip's Hero",
			},
		},
	},
	Hollis = {
		id = "Hollis",
		name = "Mr. Hollis",
		role = "Arcade owner",
		look = "Bowling shirt, a fanny pack full of tokens, high score initials on his name tag",
		problem = "The arcade keeps getting quieter, and he's scared the place he loves is going out of style",
		color = { 180, 120, 240 },
		schedule = { "Arcade counter" },
		chat = "HollisChat",
		intro = "HollisIntro",
		story = { "HollisRank1", "HollisRank2", "HollisRank3", "HollisRank4" },
		casual = { "HollisHighScore", "HollisTokens" },
		finale = "HollisFinale",
		gates = {},
		gifts = { [3] = "Joystick" }, -- Data/Gear
		perks = {
			[2] = {
				id = "highScore",
				name = "High Score",
				text = "You get 20% more Marks from fights.",
				kind = "marksBonus",
				amount = 20,
			},
			[3] = {
				id = "comboMeter",
				name = "Combo Meter",
				text = "Nailing a timing tap does 10% more damage.",
				kind = "timingBoost",
				amount = 10,
			},
			[4] = {
				id = "fastFingers",
				name = "Fast Fingers",
				text = "You get +2 speed in battle.",
				kind = "speedBonus",
				amount = 2,
			},
			[5] = {
				id = "hollisTitle",
				name = "Arcade Legend",
				text = "You get the title Arcade Legend over your head.",
				kind = "title",
				title = "Arcade Legend",
			},
		},
	},
	Lim = {
		id = "Lim",
		name = "Mrs. Lim",
		role = "Lunch lady",
		look = "Flowery apron, hairnet, a tiny notebook of recipes in her pocket, always humming",
		problem = "Dreams of opening her own little noodle stand, but thinks it's too late to try",
		color = { 240, 120, 90 },
		schedule = { "Lunch counter", "Lunch counter", false },
		chat = "LimChat",
		intro = "LimIntro",
		story = { "LimRank1", "LimRank2", "LimRank3", "LimRank4" },
		casual = { "LimTasteTest", "LimDishes" },
		finale = "LimFinale",
		gates = {
			{ atRank = 0, stat = "Nerve", need = 1, dialogue = "LimNotYet" },
			{ atRank = 3, stat = "Nerve", need = 2, dialogue = "LimNotYetFair" },
		},
		gifts = { [3] = "BigLadle" }, -- Data/Gear
		perks = {
			[2] = {
				id = "secondHelping",
				name = "Second Helping",
				text = "Every time you gain Nerve, you get 1 extra point.",
				kind = "statBonus",
				stat = "Nerve",
				amount = 1,
			},
			[3] = {
				id = "homeCooking",
				name = "Home Cooking",
				text = "Snacks you use in fights restore 25% more.",
				kind = "itemBoost",
				amount = 25,
			},
			[4] = {
				id = "packedLunch",
				name = "Packed Lunch",
				text = "You get a free Juice Box every morning.",
				kind = "dailySnack",
			},
			[5] = {
				id = "limTitle",
				name = "Lunch Legend",
				text = "You get the title Lunch Legend over your head.",
				kind = "title",
				title = "Lunch Legend",
			},
		},
	},
	Joe = {
		id = "Joe",
		name = "Grandpa Joe",
		role = "Crossing guard",
		look = "Bright orange vest, a giant stop sign, a cap with pins from every place he's been",
		problem = "Waves at every kid all day, then goes home to a quiet house since his grandkids moved away",
		color = { 255, 150, 40 },
		schedule = { "Crosswalk", "Crosswalk", "Crosswalk", false },
		chat = "JoeChat",
		intro = "JoeIntro",
		story = { "JoeRank1", "JoeRank2", "JoeRank3", "JoeRank4" },
		casual = { "JoeWaves", "JoeStories" },
		finale = "JoeFinale",
		gates = {},
		gifts = { [3] = "StopSign" }, -- Data/Gear
		perks = {
			[2] = {
				id = "spareChange",
				name = "Spare Change",
				text = "You get 15% more Marks from fights.",
				kind = "marksBonus",
				amount = 15,
			},
			[3] = {
				id = "lookBothWays",
				name = "Look Both Ways",
				text = "In fights, enemy cards show what they're weak to.",
				kind = "scout",
			},
			[4] = {
				id = "brightVest",
				name = "Bright Vest",
				text = "You start every fight with 15 more max HP.",
				kind = "hpBonus",
				amount = 15,
			},
			[5] = {
				id = "joeTitle",
				name = "Crosswalk Hero",
				text = "You get the title Crosswalk Hero over your head.",
				kind = "title",
				title = "Crosswalk Hero",
			},
		},
	},
}

return Defs
