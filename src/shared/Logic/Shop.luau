--!strict
-- The hub snack machine. Pure logic: ShopService checks you're at the machine, then calls buy().
-- Prices live in Data/Shop. One item per tap.

-- String require is the Lune path; selene only knows the Roblox one.
-- selene: allow(incorrect_standard_library_use)
local Wallet = if script then require(script.Parent.Wallet) else require("./Wallet")
-- selene: allow(incorrect_standard_library_use)
local Inventory = if script then require(script.Parent.Inventory) else require("./Inventory")

local Shop = {}

-- Data/Shop's list as item id -> price.
function Shop.prices(listings: { { item: string, price: number } }): { [string]: number }
	local out = {}
	for _, l in listings do
		out[l.item] = l.price
	end
	return out
end

-- Buys one `itemId`. Returns ok, then the new Marks and bag (unchanged if not ok), and a short reason
-- when it fails: "not for sale", "not enough Marks" or "bag full".
function Shop.buy(
	marks: number,
	bag: Inventory.State,
	itemId: string,
	prices: { [string]: number },
	itemDefs: { [string]: any }
): (boolean, number, Inventory.State, string?)
	local price = prices[itemId]
	if type(itemId) ~= "string" or price == nil or itemDefs[itemId] == nil then
		return false, marks, bag, "not for sale"
	end
	local after = Wallet.spend(marks, price)
	if after == nil then
		return false, marks, bag, "not enough Marks"
	end
	local newBag, added = Inventory.add(bag, itemDefs, itemId, 1)
	if added == 0 then
		return false, marks, bag, "bag full"
	end
	return true, after, newBag, nil
end

return Shop
