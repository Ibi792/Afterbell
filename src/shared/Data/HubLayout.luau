--!strict
-- Greybox hub: classroom, hallway, stairs, rooftop, and one town street. All sizes in studs.
-- Placeholder until Isaac's Studio maps replace it (drop a model named "Hub" in Workspace and this is skipped).
--
-- Map from above (north is up, -Z):
--
--                         [ Classroom ]
--   [ Rooftop ][ Stairs ][ Hallway (spawn) ][ Town street ................ ]

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local HubBuilder = if script
	then require(script.Parent.Parent.Logic.HubBuilder)
	else require("../Logic/HubBuilder")

type Prop = HubBuilder.Prop

local CREAM = { 245, 238, 222 }
local WOOD = { 196, 150, 104 }
local TILE = { 214, 222, 230 }
local SKY = { 170, 200, 235 }

local props: { Prop } = {
	-- Classroom
	{
		name = "Chalkboard",
		zone = "Classroom",
		x = 0,
		z = -38.75,
		w = 24,
		d = 0.5,
		h = 6,
		lift = 3,
		color = { 40, 70, 55 },
	},
	{
		name = "TeacherDesk",
		zone = "Classroom",
		x = 0,
		z = -33,
		w = 8,
		d = 3,
		h = 3,
		color = WOOD,
		material = "Wood",
	},

	-- Rooftop
	{
		name = "WaterTank",
		zone = "Rooftop",
		x = -124,
		z = -12,
		w = 8,
		d = 8,
		h = 10,
		color = { 150, 160, 170 },
		material = "Metal",
	},
	{
		name = "Bench",
		zone = "Rooftop",
		x = -112,
		z = 15,
		w = 8,
		d = 2,
		h = 2,
		color = WOOD,
		material = "Wood",
	},

	-- Town street (shops sit along the north fence)
	{
		name = "Arcade",
		zone = "Street",
		x = 88,
		z = -10.5,
		w = 16,
		d = 9,
		h = 12,
		color = { 120, 80, 200 },
		label = "Arcade",
	},
	{
		name = "SneakerShop",
		zone = "Street",
		x = 112,
		z = -10.5,
		w = 16,
		d = 9,
		h = 12,
		color = { 230, 120, 60 },
		label = "Sneaker shop",
	},
	{
		name = "PlanterN",
		zone = "Street",
		x = 68,
		z = -12,
		w = 4,
		d = 4,
		h = 2,
		color = { 90, 160, 90 },
		material = "Grass",
	},
	{
		name = "PlanterS",
		zone = "Street",
		x = 68,
		z = 12,
		w = 4,
		d = 4,
		h = 2,
		color = { 90, 160, 90 },
		material = "Grass",
	},
	{
		name = "SkateRamp",
		zone = "Street",
		x = 129,
		z = 11,
		w = 8,
		d = 6,
		h = 1.5,
		color = { 160, 160, 170 },
		material = "Concrete",
	},
	{ name = "Court", zone = "Street", x = 148, z = 6, w = 20, d = 16, h = 0.1, color = { 200, 110, 70 } },
	{
		name = "HoopPole",
		zone = "Street",
		x = 157,
		z = 6,
		w = 1,
		d = 1,
		h = 10,
		color = { 60, 60, 70 },
		material = "Metal",
	},
}

-- The snack machine (ShopService puts a prompt on the part named "SnackMachine"). South wall, near spawn.
table.insert(props, {
	name = "SnackMachine",
	zone = "Hallway",
	x = -10,
	z = 6,
	w = 5,
	d = 2.5,
	h = 7,
	color = { 230, 70, 90 },
	material = "SmoothPlastic",
	label = "Snack machine",
})

-- Priya's student council table, back corner of the classroom (her "Council table" spot is in front of it).
table.insert(props, {
	name = "CouncilTable",
	zone = "Classroom",
	x = -17,
	z = -38.5,
	w = 6,
	d = 2,
	h = 3,
	color = { 70, 90, 160 },
	material = "Wood",
	label = "Student council",
})

-- Dex's robot table against the classroom's east wall (his "Robot table" spot is in front of it).
table.insert(props, {
	name = "RobotTable",
	zone = "Classroom",
	x = 22.5,
	z = -20,
	w = 2,
	d = 5,
	h = 3,
	color = { 120, 130, 140 },
	material = "Metal",
	label = "Robot table",
})

-- The gear stand (GearService puts a prompt on the part named "GearStand"). Next to the snack machine.
table.insert(props, {
	name = "GearStand",
	zone = "Hallway",
	x = -18,
	z = 6.5,
	w = 6,
	d = 2,
	h = 4,
	color = { 60, 170, 160 },
	material = "Wood",
	label = "Gear stand",
})

