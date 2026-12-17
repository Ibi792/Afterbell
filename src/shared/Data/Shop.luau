--!strict
-- Snack machine prices in Marks. A normal fight pays about 15 to 25 Marks. Tune freely.
-- Only items in Data/Items can be listed (tests check). Order is the button order on the machine.

export type Listing = { item: string, price: number }

local Shop: { Listing } = {
	{ item = "JuiceBox", price = 25 },
	{ item = "FizzyPop", price = 35 },
	{ item = "TrailMix", price = 50 },
}

return Shop
