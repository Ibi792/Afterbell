--!strict
-- The night party: classmates who've joined you for the Underside, in the order they joined.
-- You join someone's party when your Bond with them reaches the recruit rank and their recruit scene plays.
-- Pure logic: state goes in, new state comes out.

-- selene: allow(incorrect_standard_library_use)
local Bonds = if script then require(script.Parent.Bonds) else require("./Bonds")

local Party = {}

Party.MAX_MEMBERS = 3 -- classmates, not counting you. Room for the slice's 2 and one more later.

export type State = { string }

function Party.new(): State
	return {}
end

function Party.has(state: State, id: string): boolean
	return table.find(state, id) ~= nil
end

-- Ready for their recruit scene: Bond is high enough and they haven't joined yet.
function Party.canRecruit(state: State, id: string, bondPoints: number): boolean
	return not Party.has(state, id) and #state < Party.MAX_MEMBERS and Bonds.isRecruited(bondPoints)
end

-- Whether you can hang out with them yet: some classmates are too busy until you've beaten a world's
-- boss (Data/Classmates `unlockAfterBoss`). `cleared(world)` says if you have.
function Party.unlocked(mate: any, cleared: (number) -> boolean): boolean
	return mate == nil or mate.unlockAfterBoss == nil or cleared(mate.unlockAfterBoss)
end

-- Adds a classmate. Does nothing if they're already in or the party is full.
function Party.add(state: State, id: string): State
	if Party.has(state, id) or #state >= Party.MAX_MEMBERS then
		return state
	end
	local nextState = table.clone(state)
	table.insert(nextState, id)
	return nextState
end

-- Cleans a saved party: only known classmate ids, no repeats, no more than the max.
function Party.fromSave(saved: any, classmates: { [string]: any }): State
	local state: State = {}
	if type(saved) ~= "table" then
		return state
	end
	for _, id in saved do
		if
			type(id) == "string"
			and classmates[id] ~= nil
			and not Party.has(state, id)
			and #state < Party.MAX_MEMBERS
		then
			table.insert(state, id)
		end
	end
	return state
end

-- "Juno,Theo" for a player attribute, so the client can draw the party list.
function Party.toAttribute(state: State): string
	return table.concat(state, ",")
end

function Party.fromAttribute(value: any): State
	local state: State = {}
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			table.insert(state, id)
		end
	end
	return state
end

return Party
