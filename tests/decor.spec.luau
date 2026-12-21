local Decor = require("../src/shared/Logic/Decor")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")
local Kits = require("../src/shared/Data/Kits")
local DecorData = require("../src/shared/Data/Decor")
local Mood = require("../src/shared/Data/Mood")

local function near(a, b)
	return math.abs(a - b) < 1e-6
end

local function allDecor()
	local specs = Decor.build(HubLayout, Kits, DecorData.placements)
	for zoneId, w in DecorData.wainscot do
		for _, s in Decor.wainscot(HubLayout, zoneId, w.height, w.panel, w.rail) do
			table.insert(specs, s)
		end
	end
	return specs
end

return function(t)
	t.test("turning matches Roblox's CFrame.Angles(0, yaw, 0)", function()
		local x, z = Decor.turn(1, 0, 90)
		t.ok(near(x, 0) and near(z, -1), "+X turns to -Z")
		x, z = Decor.turn(0, 1, 90)
		t.ok(near(x, 1) and near(z, 0), "+Z turns to +X")
		x, z = Decor.turn(0, 1, -90)
		t.ok(near(x, -1) and near(z, 0), "+Z turns to -X")
	end)

	t.test("a placement moves, turns and lifts its kit", function()
		local kits =
			{ Box = { { name = "A", pos = { 1, 0.5, 0 }, size = { 1, 1, 1 }, color = { 1, 2, 3 } } } }
		local specs = Decor.expand(
			HubLayout,
			kits,
			{ kit = "Box", zone = "Classroom", x = 10, z = -20, y = 3, yaw = 90 }
		)
		t.eq(#specs, 1)
		t.ok(near(specs[1].pos[1], 10) and near(specs[1].pos[2], 3.5) and near(specs[1].pos[3], -21))
		t.eq(specs[1].rot[2], 90)
		t.eq(specs[1].collide, true)
	end)

	t.test("accent colors and poster text come from the placement", function()
		local specs = Decor.expand(HubLayout, Kits, {
			kit = "Poster",
			zone = "Classroom",
			x = 0,
			z = -9,
			yaw = 180,
			text = "Hi!",
			accent = { 1, 2, 3 },
		})
		t.eq(specs[1].text.text, "Hi!")
		t.eq(specs[1].color[1], 1)
		t.eq(Kits.Poster[1].text.text, "Be kind!", "the kit itself is unchanged")
	end)

	t.test("bounds of a turned box cover it", function()
		local b = Decor.bounds({
			name = "Bar",
			kind = "decor",
			zone = "Classroom",
			pos = { 0, 0, 0 },
			size = { 4, 1, 1 },
			color = { 0, 0, 0 },
			material = "Wood",
			collide = true,
			rot = { 0, 90, 0 },
		})
		t.ok(near(b.size[1], 1) and near(b.size[3], 4), "4 long bar turned 90 runs along Z")
	end)

	t.test("kits and placements are valid", function()
		local problems = Decor.validate(HubLayout, Kits, DecorData.placements)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("no solid decor blocks a doorway", function()
		for _, spec in allDecor() do
			if spec.collide then
				local box = Decor.bounds(spec)
				for _, door in HubLayout.doors do
					local passage = HubBuilder.doorPassage(HubLayout, door, 4)
					t.ok(
						not HubBuilder.overlaps(passage, box),
						spec.name .. " blocks door " .. door.between[1] .. "/" .. door.between[2]
					)
				end
			end
		end
	end)

	t.test("nobody has to stand inside furniture at a hangout spot", function()
		for _, spec in allDecor() do
			if spec.collide then
				local box = Decor.bounds(spec)
				for _, spot in HubLayout.spots do
					local zone = HubBuilder.findZone(HubLayout, spot.zone)
					local floor = HubBuilder.heightAt(zone, spot.x, spot.z)
					local standing = {
						name = "Spot",
						kind = "prop",
						zone = spot.zone,
						pos = { spot.x, floor + 2.5, spot.z },
						size = { 2.4, 4.8, 2.4 },
						color = { 0, 0, 0 },
						material = "SmoothPlastic",
					}
					t.ok(
						not HubBuilder.overlaps(standing, box),
						spec.name .. " is in the way at spot " .. spot.id
					)
				end
			end
		end
	end)

	t.test("solid furniture doesn't sit inside other solid furniture or props", function()
		local solid = {}
		for _, spec in Decor.build(HubLayout, Kits, DecorData.placements) do
			if spec.collide then
				table.insert(solid, { spec = spec, box = Decor.bounds(spec) })
			end
		end
		for i = 1, #solid do
			for j = i + 1, #solid do
				local a, b = solid[i], solid[j]
				-- Pieces of the same kit may touch or overlap (chair legs under a seat), different kits may not.
				local ax, bx = a.spec.pos, b.spec.pos
				local far = math.abs(ax[1] - bx[1]) + math.abs(ax[3] - bx[3]) > 6
				if far then
					t.ok(not HubBuilder.overlaps(a.box, b.box), a.spec.name .. " overlaps " .. b.spec.name)
				end
			end
		end
	end)

	t.test("the spawn stays clear", function()
		local spawn = {
			name = "Spawn",
			kind = "prop",
			zone = "Hallway",
			pos = { 0, 3, 0 },
			size = { 8, 6, 8 },
			color = { 0, 0, 0 },
			material = "SmoothPlastic",
		}
		for _, spec in allDecor() do
			t.ok(not HubBuilder.overlaps(spawn, Decor.bounds(spec)), spec.name .. " is on the spawn")
		end
	end)

	t.test("wainscoting leaves the door open and stays low", function()
		local w = DecorData.wainscot.Classroom
		local specs = Decor.wainscot(HubLayout, "Classroom", w.height, w.panel, w.rail)
		t.ok(#specs > 0)
		for _, s in specs do
			t.ok(s.pos[2] + s.size[2] / 2 <= w.height + 0.36, "panel too tall")
			t.ok(not (math.abs(s.pos[1]) < 4 and s.pos[3] > -9.5), "panel across the classroom door")
		end
	end)

	t.test("the hub stays small enough for phones", function()
		local decor = #allDecor()
		local hub = #HubBuilder.build(HubLayout)
		t.ok(decor + hub < 1500, "too many parts: " .. (decor + hub))
	end)

	t.test("mood values are sane", function()
		t.ok(Mood.lighting.ClockTime >= 0 and Mood.lighting.ClockTime < 24)
		t.ok(Mood.lighting.Brightness > 0 and Mood.lighting.Brightness <= 5)
		t.ok(Mood.atmosphere.Density >= 0 and Mood.atmosphere.Density <= 1)
		t.ok(Mood.bloom.Intensity >= 0 and Mood.bloom.Intensity <= 1)
		for _, group in { Mood.lighting, Mood.atmosphere, Mood.color } do
			for key, value in group do
				if type(value) == "table" then
					t.eq(#value, 3, key .. " is an RGB color")
				end
			end
		end
	end)
end
