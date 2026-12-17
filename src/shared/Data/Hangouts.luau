--!strict
-- Who you can hang out with after school, and which talks play.
-- `chat` plays outside After school (and the first time you meet them, any time). No block used.
-- `scenes` play in After school, in order, one per hangout.
-- `joinedScenes` come next, but only once they've joined your night party (so they can talk about their Echo).
-- The last available scene repeats once all are seen.
-- `metFlag` is set by the chat when you first meet them. Until then the chat plays instead of a hangout.
-- `recruit` plays right after any talk with them once Bond reaches the recruit rank. When it ends they join
-- your night party.
-- `breakthrough` plays right after any talk once they've joined and Bond reaches rank 5. When it ends,
-- their Echo evolves (Logic/Evolution).
-- `busy` is all that plays while they're locked (Data/Classmates `unlockAfterBoss`): no meeting, no
-- points, no time used. Isaac: like a Persona link that opens with the story.
-- Where they stand each day comes from their `hangouts` list in Data/Classmates.

export type Plan = {
	chat: string,
	metFlag: string,
	scenes: { string },
	joinedScenes: { string }?,
	recruit: string,
	breakthrough: string?,
	busy: string?,
}

local Hangouts: { [string]: Plan } = {
	Juno = {
		chat = "JunoIntro",
		metFlag = "metJuno",
		scenes = { "JunoHangout1", "JunoHangout2" },
		joinedScenes = { "JunoHangout3", "JunoHangout4", "JunoHangout5" },
		recruit = "JunoAwakens",
		breakthrough = "JunoBreakthrough",
	},
	Theo = {
		chat = "TheoIntro",
		metFlag = "metTheo",
		scenes = { "TheoHangout1", "TheoHangout2" },
		joinedScenes = { "TheoHangout3", "TheoHangout4", "TheoHangout5" },
		recruit = "TheoAwakens",
		breakthrough = "TheoBreakthrough",
	},
	Priya = {
		chat = "PriyaIntro",
		metFlag = "metPriya",
		scenes = { "PriyaHangout1", "PriyaHangout2" },
		joinedScenes = { "PriyaHangout3", "PriyaHangout4", "PriyaHangout5" },
		recruit = "PriyaAwakens",
		breakthrough = "PriyaBreakthrough",
		busy = "PriyaBusy",
	},
}

return Hangouts
