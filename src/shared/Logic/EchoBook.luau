--!strict
-- The Echo Book: every Echo you've found, plus a "???" page with a hint for each one you could still win.
-- Pure logic. LevelService sends the owned list to the client as one string attribute ("EchoBook"),
-- and the client builds the pages with entries().
-- The day 1 picks you didn't choose aren't in the book: you can't get them, so they'd just be a tease.

local EchoBook = {}

export type Page = {
	id: string,
	found: boolean,
	name: string, -- "???" until found
	element: string?, -- found only
	level: number?, -- found only
	ruleText: string?, -- found only
	active: boolean, -- the Echo in use
	hint: string?, -- not found only: where to win it
}

-- "Reverb:3,Fanfare:2" (owned order, levels). Plain text so it fits in a player attribute.
function EchoBook.encode(order: { string }, levels: { [string]: number }): string
	local parts = {}
	for _, id in order do
		table.insert(parts, string.format("%s:%d", id, math.floor(levels[id] or 1)))
	end
	return table.concat(parts, ",")
end

-- Reads encode()'s string back. Anything malformed is skipped.
function EchoBook.decode(text: any): ({ string }, { [string]: number })
	local order: { string } = {}
	local levels: { [string]: number } = {}
	if type(text) ~= "string" then
		return order, levels
	end
	for id, level in string.gmatch(text, "([%w_]+):(%d+)") do
		if levels[id] == nil then
			table.insert(order, id)
			levels[id] = tonumber(level) or 1
		end
	end
	return order, levels
end

-- "the Lonely Jukebox", but just "The Final Exam" when the name already has its own "The".
local function withThe(name: string): string
	return if string.sub(name, 1, 4) == "The " then name else "the " .. name
end

-- "a Pop Quiz", "an Overdue Book".
local function withA(name: string): string
	return (if string.find(name, "^[AEIOUaeiou]") then "an " else "a ") .. name
end

-- Where to win an Echo you haven't found yet.
function EchoBook.hint(echo: any, enemies: { [string]: any }): string
	local enemy = enemies[echo.joinsFrom]
	if enemy == nil then
		return "Nobody knows where this one hides."
	end
	if enemy.boss then
		return string.format("Beat %s. It always asks the first time.", withThe(enemy.name))
	end
	return string.format("Beat %s. Sometimes it asks to join.", withA(enemy.name))
end

-- The book's pages: your owned non-winnable Echoes first (your day 1 pick), then every winnable one,
-- in the order you meet their enemies (by enemy level, then name).
function EchoBook.entries(
	order: { string },
	levels: { [string]: number },
	active: string?,
	echoes: { [string]: any },
	enemies: { [string]: any }
): { Page }
	local owned: { [string]: boolean } = {}
	for _, id in order do
		owned[id] = true
	end
	local pages: { Page } = {}
	local function found(id: string): Page
		local echo = echoes[id]
		return {
			id = id,
			found = true,
			name = echo.name,
			element = echo.element,
			level = levels[id] or 1,
			ruleText = echo.ruleText,
			active = id == active,
		}
	end
	for _, id in order do
		local echo = echoes[id]
		if echo and echo.joinsFrom == nil and echo.owner == nil then
			table.insert(pages, found(id))
		end
	end
	local winnable: { string } = {}
	for id, echo in echoes do
		if echo.joinsFrom ~= nil and echo.owner == nil then
			table.insert(winnable, id)
		end
	end
	table.sort(winnable, function(a, b)
		local la = (enemies[echoes[a].joinsFrom] or {}).level or 0
		local lb = (enemies[echoes[b].joinsFrom] or {}).level or 0
		if la ~= lb then
			return la < lb
		end
		return echoes[a].name < echoes[b].name
	end)
	for _, id in winnable do
		if owned[id] then
			table.insert(pages, found(id))
		else
			table.insert(pages, {
				id = id,
				found = false,
				name = "???",
				active = false,
				hint = EchoBook.hint(echoes[id], enemies),
			})
		end
	end
	return pages
end

-- How many pages are found, out of how many.
function EchoBook.count(pages: { Page }): (number, number)
	local n = 0
	for _, page in pages do
		if page.found then
			n += 1
		end
	end
	return n, #pages
end

return EchoBook
