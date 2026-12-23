--!strict
-- Story beat (Logic/Story, StoryService): right after the day 1 Echo pick, before the Morning quiz. You jolt
-- awake at your desk the next morning and Juno is in the classroom doorway. She heard the Afterbell too. She leaves before saying her name, which
-- is very her; the real meeting is still JunoIntro at her hangout spot. Sets "storyHeardIt" at the end.

local JunoHeardIt = {
	id = "JunoHeardIt",
	title = "After the bell",
	cast = { "Juno", "Narrator" },
	start = "wake",
	nodes = {
		wake = {
			speaker = "Narrator",
			lines = {
				"You jolt awake at your desk. Morning light. The first bell is ringing, normal and bright.",
				"Was it a dream? Someone is leaning in the doorway, headphones around her neck.",
			},
			next = "heard",
		},
		heard = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"You heard it too, didn't you? Last night. The second bell, at six.",
				"Don't look at me like that. Nobody else ever looks up when it rings.",
			},
			options = {
				{
					text = "I heard it. Then the floor turned into water.",
					next = "floor",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Are you okay? You look like you saw it too.",
					next = "okay",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "I think I slept here all night.",
					next = "nap",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		nap = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Gross. Also no. You were gone. Like, gone gone.",
				"Your chair was still spinning when I walked in.",
			},
			next = "floor",
		},
		okay = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Me? I'm always fine.",
				"...I've heard it every night for two weeks. I just never went down.",
			},
			next = "floor",
		},
		floor = {
			speaker = "Juno",
			mood = "normal",
			lines = {
				"There's a place under the school. People call it the Underside, like it's a joke.",
				"It's made of all the stuff people won't say. And something down there is getting big.",
			},
			next = "grey",
		},
		grey = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Have you noticed how quiet this town is? Like somebody turned everyone's volume down.",
				"The shops close early. Kids just sit there. Nobody even complains about it.",
			},
			options = {
				{
					text = "Then we go back down and find out why.",
					next = "bye",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "You don't have to figure it out alone.",
					next = "alone",
					effects = { stats = { Heart = 1 } },
				},
			},
		},
		alone = {
			speaker = "Juno",
			mood = "smirk",
			lines = { "Who said I was figuring anything out?", "...Okay. Maybe I was." },
			next = "bye",
		},
		bye = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"The bell rings every evening. If you go down there again, don't be weird about it.",
				"See you around, transfer kid. Don't tell anyone, okay?",
			},
			next = "gone",
		},
		gone = {
			speaker = "Narrator",
			lines = {
				"She's gone before you can ask her name.",
				"Out the window, a billboard over the street flickers on: STILLWATER. FEEL LESS. LIVE MORE.",
			},
			effects = { setFlags = { "storyHeardIt" } },
		},
	},
}

return JunoHeardIt
