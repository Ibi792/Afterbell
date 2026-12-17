--!strict
-- After school hangouts: where a classmate stands on a given day, and which talk plays when you tap them.
-- Pure logic. HangoutService checks the player is close enough, plays the talk, and uses up the block.

local Hangouts = {}

Hangouts.TALK_RANGE = 16 -- studs from the spot. A bit more than the Talk prompt's reach.
Hangouts.HANGOUT_BLOCK = "AfterSchool"

export type Plan = {
	chat: string,
	metFlag: string,
	scenes: { string },
	joinedScenes: { string }?, -- only once they've joined your night party (their Echo is awake)
	recruit: string,
	breakthrough: string?, -- plays after any talk at Bond 5 once they've joined; their Echo evolves
	busy: string?, -- plays instead of everything while they're locked (Data/Classmates `unlockAfterBoss`)
}

export type Pick = {
	dialogue: string,
	isHangout: boolean, -- true = uses up the After school block when it ends
}

-- Flag set once a hangout scene has been played through.
function Hangouts.seenFlag(sceneId: string): string
	return "seen" .. sceneId
end

-- Which of a classmate's hangout spots (labels from Data/Classmates) they're at on `day`. Rotates daily.
function Hangouts.spotFor(hangouts: { string }, day: number): string
	assert(#hangouts > 0, "Classmate has no hangouts")
	local index = (math.max(1, math.floor(day)) - 1) % #hangouts + 1
	return hangouts[index]
end

local function firstUnseen(scenes: { string }, flags: { [string]: boolean }): string?
	for _, scene in scenes do
		if flags[Hangouts.seenFlag(scene)] ~= true then
			return scene
		end
	end
	return nil
end

-- Which talk plays when you tap them, given the time of day, your dialogue flags, and whether they've
-- joined your night party. Scenes play in order: `scenes` first, then `joinedScenes` once they've joined.
-- When you've seen everything you can, the last one repeats.
-- `locked` = they're too busy for now: only their busy talk plays (no meeting, no points, no time used).
function Hangouts.pick(
	plan: Plan,
	block: string,
	flags: { [string]: boolean },
	joined: boolean?,
	locked: boolean?
): Pick
	if locked and plan.busy then
		return { dialogue = plan.busy, isHangout = false }
	end
	if block ~= Hangouts.HANGOUT_BLOCK or flags[plan.metFlag] ~= true then
		return { dialogue = plan.chat, isHangout = false }
	end
	local scene = firstUnseen(plan.scenes, flags)
	if scene then
		return { dialogue = scene, isHangout = true }
	end
	local after = plan.joinedScenes or {}
	if joined == true and #after > 0 then
		return { dialogue = firstUnseen(after, flags) or after[#after], isHangout = true }
	end
	return { dialogue = plan.scenes[#plan.scenes], isHangout = true }
end

function Hangouts.inRange(dx: number, dy: number, dz: number): boolean
	return dx * dx + dy * dy + dz * dz <= Hangouts.TALK_RANGE * Hangouts.TALK_RANGE
end

-- Checks the hangout data. `dialogues` maps dialogue id -> def, `spotLabels` is a set of hub spot labels.
function Hangouts.validate(
	plans: { [string]: Plan },
	classmates: { [string]: any },
	dialogues: { [string]: any },
	spotLabels: { [string]: boolean }
): { string }
	local problems = {}
	local function bad(id: string, why: string)
		table.insert(problems, id .. ": " .. why)
	end
	for id, plan in plans do
		local mate = classmates[id]
		if mate == nil then
			bad(id, "not a classmate")
		else
			if type(mate.hangouts) ~= "table" or #mate.hangouts == 0 then
				bad(id, "has no hangout spots")
			else
				for _, label in mate.hangouts do
					if not spotLabels[label] then
						bad(id, "hangout spot '" .. label .. "' isn't in the hub")
					end
				end
			end
		end
		if dialogues[plan.chat] == nil then
			bad(id, "chat dialogue '" .. tostring(plan.chat) .. "' is missing")
		end
		if dialogues[plan.recruit] == nil then
			bad(id, "recruit dialogue '" .. tostring(plan.recruit) .. "' is missing")
		end
		if plan.busy ~= nil and dialogues[plan.busy] == nil then
			bad(id, "busy dialogue '" .. tostring(plan.busy) .. "' is missing")
		end
		if plan.breakthrough ~= nil and dialogues[plan.breakthrough] == nil then
			bad(id, "breakthrough dialogue '" .. tostring(plan.breakthrough) .. "' is missing")
		end
		if type(plan.metFlag) ~= "string" or plan.metFlag == "" then
			bad(id, "missing metFlag")
		end
		if type(plan.scenes) ~= "table" or #plan.scenes == 0 then
			bad(id, "needs at least one hangout scene")
		else
			for _, scene in plan.scenes do
				if dialogues[scene] == nil then
					bad(id, "scene '" .. tostring(scene) .. "' is missing")
				end
			end
		end
		for _, scene in plan.joinedScenes or {} do
			if dialogues[scene] == nil then
				bad(id, "joined scene '" .. tostring(scene) .. "' is missing")
			end
		end
	end
	return problems
end

return Hangouts
