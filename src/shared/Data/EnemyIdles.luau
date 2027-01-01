--!strict
-- Idle moves for every enemy on the battle stage (Logic/EnemyIdle has the kinds). `part` is a piece name
-- from Data/EnemyLooks; every piece with that name moves. `around` turns it round another piece's middle
-- (the clock hands round the clock face). Change freely: tests check every enemy has one and the names
-- are real.

-- selene: allow(incorrect_standard_library_use)
local EnemyIdle = if script
	then require(script.Parent.Parent.Logic.EnemyIdle)
	else require("../Logic/EnemyIdle")

type Move = EnemyIdle.Move

local idles: { [string]: { Move } } = {
	-- World 1, The After-Party
	PartyPopper = {
		{ part = "Streamer", kind = "sway", speed = 1.3, amount = 10 },
		{ part = "Confetti", kind = "bob", speed = 1.6, amount = 0.3 },
	},
	Wallflower = {
		{ part = "Petal", kind = "tremble", speed = 0.6, amount = 0.05 },
		{ part = "Leaf", kind = "sway", speed = 0.7, amount = 8 },
	},
	SkipTrack = {
		{ part = "Record", kind = "spin", speed = 0.8 },
		{ part = "Groove", kind = "spin", speed = 0.8 },
		{ part = "Scratch", kind = "spin", speed = 0.8, around = "Record" },
	},
	GhostGuest = {
		{ part = "Hem", kind = "sway", axis = "x", speed = 1.1, amount = 15 },
		{ part = "Pom", kind = "bob", speed = 1.5, amount = 0.2 },
	},
	PunchBowl = {
		{ part = "Ladle", kind = "sway", speed = 0.8, amount = 9 },
		{ part = "Ice", kind = "bob", speed = 1.2, amount = 0.15 },
	},
	LonelyJukebox = {
		{ part = "Record", kind = "spin", speed = 0.6 },
		{ part = "Tear", kind = "bob", speed = 0.5, amount = 0.3 },
	},
	CollectorW1 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 2, The Endless Exam
	PopQuiz = {
		{ part = "Arm", kind = "sway", speed = 1.4, amount = 14 },
		{ part = "Fold", kind = "tremble", speed = 0.5 },
	},
	RedPen = {
		{ part = "Circle", kind = "spin", axis = "y", speed = 0.35, around = "Barrel" },
		{ part = "Cap", kind = "bob", speed = 1, amount = 0.2 },
	},
	LateBell = {
		{ part = "Clapper", kind = "sway", speed = 2, amount = 18, around = "Dome" },
		{ part = "Ring", kind = "tremble", speed = 1.2, amount = 0.1 },
	},
	OverdueBook = {
		{ part = "Homework", kind = "bob", speed = 0.9, amount = 0.25 },
		{ part = "Ribbon", kind = "sway", speed = 1.1, amount = 10 },
	},
	GradeCurve = {
		{ part = "Arrow", kind = "bob", speed = 1.4, amount = 0.35 },
		{ part = "Goal", kind = "blink", speed = 1.2 },
	},
	FinalExam = {
		{ part = "HandMinute", kind = "spin", speed = 0.5, around = "Clock" },
		{ part = "HandHour", kind = "spin", speed = 0.08, around = "Clock" },
		{ part = "Pencil", kind = "sway", speed = 0.9, amount = 6 },
	},
	CollectorW2 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 3, The Big Stage
	SpotlightHog = {
		{ part = "Beam", kind = "blink", speed = 0.7 },
		{ part = "Lens", kind = "tremble", speed = 0.4, amount = 0.04 },
	},
	Heckler = {
		{ part = "Boo", kind = "bob", speed = 1.8, amount = 0.3 },
		{ part = "Number", kind = "tremble", speed = 0.5 },
	},
	ApplauseSign = {
		{ part = "Bulb", kind = "blink", speed = 1.6 },
	},
	MicFeedback = {
		{ part = "Screech", kind = "tremble", speed = 1.5, amount = 0.15 },
		{ part = "Grille", kind = "tremble", speed = 1, amount = 0.04 },
	},
	StageFright = {
		{ part = "Fold", kind = "tremble", speed = 1.2, amount = 0.1 },
		{ part = "Valance", kind = "tremble", speed = 0.6, amount = 0.04 },
	},
	TheCritic = {
		{ part = "Card", kind = "sway", speed = 0.6, amount = 7, around = "CardArm" },
		{ part = "Glint", kind = "blink", speed = 0.8 },
	},
	CollectorW3 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 4, The Dark Arcade
	GameOverScreen = {
		{ part = "Screen", kind = "blink", speed = 0.9 },
		{ part = "Knob", kind = "tremble", speed = 0.5, amount = 0.05 },
	},
	ClawGrabber = {
		{ part = "Claw", kind = "sway", speed = 0.9, amount = 12, around = "Cable" },
		{ part = "Prize", kind = "tremble", speed = 0.4, amount = 0.04 },
	},
	TokenGobbler = {
		{ part = "Token", kind = "bob", speed = 1.3, amount = 0.3 },
		{ part = "Slot", kind = "blink", speed = 1.1 },
	},
	OldHighScore = {
		{ part = "Header", kind = "blink", speed = 0.5 },
		{ part = "Cobweb", kind = "sway", speed = 0.6, amount = 8 },
	},
	ButtonMasher = {
		{ part = "Knob", kind = "sway", axis = "x", speed = 2.4, amount = 14, around = "Shaft" },
		{ part = "Button", kind = "bob", speed = 2.2, amount = 0.12 },
	},
	ClosingTime = {
		{ part = "Plug", kind = "sway", speed = 0.5, amount = 6, around = "Arm" },
		{ part = "Marquee", kind = "blink", speed = 0.7 },
	},
	CollectorW4 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 5, The Library Archive
	ShushingLamp = {
		{ part = "Bulb", kind = "blink", speed = 0.6 },
		{ part = "Pull", kind = "sway", speed = 0.8, amount = 10, around = "Chain" },
	},
	DueDateStamp = {
		{ part = "Handle", kind = "bob", speed = 1.4, amount = 0.3 },
		{ part = "Ink", kind = "tremble", speed = 0.5, amount = 0.05 },
	},
	DustJacket = {
		{ part = "Flap", kind = "sway", speed = 1.6, amount = 14 },
		{ part = "Dust", kind = "bob", speed = 0.9, amount = 0.4 },
	},
	CardCatalog = {
		{ part = "Card", kind = "bob", speed = 1.1, amount = 0.2 },
		{ part = "OpenDrawer", kind = "tremble", speed = 0.6, amount = 0.05 },
	},
	SortingCart = {
		{ part = "Book", kind = "tremble", speed = 0.7, amount = 0.06 },
		{ part = "Handle", kind = "sway", axis = "x", speed = 1.2, amount = 6 },
	},
	TheBigHush = {
		{ part = "Ribbon", kind = "sway", speed = 0.5, amount = 5 },
		{ part = "Dust", kind = "bob", speed = 0.6, amount = 0.5 },
	},
	CollectorW5 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 6, The Still Lake
	FlatRipple = {
		{ part = "Drop", kind = "bob", speed = 0.5, amount = 0.3 },
		{ part = "Crown", kind = "tremble", speed = 0.6, amount = 0.04 },
	},
	UnlitLantern = {
		{ part = "Tassel", kind = "sway", speed = 0.9, amount = 12, around = "Bottom" },
		{ part = "Glow", kind = "blink", speed = 0.4 },
	},
	PierPost = {
		{ part = "Sign", kind = "tremble", speed = 0.5, amount = 0.04 },
		{ part = "Gull", kind = "bob", speed = 1.2, amount = 0.3 },
	},
	DeflatedFloatie = {
		{ part = "Air", kind = "bob", speed = 1.4, amount = 0.4 },
		{ part = "Ring", kind = "bob", speed = 0.7, amount = 0.12 },
	},
	ColdNoodleKnot = {
		{ part = "Noodle", kind = "tremble", speed = 0.7, amount = 0.06 },
		{ part = "Chopstick", kind = "sway", axis = "x", speed = 0.8, amount = 6 },
	},
	LastLakeday = {
		{ part = "Car", kind = "sway", speed = 0.4, amount = 4 },
		{ part = "Bulb", kind = "blink", speed = 0.3 },
	},
	CollectorW6 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 7, The Blank Canvas
	GreyRoller = {
		{ part = "Roller", kind = "bob", speed = 0.8, amount = 0.15 },
		{ part = "Drip", kind = "blink", speed = 0.5 },
	},
	PermissionSlip = {
		{ part = "Flap", kind = "sway", axis = "x", speed = 0.9, amount = 8 },
		{ part = "Stamp", kind = "tremble", speed = 0.6, amount = 0.04 },
	},
	StickyNoteSwarm = {
		{ part = "Note", kind = "bob", speed = 1.6, amount = 0.3 },
		{ part = "Note", kind = "tremble", speed = 1.1, amount = 0.05 },
	},
	DriedBrush = {
		{ part = "Bristles", kind = "tremble", speed = 0.5, amount = 0.05 },
		{ part = "Flake", kind = "bob", speed = 0.7, amount = 0.3 },
	},
	EmptyFrame = {
		{ part = "Frame", kind = "sway", speed = 0.4, amount = 3 },
		{ part = "Sparkle", kind = "blink", speed = 0.6 },
	},
	OfficeHours = {
		{ part = "Shade", kind = "sway", speed = 0.35, amount = 4 },
		{ part = "Bulb", kind = "blink", speed = 0.3 },
		{ part = "Paper", kind = "bob", speed = 0.9, amount = 0.15 },
	},
	CollectorW7 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },

	-- World 8, The Silent City
	MuteButton = {
		{ part = "Button", kind = "tremble", speed = 0.9, amount = 0.05 },
		{ part = "Light", kind = "blink", speed = 0.5 },
	},
	GreyCan = {
		{ part = "Tab", kind = "sway", speed = 0.8, amount = 10 },
		{ part = "Bubble", kind = "bob", speed = 0.6, amount = 0.4 },
	},
	DoorlessHouse = {
		{ part = "Chimney", kind = "bob", speed = 0.5, amount = 0.15 },
		{ part = "Mat", kind = "tremble", speed = 0.7, amount = 0.04 },
	},
	PencilLine = {
		{ part = "Pencil", kind = "sway", speed = 0.6, amount = 5 },
		{ part = "Eraser", kind = "bob", speed = 0.6, amount = 0.1 },
	},
	ElevatorMusic = {
		{ part = "Note", kind = "bob", speed = 0.7, amount = 0.4 },
		{ part = "Grille", kind = "tremble", speed = 1.2, amount = 0.03 },
	},
	QuietArchitect = {
		{ part = "Baton", kind = "sway", speed = 0.45, amount = 6 },
		{ part = "Window", kind = "blink", speed = 0.3 },
		{ part = "Roof", kind = "bob", speed = 0.4, amount = 0.12 },
	},
	CollectorW8 = { { part = "Jar", kind = "sway", speed = 0.4, amount = 4 } },
}

return idles
