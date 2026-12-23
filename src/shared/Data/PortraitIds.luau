--!strict
-- Written by the Upload portraits job (tools/portraits/upload.py). Don't edit by hand.
-- Who -> mood -> Roblox image id. Anyone missing here is drawn with UI frames instead (PortraitView).

local PortraitIds: { [string]: { [string]: number } } = {
	Dale = {
		normal = 84343984666288,
		shocked = 124435756643069,
		smirk = 117521234795872,
		worried = 126110660915962,
	},
	Dex = {
		normal = 131385068268588,
		shocked = 107828236651928,
		smirk = 90233983874929,
		worried = 83707343942470,
	},
	Hollis = {
		normal = 109830504010795,
		shocked = 137328859056326,
		smirk = 98667056768269,
		worried = 90090523297916,
	},
	Joe = {
		normal = 135271899964815,
		shocked = 93837524528396,
		smirk = 85973705503678,
		worried = 106812298893815,
	},
	Juno = {
		normal = 115932137140990,
		shocked = 127912140171953,
		smirk = 118248515805652,
		worried = 139218097271591,
	},
	Lim = {
		normal = 109854630860657,
		shocked = 76914280444356,
		smirk = 124120676913478,
		worried = 130276086476755,
	},
	Okafor = {
		normal = 128384336427988,
		shocked = 110604531914262,
		smirk = 133807554885818,
		worried = 84091392400262,
	},
	Pip = {
		normal = 122205041350021,
		shocked = 81982574348725,
		smirk = 97083127966158,
		worried = 86054734332794,
	},
	Priya = {
		normal = 118384977874251,
		shocked = 98248922078378,
		smirk = 102023385617724,
		worried = 127556766691529,
	},
	Rosa = {
		normal = 101371541802017,
		shocked = 102326624476772,
		smirk = 109665303178316,
		worried = 137570730781550,
	},
	Theo = {
		normal = 89106245286425,
		shocked = 118380567927013,
		smirk = 127846290721896,
		worried = 138026907451975,
	},
}

return PortraitIds
