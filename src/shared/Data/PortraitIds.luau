--!strict
-- Written by the Upload portraits job (tools/portraits/upload.py). Don't edit by hand.
-- Who -> mood -> Roblox image id. Anyone missing here is drawn with UI frames instead (PortraitView).

local PortraitIds: { [string]: { [string]: number } } = {
	Dale = {
		normal = 93805555995552,
		shocked = 99576537190095,
		smirk = 108966024327852,
		worried = 88965199888803,
	},
	Dex = {
		normal = 118199602518981,
		shocked = 79394337887368,
		smirk = 89155381369137,
		worried = 87861204083239,
	},
	Hale = {
		normal = 138008288635291,
		shocked = 85990979278982,
		smirk = 122659062643525,
		worried = 102711553027113,
	},
	Hollis = {
		normal = 138144001782911,
		shocked = 86690965946639,
		smirk = 82818594404593,
		worried = 91611478330727,
	},
	Joe = {
		normal = 105553284307546,
		shocked = 79974601193659,
		smirk = 84562542063862,
		worried = 133911379126656,
	},
	Juno = {
		normal = 85297204445446,
		shocked = 117017609822106,
		smirk = 93842438992358,
		worried = 87601330433676,
	},
	Lim = {
		normal = 117481408204508,
		shocked = 135595941276934,
		smirk = 133582042926176,
		worried = 117702737803868,
	},
	Okafor = {
		normal = 91262599873014,
		shocked = 83583578201451,
		smirk = 76753550174625,
		worried = 99776139369486,
	},
	Pip = {
		normal = 90133556704855,
		shocked = 118893583600312,
		smirk = 72912104878389,
		worried = 82775763473293,
	},
	Priya = {
		normal = 97722610852238,
		shocked = 83036315370933,
		smirk = 119861960492977,
		worried = 121806869803123,
	},
	Rosa = {
		normal = 123554157101668,
		shocked = 83116724871638,
		smirk = 81233267323140,
		worried = 97248964156312,
	},
	Theo = {
		normal = 70507045122109,
		shocked = 110881069180986,
		smirk = 83434059575851,
		worried = 116631736120559,
	},
}

return PortraitIds
