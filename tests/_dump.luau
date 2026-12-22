local serde = require("@lune/serde")
local process = require("@lune/process")
local Decor = require("../src/shared/Logic/Decor")
local HubBuilder = require("../src/shared/Logic/HubBuilder")
local HubLayout = require("../src/shared/Data/HubLayout")
local Kits = require("../src/shared/Data/Kits")
local D = require("../src/shared/Data/Decor")
local out = {}
local all = Decor.build(HubLayout, Kits, D.placements)
for _, s in HubBuilder.build(HubLayout) do
	table.insert(all, s)
end
for z, w in D.wainscot do
	for _, s in Decor.wainscot(HubLayout, z, w.height, w.panel, w.rail) do
		table.insert(all, s)
	end
end
for z, t in D.tiles do
	for _, s in Decor.tiles(HubLayout, z, t.size, t.color, t.border) do
		table.insert(all, s)
	end
end
print(serde.encode("json", all))
