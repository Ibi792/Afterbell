--!strict
-- Room pieces for Underside floors, by world and room kind. FloorGen shuffles these onto each floor.
-- Names are placeholders for greybox rooms until Isaac's Studio maps replace them. Add or rename freely.
--
-- Kinds:
--   start    where you arrive on the floor
--   battle   ordinary rooms, enemies wander here
--   treasure a room with a goodie in it
--   safe     no enemies; rest and save here (one per floor)
--   stairs   the way up (the farthest room from the start)
--   boss     the room at the very top where the world's boss waits

export type Kind = "start" | "battle" | "treasure" | "safe" | "stairs" | "boss"
export type PieceSet = { [string]: { string } } -- Kind -> piece names

local FloorPieces: { [string]: PieceSet } = {
	-- World 1: the party nobody wanted to leave early from.
	World1 = {
		start = { "Front Door", "Coat Rack Entry" },
		battle = {
			"Dance Floor",
			"Snack Table",
			"Balloon Hall",
			"Photo Booth",
			"Streamer Maze",
			"Karaoke Corner",
			"Pizza Pile",
			"Bounce Room",
		},
		treasure = { "Gift Table", "Goodie Bag Closet" },
		safe = { "Quiet Hallway", "Backyard Bench" },
		stairs = { "Staircase", "Spiral Stairs" },
		boss = { "Main Stage" },
	},
	-- World 2: the exam that never ends. A school where every room is a test.
	World2 = {
		start = { "Sign-In Desk", "Homeroom Door" },
		battle = {
			"Desk Rows",
			"Locker Maze",
			"Pencil Sharpener Hall",
			"Flash Card Library",
			"Science Lab",
			"Bubble Sheet Room",
			"Hall Pass Line",
			"Study Hall",
		},
		treasure = { "Lost Homework Box", "Gold Star Cabinet" },
		safe = { "Nurse's Office", "Recess Bench" },
		stairs = { "Up Staircase", "Fire Stairs" },
		boss = { "Exam Hall" },
	},
	-- World 3: the show that never ends. A theater where every room has an audience.
	World3 = {
		start = { "Stage Door", "Ticket Booth" },
		battle = {
			"Orchestra Pit",
			"Prop Closet",
			"Costume Racks",
			"Balcony Seats",
			"Trapdoor Hall",
			"Lighting Rig",
			"Rehearsal Room",
			"Velvet Hallway",
		},
		treasure = { "Flower Bouquet Table", "Star Dressing Room" },
		safe = { "Green Room", "Quiet Wings" },
		stairs = { "Spiral Catwalk", "Backstage Stairs" },
		boss = { "Main Stage Spotlight" },
	},
	-- World 4: the arcade where every game gave up. Every room is a machine nobody plays anymore.
	World4 = {
		start = { "Front Counter", "Token Booth" },
		battle = {
			"Racing Row",
			"Claw Corner",
			"Pinball Alley",
			"Skee Ramp Lane",
			"Air Hockey Court",
			"Dance Pad Stage",
			"Ticket River",
			"Retro Corner",
		},
		treasure = { "Prize Shelf", "Ticket Vault" },
		safe = { "Break Room", "Snack Nook" },
		stairs = { "Neon Escalator", "Back Office Stairs" },
		boss = { "Last Cabinet" },
	},
	-- World 5: the library where every book is being put away for good. The quiet gets louder each floor.
	World5 = {
		start = { "Front Desk", "Book Return" },
		battle = {
			"Reading Room",
			"Stacks Maze",
			"Map Room",
			"Periodicals",
			"Rare Books",
			"Story Corner",
			"Microfilm Booth",
			"Quiet Study",
		},
		treasure = { "Lost and Found Shelf", "Locked Case" },
		safe = { "Window Seat", "Beanbag Nook" },
		stairs = { "Rolling Ladder", "Spiral Stacks" },
		boss = { "The Closed Stacks" },
	},
	-- World 6: the Lakeday fair that never happened, frozen on a lake gone flat as glass.
	World6 = {
		start = { "Pier Steps", "Ticket Booth" },
		battle = {
			"The Pier",
			"Lantern Row",
			"Empty Stalls",
			"Boathouse",
			"Duck Pond Game",
			"Bandstand",
			"Fishing Dock",
			"Glass Shallows",
		},
		treasure = { "Prize Tent", "Lost Tackle Box" },
		safe = { "Picnic Blanket", "Rowboat" },
		stairs = { "Diving Board", "Slipway" },
		boss = { "The Fairground Wheel" },
	},
	-- World 7: Ms. Hale's old art room, turning into a tidy grey office the deeper you go.
	World7 = {
		start = { "Art Room Door", "Sign-In Desk" },
		battle = {
			"The Gallery",
			"Hall of Desks",
			"Memo Room",
			"Easel Row",
			"Filing Room",
			"Drying Rack",
			"Copy Room",
			"Painted-Over Mural",
		},
		treasure = { "Supply Closet", "Lost and Found" },
		safe = { "Sink Corner", "Break Room" },
		stairs = { "Stepladder", "Back Stairwell" },
		boss = { "The Principal's Office" },
	},
	-- World 8: Augustin Pale's silent city under the lake. Flat grey roofs, streets with no doors.
	World8 = {
		start = { "The Empty Square", "Bus Stop With No Bus" },
		battle = {
			"The Quiet Office",
			"The Waiting Room",
			"Doorless Street",
			"Grey Roofs",
			"The Long Hallway",
			"Elevator Lobby",
			"Parking Lot",
			"Blueprint Row",
		},
		treasure = { "The Drawing Desk", "Lost Property" },
		safe = { "Park Bench", "The Lit Window" },
		stairs = { "Fire Escape", "Rooftop Ladder" },
		boss = { "The Middle of the City" },
	},
}

return FloorPieces
