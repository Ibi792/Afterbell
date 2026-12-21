--!strict
-- How people's names show up in the UI. Dialogue files and Bonds use short ids ("Okafor"), but players
-- should always read the real name. Pure logic: pass in the tables that hold people (Data/Classmates,
-- Data/SideBonds), each entry with a `name`.

local Names = {}

type People = { [string]: any }

-- The whole name, for name tags: "Juno Vale", "Ms. Okafor". Ids that aren't people ("Narrator") stay as is.
function Names.full(id: string, ...: People): string
	for _, people in { ... } do
		local person = people[id]
		if person then
			return person.name
		end
	end
	return id
end

-- What you'd call them, for notes and toasts: "Rosa", but "Ms. Okafor" and "Coach Dale" keep their title.
function Names.short(id: string, ...: People): string
	local full = Names.full(id, ...)
	local first = string.match(full, "^%S+")
	return if first == id then id else full
end

return Names
