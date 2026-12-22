--!strict
-- The hub as the game builds it: Data/HubBase spread out by Logic/HubSpread (bigger rooms, more room
-- between things). Edit the raw numbers in HubBase.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local HubSpread = if script
	then require(script.Parent.Parent.Logic.HubSpread)
	else require("../Logic/HubSpread")
-- selene: allow(incorrect_standard_library_use)
local HubBase = if script then require(script.Parent.HubBase) else require("./HubBase")

return HubSpread.layout(HubBase)
