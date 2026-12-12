--!strict
-- Who you can hang out with after school, and which talks play.
-- `chat` plays outside After school (and the first time you meet them, any time). No block used.
-- `scenes` play in After school, in order, one per hangout. The last one repeats once all are seen.
-- `metFlag` is set by the chat when you first meet them. Until then the chat plays instead of a hangout.
-- `recruit` plays right after any talk with them once Bond reaches the recruit rank. When it ends they join
-- your night party.
-- Where they stand each day comes from their `hangouts` list in Data/Classmates.

export type Plan = {
	chat: string,
	metFlag: string,
	scenes: { string },
	recruit: string,
}

local Hangouts: { [string]: Plan } = {
	Juno = {
		chat = "JunoIntro",
		metFlag = "metJuno",
		scenes = { "JunoHangout1", "JunoHangout2" },
		recruit = "JunoAwakens",
	},
	Theo = {
		chat = "TheoIntro",
		metFlag = "metTheo",
		scenes = { "TheoHangout1", "TheoHangout2" },
		recruit = "TheoAwakens",
	},
}

return Hangouts