-- Student desks: 3 rows of 4
for row = 0, 2 do
	for col = 0, 3 do
		table.insert(props, {
			name = "Desk",
			zone = "Classroom",
			x = -15 + col * 10,
			z = -26 + row * 6,
			w = 4,
			d = 3,
			h = 3,
			color = WOOD,
			material = "Wood",
		})
	end
end

-- Hallway lockers along the north wall, leaving the classroom door clear
for _, x in { -52, -42, -32, -22, -12, 12, 22, 32, 42, 52 } do
	table.insert(props, {
		name = "Lockers",
		zone = "Hallway",
		x = x,
		z = -6,
		w = 8,
		d = 2,
		h = 7,
		color = { 90, 120, 170 },
		material = "Metal",
	})
end

local HubLayout: HubBuilder.Layout = {
	spawnZone = "Hallway",

	zones = {
		{
			id = "Classroom",
			label = "Classroom 2-B",
			area = { minX = -24, minZ = -40, maxX = 24, maxZ = -8 },
			floorY = 0,
			wallHeight = 12,
			floorColor = { 200, 170, 130 },
			wallColor = CREAM,
			floorMaterial = "WoodPlanks",
		},
		{
			id = "Hallway",
			label = "Hallway",
			area = { minX = -60, minZ = -8, maxX = 60, maxZ = 8 },
			floorY = 0,
			wallHeight = 12,
			floorColor = TILE,
			wallColor = CREAM,
			floorMaterial = "SmoothPlastic",
		},
		{
			id = "Stairs",
			label = "Stairs",
			area = { minX = -92, minZ = -5, maxX = -60, maxZ = 5 },
			floorY = 0,
			wallHeight = 8,
			floorColor = TILE,
			wallColor = CREAM,
			floorMaterial = "Concrete",
			connector = true,
			stairs = { rise = 16, upToward = "-x" },
		},
		{
			id = "Rooftop",
			label = "Rooftop",
			area = { minX = -132, minZ = -20, maxX = -92, maxZ = 20 },
			floorY = 16,
			wallHeight = 3, -- railing
			floorColor = { 180, 180, 185 },
			wallColor = SKY,
			floorMaterial = "Concrete",
		},
		{
			id = "Street",
			label = "Town street",
			area = { minX = 60, minZ = -16, maxX = 160, maxZ = 16 },
			floorY = 0,
			wallHeight = 4, -- fence
			floorColor = { 110, 110, 118 },
			wallColor = { 230, 230, 230 },
			floorMaterial = "Asphalt",
		},
	},

	doors = {
		{ between = { "Classroom", "Hallway" }, x = 0, z = -8, width = 8 },
		{ between = { "Hallway", "Stairs" }, x = -60, z = 0, width = 8 },
		{ between = { "Stairs", "Rooftop" }, x = -92, z = 0, width = 8 },
		{ between = { "Hallway", "Street" }, x = 60, z = 0, width = 8 },
	},

	props = props,

	-- Hangout spots. Names match the hangouts in Data/Classmates and the schedules in Data/SideBonds.
	spots = {
		{ id = "Rooftop", label = "Rooftop", zone = "Rooftop", x = -112, z = 11 },
		{ id = "Arcade", label = "Arcade", zone = "Street", x = 88, z = -3 },
		{ id = "SneakerShop", label = "Sneaker shop", zone = "Street", x = 112, z = -3 },
		{ id = "Courtyard", label = "Courtyard", zone = "Street", x = 72, z = 10 },
		{ id = "ArtCorner", label = "Art corner", zone = "Classroom", x = 18, z = -34 }, -- Rosa (side Bond)
		{ id = "BookCart", label = "Book cart", zone = "Hallway", x = -36, z = 3 }, -- Ms. Okafor
		{ id = "Bleachers", label = "Bleachers", zone = "Street", x = 146, z = -10 }, -- Coach Dale
		{ id = "LostAndFound", label = "Lost and found", zone = "Hallway", x = 32, z = 3 }, -- Pip
		{ id = "ArcadeCounter", label = "Arcade counter", zone = "Street", x = 100, z = 4 }, -- Mr. Hollis
		{ id = "SkateSpot", label = "Skate spot", zone = "Street", x = 129, z = 4 },
		{ id = "CouncilTable", label = "Council table", zone = "Classroom", x = -17, z = -35 }, -- Priya
		{ id = "NoticeBoard", label = "Notice board", zone = "Hallway", x = -26, z = -3 }, -- Priya
		{ id = "LunchCounter", label = "Lunch counter", zone = "Hallway", x = 46, z = 3 }, -- Mrs. Lim
		{ id = "Crosswalk", label = "Crosswalk", zone = "Street", x = 66, z = -10 }, -- Grandpa Joe
		{ id = "RobotTable", label = "Robot table", zone = "Classroom", x = 19.5, z = -20 }, -- Dex
		{ id = "BasketballCourt", label = "Basketball court", zone = "Street", x = 146, z = 6 },
	},
}

return HubLayout
