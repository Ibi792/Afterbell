--!strict
-- The player's Marks (the game's coins). Pure logic: WalletService saves the number and shows it.
-- Earned from won fights (Logic/Loot), spent at the hub snack machine (Logic/Shop). Cosmetic shop later.

local Wallet = {}

Wallet.MAX = 99999 -- plenty; just keeps a bad save from holding something silly

local function clean(n: number): number
	return math.clamp(math.floor(n), 0, Wallet.MAX)
end

-- Cleans a saved balance. Anything odd (missing, negative, not a number) becomes 0.
function Wallet.fromSave(saved: any): number
	if type(saved) ~= "number" or saved ~= saved then
		return 0
	end
	return clean(saved)
end

-- Adds Marks, capped at MAX. Negative amounts add nothing.
function Wallet.add(balance: number, amount: number): number
	if amount ~= amount or amount <= 0 then
		return clean(balance)
	end
	return clean(balance + amount)
end

-- Spends Marks. Returns the new balance, or nil if there isn't enough.
function Wallet.spend(balance: number, cost: number): number?
	if cost ~= cost or cost < 0 or balance < cost then
		return nil
	end
	return clean(balance - cost)
end

return Wallet
