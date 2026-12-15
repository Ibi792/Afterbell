--!strict
-- The day 1 Echo pick. Players choose one of the Echoes that no classmate owns (Reverb, Bookmark,
-- Vandal, Tardy), not ones won from enemies. Pure logic: EchoService saves the pick and shows the pick screen.

local EchoPick = {}

-- Ids of Echoes a player can pick, sorted so every screen shows the same order.
function EchoPick.choices(echoes: { [string]: any }): { string }
	local ids = {}
	for id, echo in echoes do
		if echo.owner == nil and echo.joinsFrom == nil then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

function EchoPick.isPickable(echoes: { [string]: any }, id: any): boolean
	if type(id) ~= "string" then
		return false
	end
	local echo = echoes[id]
	return echo ~= nil and echo.owner == nil and echo.joinsFrom == nil
end

-- What the pick screen shows for each choice. Text only, no rules logic.
function EchoPick.cards(
	echoes: { [string]: any }
): { { id: string, name: string, element: string, ruleText: string } }
	local cards = {}
	for _, id in EchoPick.choices(echoes) do
		local echo = echoes[id]
		table.insert(cards, {
			id = id,
			name = echo.name,
			element = echo.element,
			ruleText = echo.ruleText,
		})
	end
	return cards
end

-- Cleans the saved pick. Returns nil if there's no valid pick yet (so the player gets the pick screen).
function EchoPick.fromSave(saved: any, echoes: { [string]: any }): string?
	if EchoPick.isPickable(echoes, saved) then
		return saved
	end
	return nil
end

return EchoPick
