--!strict
-- World 8's boss fight, phase 2 (BattleResolver rule 13): when The Quiet Architect erases the crew's color,
-- every friend you rallied for Saturday (Logic/Story.rallied) shouts one line from up on the lake, one a
-- round, and each line gives one fighter their color back. Keyed by Data/SideBonds id.
-- `name` is what the battle banner shows, `line` is the shout. Keep lines short: they fit one banner.

export type Voice = { name: string, line: string }

local FinaleVoices: { [string]: Voice } = {
	Rosa = { name = "Rosa", line = "Color outside the lines! That's where the good stuff is!" },
	Okafor = { name = "Ms. Okafor", line = "Every story needs a loud part. This is yours!" },
	Dale = { name = "Coach Dale", line = "Nobody sits on the bench tonight! Back in the game!" },
	Pip = { name = "Pip", line = "I see you! I still see all your colors!" },
	Hollis = { name = "Mr. Hollis", line = "Insert coin! You've got another life, kid!" },
	Lim = { name = "Mrs. Lim", line = "Hot noodles waiting at home! Come back to us!" },
	Joe = { name = "Grandpa Joe", line = "Wave back, kiddo! I know you're in there!" },
	Dex = { name = "Dex", line = "Bolt, maximum volume! Play them back in color!" },
}

return FinaleVoices
