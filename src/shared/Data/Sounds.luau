--!strict
-- Every sound in the game. The files are originals made by tools/sounds/make_sounds.py into assets/sounds/.
-- The "Upload sounds" GitHub job uploads new or changed files to Roblox and writes their ids into
-- Data/SoundIds. A sound with no id yet just stays quiet. `volume` evens out loud and soft files.
-- group: the SoundService group the volume settings control ("Effects" or "Music").

export type Sound = {
	file: string, -- under assets/sounds/
	group: "Effects" | "Music",
	volume: number,
	looped: boolean?,
}

local Sounds: { [string]: Sound } = {
	-- Buttons
	tap = { file = "tap.ogg", group = "Effects", volume = 0.35 },
	confirm = { file = "confirm.ogg", group = "Effects", volume = 0.4 },
	back = { file = "back.ogg", group = "Effects", volume = 0.4 },
	-- Battle
	hit = { file = "hit.ogg", group = "Effects", volume = 0.6 },
	crit = { file = "crit.ogg", group = "Effects", volume = 0.7 },
	heal = { file = "heal.ogg", group = "Effects", volume = 0.5 },
	guard = { file = "guard.ogg", group = "Effects", volume = 0.6 },
	win = { file = "win.ogg", group = "Effects", volume = 0.6 },
	lose = { file = "lose.ogg", group = "Effects", volume = 0.55 },
	-- Getting better at things
	level_up = { file = "level_up.ogg", group = "Effects", volume = 0.6 },
	rank_up = { file = "rank_up.ogg", group = "Effects", volume = 0.55 },
	-- Morning quiz
	quiz_right = { file = "quiz_right.ogg", group = "Effects", volume = 0.55 },
	quiz_wrong = { file = "quiz_wrong.ogg", group = "Effects", volume = 0.35 },
	-- Talks and the Underside
	talk = { file = "talk.ogg", group = "Effects", volume = 0.25 },
	gift = { file = "gift.ogg", group = "Effects", volume = 0.5 },
	stairs = { file = "stairs.ogg", group = "Effects", volume = 0.5 },
	rest = { file = "rest.ogg", group = "Effects", volume = 0.5 },
	echo_join = { file = "echo_join.ogg", group = "Effects", volume = 0.5 },
	rush = { file = "rush.ogg", group = "Effects", volume = 0.65 },
	-- The opening (Data/Intro)
	bell_school = { file = "bell_school.ogg", group = "Effects", volume = 0.5 },
	bell_after = { file = "bell_after.ogg", group = "Effects", volume = 0.7 },
	drop = { file = "drop.ogg", group = "Effects", volume = 0.6 },
	echo_burst = { file = "echo_burst.ogg", group = "Effects", volume = 0.65 },
	-- Hub ambience loops (Data/Ambience places them; they fade with distance)
	amb_birds = { file = "amb_birds.ogg", group = "Effects", volume = 0.3, looped = true },
	amb_arcade = { file = "amb_arcade.ogg", group = "Effects", volume = 0.25, looped = true },
	amb_wind = { file = "amb_wind.ogg", group = "Effects", volume = 0.3, looped = true },
	-- Music loops (Logic/SoundCues.music picks one)
	music_day = { file = "music_day.ogg", group = "Music", volume = 0.35, looped = true },
	music_underside = { file = "music_underside.ogg", group = "Music", volume = 0.35, looped = true },
	music_battle = { file = "music_battle.ogg", group = "Music", volume = 0.4, looped = true },
	music_boss = { file = "music_boss.ogg", group = "Music", volume = 0.45, looped = true },
}

return Sounds
