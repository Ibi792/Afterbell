--!strict
-- Where the furniture and details go (kits from Data/Kits, see Logic/Decor).
-- Wall kits: yaw 0 = on a north wall, 180 = south, 90 = west, -90 = east (so they face into the room).
-- Placeholder art. Isaac owns the final look.

-- selene: allow(incorrect_standard_library_use)
local Decor = if script then require(script.Parent.Parent.Logic.Decor) else require("../Logic/Decor")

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

-- Wainscoting (lower wall panels) per zone: { height, panel color, rail color }.
local wainscot = {
	Classroom = { height = 3, panel = { 162, 198, 172 }, rail = { 200, 160, 115 } },
}

return {
	placements = placements,
	wainscot = wainscot,
}
