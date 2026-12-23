--!strict
-- Written by the Upload portraits job (tools/portraits/upload.py). Don't edit by hand.
-- Who -> mood -> Roblox image id. Anyone missing here is drawn with UI frames instead (PortraitView).

local PortraitIds: { [string]: { [string]: number } } = {
	Juno = {
		normal = 115932137140990,
		shocked = 127912140171953,
		smirk = 118248515805652,
		worried = 139218097271591,
	},
	Priya = {
		normal = 118384977874251,
		shocked = 98248922078378,
		smirk = 102023385617724,
		worried = 127556766691529,
	},
	Theo = {
		normal = 89106245286425,
		shocked = 118380567927013,
		smirk = 127846290721896,
		worried = 138026907451975,
	},
}

return PortraitIds
