--!strict
-- Where the furniture and details go (kits from Data/Kits, see Logic/Decor).
-- Wall kits: yaw 0 = on a north wall, 180 = south, 90 = west, -90 = east (so they face into the room).
-- Placeholder art. Isaac owns the final look.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Parent.Logic.Decor) else require("../Logic/Decor")
-- selene: allow(incorrect_standard_library_use)
local HubSpread = if script
	then require(script.Parent.Parent.Logic.HubSpread)
	else require("../Logic/HubSpread")
-- selene: allow(incorrect_standard_library_use)
local HubBase = if script then require(script.Parent.HubBase) else require("./HubBase")

type Placement = Decor.Placement

local SEATS = {
	{ 86, 170, 186 },
	{ 246, 150, 120 },
	{ 250, 206, 90 },
	{ 150, 200, 120 },
	{ 180, 150, 230 },
}

local placements: { Placement } = {}
local function add(p: Placement)
	table.insert(placements, p)
end

-- Classroom 2-B (x -24 to 24, z -40 to -8; the chalkboard is on the north wall, the door on the south).
-- Inside wall faces: north z = -39, south z = -9, west x = -23, east x = 23.
local n = 0
for row = 0, 2 do
	for col = 0, 3 do
		n += 1
		local x, z = -15.5 + col * 10.33, -26 + row * 6
		add({ kit = "SchoolDesk", zone = "Classroom", x = x, z = z, accent = SEATS[n % #SEATS + 1] })
		if n % 3 ~= 0 then
			add({
				kit = "DeskStuff",
				zone = "Classroom",
				x = x,
				z = z,
				y = 3,
				yaw = (n * 37) % 50 - 25,
				accent = SEATS[(n + 2) % #SEATS + 1],
			})
		end
	end
end
add({ kit = "TeacherDesk", zone = "Classroom", x = 0, z = -33 })
add({ kit = "ChalkboardTrim", zone = "Classroom", x = 0, z = -38.5, y = 6 })
add({ kit = "WallClock", zone = "Classroom", x = 0, z = -39, y = 10.7 })
add({ kit = "DoorFrame", zone = "Classroom", x = 0, z = -8 })
for i, z in { -34, -24, -14 } do
	add({ kit = "Window", zone = "Classroom", x = -23, z = z, y = 3.6, yaw = 90, accent = SEATS[i + 1] })
end
add({ kit = "Bookshelf", zone = "Classroom", x = 22.7, z = -13, yaw = -90 })
add({ kit = "Rug", zone = "Classroom", x = 19.6, z = -13, accent = { 240, 150, 120 } })
add({ kit = "BeanBag", zone = "Classroom", x = 19.6, z = -10.9, accent = { 120, 150, 255 } })
add({
	kit = "Poster",
	zone = "Classroom",
	x = 23,
	z = -33,
	y = 6.5,
	yaw = -90,
	text = "Reading is a superpower",
	accent = { 170, 210, 255 },
})
add({
	kit = "Poster",
	zone = "Classroom",
	x = 23,
	z = -28,
	y = 6.5,
	yaw = -90,
	text = "Mistakes help us grow",
	accent = { 190, 230, 170 },
})
add({ kit = "Poster", zone = "Classroom", x = -12, z = -9, y = 6.5, yaw = 180, text = "Be kind!" })
add({
	kit = "Poster",
	zone = "Classroom",
	x = 12,
	z = -9,
	y = 6.5,
	yaw = 180,
	text = "2-B stars",
	accent = { 250, 180, 210 },
})
add({ kit = "Plant", zone = "Classroom", x = -21.2, z = -10.8 })
add({ kit = "Plant", zone = "Classroom", x = 13.8, z = -37.6 })
add({ kit = "Bin", zone = "Classroom", x = 9.5, z = -10.4 })
add({ kit = "Easel", zone = "Classroom", x = 20.6, z = -37.4, yaw = -37 }) -- Rosa's art corner
add({ kit = "RobotBolt", zone = "Classroom", x = 22.4, z = -20, y = 3, yaw = -90 }) -- Dex's robot table
add({ kit = "CouncilStuff", zone = "Classroom", x = -17, z = -38.3, y = 3 }) -- Priya's council table

-- Hallway (x -60 to 60, z -8 to 8; the classroom door is on the north wall at x = 0, spawn in the middle).
-- Inside wall faces: north z = -7, south z = 7. North wall kits use yaw 0, south wall kits yaw 180.
local LOCKERS = {
	{ -52, { 90, 120, 170 } },
	{ -42, { 120, 150, 255 } },
	{ -14, { 86, 170, 186 } },
	{ 14, { 250, 150, 120 } },
	{ 42, { 180, 150, 230 } },
	{ 52, { 90, 120, 170 } },
}
for _, l in LOCKERS do
	add({ kit = "LockerBank", zone = "Hallway", x = l[1], z = -7, accent = l[2] })
end
add({ kit = "NoticeBoard", zone = "Hallway", x = -26, z = -7, y = 5.5 }) -- Priya
add({ kit = "TrophyCase", zone = "Hallway", x = 30, z = -7 })
for i, x in { -50, -28, 6, 18 } do
	add({ kit = "Window", zone = "Hallway", x = x, z = 7, y = 3.6, yaw = 180, accent = SEATS[i] })
end
add({ kit = "BookCart", zone = "Hallway", x = -40.4, z = 5.2 }) -- Ms. Okafor
-- The library goes on Ms. Hale's closing list in Act 2 (Logic/Story "storyLibrary"), until world 5 falls.
add({
	kit = "LibraryClosing",
	zone = "Hallway",
	x = -45,
	z = 4.4,
	yaw = 180,
	showAfter = "storyLibrary",
	lightWorld = 5,
})
add({ kit = "LostAndFound", zone = "Hallway", x = 32, z = 7, yaw = 180 }) -- Pip
add({ kit = "LunchCounter", zone = "Hallway", x = 46, z = 7, yaw = 180 }) -- Mrs. Lim
-- Stillwater buys the pier and cancels Lakeday in Act 2 (Logic/Story "storyLake"), until world 6 falls.
add({
	kit = "LakedayCancelled",
	zone = "Hallway",
	x = 53,
	z = 5,
	yaw = 180,
	showAfter = "storyLake",
	lightWorld = 6,
})
add({ kit = "SnackFront", zone = "Hallway", x = -10, z = 4.75, yaw = 180 }) -- on the SnackMachine prop
add({ kit = "GearDisplay", zone = "Hallway", x = -18, z = 7, yaw = 180 }) -- behind the GearStand prop
add({ kit = "Plant", zone = "Hallway", x = -57.6, z = 5.4 })
add({ kit = "Plant", zone = "Hallway", x = 57.6, z = 5.4 })
add({ kit = "Bin", zone = "Hallway", x = -6, z = 6 })
add({
	kit = "Poster",
	zone = "Hallway",
	x = -34,
	z = -7,
	y = 5.5,
	text = "Reading week!",
	accent = { 170, 210, 255 },
})
add({
	kit = "Poster",
	zone = "Hallway",
	x = 22,
	z = -7,
	y = 5.5,
	text = "Go team!",
	accent = { 250, 180, 210 },
})

-- Stairs (x -92 to -60, z -5 to 5, climbing 16 studs toward -X). Inside wall faces z = -4 and 4.
add({ kit = "HandrailN", zone = "Stairs", x = -76, z = -4 })
add({ kit = "HandrailS", zone = "Stairs", x = -76, z = 4, yaw = 180 })
add({ kit = "ArrowSign", zone = "Stairs", x = -65, z = -4, y = 5.5, text = "Up to the roof!" })
add({ kit = "Window", zone = "Stairs", x = -84, z = -4, y = 4.5, accent = SEATS[2] })
add({ kit = "Window", zone = "Stairs", x = -72, z = 4, y = 4.5, yaw = 180, accent = SEATS[4] })

-- Rooftop (x -132 to -92, z -20 to 20, floor 16). Low walls 1 stud thick with a railing on top.
add({ kit = "Railing40", zone = "Rooftop", x = -112, z = -19.5, y = 3 })
add({ kit = "Railing40", zone = "Rooftop", x = -112, z = 19.5, y = 3 })
add({ kit = "Railing38", zone = "Rooftop", x = -131.5, z = 0, y = 3, yaw = 90 })
add({ kit = "Railing15", zone = "Rooftop", x = -92.5, z = -11.5, y = 3, yaw = 90 })
add({ kit = "Railing15", zone = "Rooftop", x = -92.5, z = 11.5, y = 3, yaw = 90 })
add({ kit = "WaterTank", zone = "Rooftop", x = -124, z = -12 })
add({ kit = "Bench", zone = "Rooftop", x = -124, z = 6, yaw = -90 }) -- looking out over town
add({ kit = "Bench", zone = "Rooftop", x = -124, z = -2, yaw = -90 })
add({ kit = "Bench", zone = "Rooftop", x = -112, z = 17, yaw = 180 })
add({ kit = "Planter", zone = "Rooftop", x = -123, z = 17.6, accent = { 250, 150, 190 } })
add({ kit = "Planter", zone = "Rooftop", x = -101, z = 17.6, accent = { 250, 220, 90 } })
add({ kit = "Planter", zone = "Rooftop", x = -110, z = -17.6, accent = { 190, 150, 250 } })
add({ kit = "Planter", zone = "Rooftop", x = -101, z = -17.6, accent = { 250, 140, 110 } })
add({ kit = "RoofVent", zone = "Rooftop", x = -100, z = -9 })
-- (The old "town on the hills" backdrop is gone: real roads and buildings surround the school now.)

-- Town street (x 60 to 160, z -16 to 16, low fence walls). Shops on the north side (fronts at z = -6),
-- the road from x 61 to 136 (z -2 to 8), sidewalks on both sides, and a little park at the east end.
-- A gate in the south fence at x = 94 (HubBase exits) leads out to the town road.
add({ kit = "Sidewalks", zone = "Street", x = 98.5, z = 3 })
add({ kit = "RoadLines", zone = "Street", x = 98.5, z = 3 })
add({ kit = "Crosswalk", zone = "Street", x = 73, z = 3 }) -- Grandpa Joe
add({ kit = "CrossingSign", zone = "Street", x = 71.5, z = -5.4 })
-- The arcade goes dark and gets Stillwater's SOLD banner once Act 2 opens (Logic/Story "storyArcade").
add({ kit = "ArcadeFront", zone = "Street", x = 88, z = -6, darkAfter = "storyArcade", lightWorld = 4 })
add({ kit = "StillwaterSold", zone = "Street", x = 88, z = -6, showAfter = "storyArcade", lightWorld = 4 })
add({ kit = "SneakerFront", zone = "Street", x = 112, z = -6 })
add({ kit = "PrizeCounter", zone = "Street", x = 100, z = -6 }) -- Mr. Hollis
for _, x in { 78, 122, 134 } do
	add({ kit = "StreetLight", zone = "Street", x = x, z = -5 })
end
for _, x in { 90, 108, 121 } do
	add({ kit = "StreetLight", zone = "Street", x = x, z = 9.5, yaw = 180 })
end
for _, p in { { 84, 12.5 }, { 99, 12.5 }, { 114, 12.5 }, { 75, -11 } } do
	add({ kit = "Tree", zone = "Street", x = p[1], z = p[2] })
end
add({ kit = "Bench", zone = "Street", x = 78, z = 13.6, yaw = 180 }) -- the courtyard
add({ kit = "SkateSpot", zone = "Street", x = 130, z = 11.5 })
add({ kit = "Lawn", zone = "Street", x = 147.5, z = 0 })
add({ kit = "Court", zone = "Street", x = 148, z = 6 })
add({ kit = "Hoop", zone = "Street", x = 158.3, z = 6, yaw = -90 })
add({ kit = "Hoop", zone = "Street", x = 137.7, z = 6, yaw = 90 })
add({ kit = "Bleachers", zone = "Street", x = 146, z = -13.3 }) -- Coach Dale

-- Outside of the school. The building is Classroom + Hallway + Stairs + Rooftop. Outer faces:
-- hallway south z = 8, classroom north z = -40, west x = -24, east x = 24, stairs z = -5 and 5,
-- rooftop block north z = -20, south z = 20, west x = -132. Window kits go just past the brick facing.
local OUT = "Outside"
local F = 0.16 -- past the facing
for _, x in { -50, -28, 6, 18 } do
	add({ kit = "OuterWindow", zone = OUT, x = x, z = 8 + F, y = 3.6 })
end
for _, x in { -14, 0, 14 } do
	add({ kit = "OuterWindow", zone = OUT, x = x, z = -40 - F, y = 4, yaw = 180 })
end
for _, z in { -34, -24, -14 } do
	add({ kit = "OuterWindow", zone = OUT, x = -24 - F, z = z, y = 3.6, yaw = -90 })
	add({ kit = "OuterWindow", zone = OUT, x = 24 + F, z = z, y = 4, yaw = 90 })
end
for _, x in { -48, -40 } do
	add({ kit = "OuterWindow", zone = OUT, x = x, z = -8 - F, y = 4, yaw = 180 })
	add({ kit = "OuterWindow", zone = OUT, x = -x, z = -8 - F, y = 4, yaw = 180 })
end
add({ kit = "OuterWindow", zone = OUT, x = -84, z = -5 - F, y = 16.5, yaw = 180 })
add({ kit = "OuterWindow", zone = OUT, x = -72, z = 5 + F, y = 10.5 })
for _, x in { -124, -112, -100 } do
	add({ kit = "OuterWindow", zone = OUT, x = x, z = -20 - F, y = 6, yaw = 180 })
	add({ kit = "OuterWindow", zone = OUT, x = x, z = 20 + F, y = 6 })
end
for _, z in { -10, 10 } do
	add({ kit = "OuterWindow", zone = OUT, x = -132 - F, z = z, y = 6, yaw = -90 })
end
-- The front door to the street: a frame with the school's name, a canopy, and the big sign on the roof.
add({ kit = "DoorFrame", zone = "Hallway", x = 60, z = 0, yaw = 90, text = "Afterbell" })
add({ kit = "Canopy", zone = "Street", x = 60.2, z = 0, yaw = 90 })
add({ kit = "SchoolSign", zone = "Hallway", x = 59.2, z = 0, y = 12.7, yaw = 90 })
-- Trees all around.
for _, t in
	{
		{ -18, -48 },
		{ 2, -50 },
		{ 18, -47 },
		{ -40, -24 },
		{ -52, -16 },
		{ 40, -26 },
		{ 52, -16 },
		{ -44, 16 },
		{ -12, 18 },
		{ 22, 16 },
		{ 48, 18 },
		{ -76, -13 },
		{ -78, 13 },
		{ -114, -28 },
		{ -104, 28 },
		{ -141, 12 },
		{ -140, -14 },
		{ 88, 23 },
		{ 120, 22 },
		{ 150, 24 },
		{ 104, -23 },
		{ 142, -22 },
	}
do
	add({ kit = "Tree", zone = OUT, x = t[1], z = t[2] })
end

-- Wainscoting (lower wall panels) per zone: { height, panel color, rail color }.
local wainscot = {
	Classroom = { height = 3, panel = { 162, 198, 172 }, rail = { 200, 160, 115 } },
	Hallway = { height = 3, panel = { 176, 196, 226 }, rail = { 200, 160, 115 } },
}

-- Checkered floor tiles per zone (Decor.tiles): tile size, the second tile color, and a border strip.
local tiles = {
	Hallway = { size = 4, color = { 176, 192, 214 }, border = { 150, 166, 190 } },
}

-- The school's roofs (Decor.roofs) and outside brick (Decor.cladding).
local roofs: { Decor.Roof } = {
	{ over = "Classroom", color = { 150, 96, 86 }, rim = { 225, 222, 215 } },
	{ over = "Hallway", color = { 150, 96, 86 }, rim = { 225, 222, 215 } },
	{ over = "Stairs", color = { 150, 96, 86 }, rim = { 225, 222, 215 } },
}
local cladding = {
	zones = { "Classroom", "Hallway", "Stairs", "Rooftop" },
	color = { 196, 120, 96 },
	material = "Brick",
}

-- Coordinates above are in HubBase's raw numbers; the game uses the spread-out hub (Logic/HubSpread).
local spread = HubSpread.placements(HubBase, placements)

-- The ground around the school block, in final (spread) coordinates. The baseplate is pavement now;
-- grass only in bordered lawns (Isaac: grass under a school and street looked wrong).
-- The school runs x -185 to 84 and z -56 to 28; the town street runs x 84 to 224, z -22 to 22.
local ground: { Placement } = {
	{ kit = "TownRoad", zone = OUT, x = 0, z = 62 },
	{ kit = "TownRoad", zone = OUT, x = 0, z = -100 },
	{ kit = "LawnWide", zone = OUT, x = -60, z = 26 },
	{ kit = "LawnMid", zone = OUT, x = 40, z = 26 },
	{ kit = "LawnSquare", zone = OUT, x = -70, z = -34 },
	{ kit = "LawnSquare", zone = OUT, x = 60, z = -36 },
	{ kit = "LawnStrip", zone = OUT, x = -150, z = 37.5 }, -- between the rooftop block and the road
	-- Out the street's south gate (HubBase exits, spread x 131.6): a path to the south road and a
	-- crosswalk over it, between two of the road's dashes.
	{ kit = "GatePosts", zone = "Street", x = 131.6, z = 22.4 },
	{ kit = "GatePath", zone = OUT, x = 131.6, z = 34.8 },
	{ kit = "TownCrosswalk", zone = OUT, x = 131.6, z = 62 },
	-- Stillwater's billboard (docs/STORY.md) over the street's north fence, facing the street and the
	-- school's front door, so it's the first thing you see outside.
	{ kit = "StillwaterBillboard", zone = OUT, x = 140, z = -42 },
	-- Act 3 (Logic/Story "storyPale"): the One Quiet Night banner under it. It comes down once The Quiet
	-- Architect (world 8) falls.
	{ kit = "OneQuietNight", zone = OUT, x = 140, z = -42, showAfter = "storyPale", lightWorld = 8 },
	-- Invisible walls at the baseplate's edge (it's 512 across), so the open town has an end.
	{ kit = "TownEdge", zone = OUT, x = 0, z = -255 },
	{ kit = "TownEdge", zone = OUT, x = 0, z = 255 },
	{ kit = "TownEdgeSide", zone = OUT, x = -255, z = 0, yaw = 90 },
	{ kit = "TownEdgeSide", zone = OUT, x = 255, z = 0, yaw = 90 },
}
local fronts =
	{ { 236, 200, 170 }, { 190, 210, 230 }, { 230, 220, 160 }, { 200, 180, 220 }, { 180, 215, 190 } }
for i, x in { -220, -170, -120, -70, -20, 30, 80, 130, 180, 230 } do
	-- Shopfronts face -Z: the row south of the main road already faces it, the north row turns around.
	table.insert(
		ground,
		{ kit = "TownBuilding", zone = OUT, x = x, z = 100, accent = fronts[i % #fronts + 1] }
	)
	if x + 20 + 15 < 254 then -- the last one would hang off the baseplate
		table.insert(ground, {
			kit = "TownBuilding",
			zone = OUT,
			x = x + 20,
			z = -138,
			yaw = 180,
			accent = fronts[(i + 2) % #fronts + 1],
		})
	end
end
for _, p in ground do
	table.insert(spread, p)
end

return {
	placements = spread,
	wainscot = wainscot,
	tiles = tiles,
	roofs = roofs,
	cladding = cladding,
}
