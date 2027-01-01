--!strict
-- What dresses up each world's Underside rooms (Logic/UndersideDecor). Kits live in Data/Kits.
-- corners: floor kits, one in each corner of a room, picked in turn so neighbors differ.
--   GreyJars in every world is a story hint (docs/STORY.md): someone is bottling feelings down here.
-- walls: wall kits, one on each wall to one side of the door gap. `y` is the height of their middle.
-- accents: colors handed to kits that take one (balloons, curtains, seats...).
-- centers: the centerpiece kit in the middle of each kind of room (Logic/UndersideDecor.centers).
--   `lift` raises the room's own prop (the gift) onto the kit. `accent` is the kit's glow color.
-- Placeholder art. Isaac owns the final look.

export type Dressing = {
	corners: { string },
	walls: { { kit: string, y: number } },
	accents: { { number } },
	centers: { [string]: { kit: string, lift: number?, accent: { number }? } },
}

local UndersideDecor: { [number]: Dressing } = {
	-- World 1, the After-Party: the party nobody wanted to leave early from.
	[1] = {
		corners = { "BalloonBunch", "SpeakerStack", "PartyTable", "GiftPile", "GreyJars" },
		walls = {
			{ kit = "Bunting", y = 9 },
			{ kit = "DiscoLight", y = 9 },
			{ kit = "PartySign", y = 6 },
		},
		accents = { { 255, 90, 170 }, { 120, 200, 255 }, { 190, 150, 250 }, { 250, 220, 90 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 255, 80, 200 } },
			battle = { kit = "DanceFloor", accent = { 255, 80, 200 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 210, 80 } },
			safe = { kit = "Lounge", accent = { 90, 200, 170 } },
			stairs = { kit = "Stairway", accent = { 120, 190, 255 } },
			boss = { kit = "JukeboxStage", accent = { 255, 80, 200 } },
		},
	},
	-- World 2, the Endless Exam: a school where every room is a test.
	[2] = {
		corners = { "DeskStack", "GiantPencil", "PaperPile", "BookTower", "GreyJars" },
		walls = {
			{ kit = "MiniBoard", y = 6 },
			{ kit = "WallClock", y = 8 },
			{ kit = "StarPoster", y = 5.5 },
			{ kit = "QuietSign", y = 8 },
		},
		accents = { { 250, 230, 140 }, { 190, 230, 170 }, { 170, 210, 255 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 255, 220, 90 } },
			battle = { kit = "ExamBubble", accent = { 255, 220, 90 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 220, 90 } },
			safe = { kit = "Lounge", accent = { 120, 170, 200 } },
			stairs = { kit = "Stairway", accent = { 255, 220, 90 } },
			boss = { kit = "FinalExamStage", accent = { 255, 220, 90 } },
		},
	},
	-- World 3, the Big Stage: a theater where every room has an audience.
	[3] = {
		corners = { "SpotlightStand", "CostumeRack", "PropTrunk", "TheaterSeats", "GreyJars" },
		walls = {
			{ kit = "WallCurtain", y = 5.5 },
			{ kit = "ShowPoster", y = 5.5 },
			{ kit = "DressingStar", y = 7 },
		},
		accents = { { 170, 30, 50 }, { 140, 30, 90 }, { 190, 60, 40 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 255, 196, 120 } },
			battle = { kit = "RoundStage", accent = { 255, 196, 120 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 196, 120 } },
			safe = { kit = "Lounge", accent = { 150, 40, 60 } },
			stairs = { kit = "Stairway", accent = { 255, 245, 210 } },
			boss = { kit = "CriticStage", accent = { 255, 196, 120 } },
		},
	},
	-- World 4, the Dark Arcade: an arcade where every game gave up.
	[4] = {
		corners = { "ArcadeCabinet", "TicketPile", "PlushPile", "ArcadeCabinet", "GreyJars" },
		walls = {
			{ kit = "InsertCoin", y = 8 },
			{ kit = "HighScorePoster", y = 5.5 },
			{ kit = "PixelArrow", y = 7 },
		},
		accents = { { 90, 190, 255 }, { 160, 255, 120 }, { 255, 160, 50 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 255, 160, 50 } },
			battle = { kit = "PixelCarpet", accent = { 255, 160, 50 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 160, 50 } },
			safe = { kit = "Lounge", accent = { 70, 150, 170 } },
			stairs = { kit = "Stairway", accent = { 90, 190, 255 } },
			boss = { kit = "ClosingStage", accent = { 255, 160, 50 } },
		},
	},
	-- World 5, the Library Archive: a library where every book is being put away for good.
	[5] = {
		corners = { "ArchiveShelf", "ArchiveBoxes", "ArchiveLamp", "BookPile", "GreyJars" },
		walls = {
			{ kit = "ShushSign", y = 8 },
			{ kit = "ReadPoster", y = 5.5 },
			{ kit = "DueSlips", y = 6 },
		},
		accents = { { 240, 200, 120 }, { 190, 170, 255 }, { 235, 80, 90 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 240, 200, 120 } },
			battle = { kit = "StoryRug", accent = { 240, 200, 120 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 240, 200, 120 } },
			safe = { kit = "Lounge", accent = { 110, 150, 120 } },
			stairs = { kit = "Stairway", accent = { 190, 170, 255 } },
			boss = { kit = "HushStage", accent = { 235, 80, 90 } },
		},
	},
	-- World 6, the Still Lake: the Lakeday fair that never happened, frozen on still water.
	[6] = {
		corners = { "FairStall", "LanternPost", "MooringPost", "FloatiePile", "GreyJars" },
		walls = {
			{ kit = "NoSwimSign", y = 6 },
			{ kit = "LakedayPoster", y = 5.5 },
			{ kit = "LanternString", y = 9 },
		},
		accents = { { 255, 170, 80 }, { 120, 220, 230 }, { 255, 110, 120 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 120, 220, 230 } },
			battle = { kit = "GlassPond", accent = { 255, 170, 80 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 170, 80 } },
			safe = { kit = "Lounge", accent = { 120, 170, 150 } },
			stairs = { kit = "Stairway", accent = { 150, 210, 230 } },
			boss = { kit = "WheelStage", accent = { 255, 130, 60 } },
		},
	},
	-- World 7, the Blank Canvas: Ms. Hale's old art room turning into a tidy grey office.
	[7] = {
		corners = { "GreyEasel", "FilingCabinet", "OfficeDesk", "PaintCans", "GreyJars" },
		walls = {
			{ kit = "ApprovedNotice", y = 6 },
			{ kit = "PaintedOverPainting", y = 6.5 },
			{ kit = "StickyNoteWall", y = 5.5 },
		},
		accents = { { 70, 220, 200 }, { 255, 210, 90 }, { 235, 80, 90 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 70, 220, 200 } },
			battle = { kit = "DropCloth", accent = { 70, 220, 200 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 210, 90 } },
			safe = { kit = "Lounge", accent = { 150, 170, 160 } },
			stairs = { kit = "Stairway", accent = { 190, 196, 206 } },
			boss = { kit = "DeskStage", accent = { 70, 220, 200 } },
		},
	},
	-- World 8, the Silent City: Augustin Pale's pencil city under the lake. Lit windows come separately
	-- (UndersideDecor.windows), one per rallied friend, in the start room.
	[8] = {
		corners = { "RowHouse", "CalmMachine", "DarkLamp", "DraftingTable", "GreyJars" },
		walls = {
			{ kit = "BlueprintSheet", y = 6 },
			{ kit = "QuietSign", y = 6 },
			{ kit = "CityPoster", y = 6 },
		},
		accents = { { 255, 200, 90 }, { 190, 210, 225 }, { 240, 120, 170 } },
		centers = {
			start = { kit = "ArrivalCircle", accent = { 255, 200, 90 } },
			battle = { kit = "EmptyCrossing", accent = { 255, 200, 90 } },
			treasure = { kit = "Pedestal", lift = 1.2, accent = { 255, 200, 90 } },
			safe = { kit = "Lounge", accent = { 240, 190, 120 } },
			stairs = { kit = "Stairway", accent = { 190, 210, 225 } },
			boss = { kit = "PlanStage", accent = { 255, 200, 90 } },
		},
	},
}

return UndersideDecor
