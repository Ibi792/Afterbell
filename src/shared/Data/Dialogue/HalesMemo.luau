--!strict
-- Story beat (Logic/Story, StoryService): Act 1, after The Final Exam's first clear. Priya has her color
-- back, and she brings what she saw at student council: Ms. Hale's "Focus Plan", sponsored by Stillwater.
-- Art club cut, library on a list. First time the crew hears both names together. Sets "storyMemo" at the end.

local HalesMemo = {
	id = "HalesMemo",
	title = "Act 1: The Focus Plan",
	cast = { "Priya", "Narrator" },
	start = "back",
	nodes = {
		back = {
			speaker = "Narrator",
			lines = {
				"Back up top. Priya is waiting by the lockers with a folder held to her chest. She looks awake again.",
			},
			next = "thanks",
		},
		thanks = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"I slept eight hours last night. Eight! I didn't even make a schedule for it.",
				"Thank you. For the exam thing. All of it.",
			},
			options = {
				{
					text = "You don't have to be perfect to be one of us.",
					next = "folder",
					effects = { bond = { Priya = 1 } },
				},
				{
					text = "Did you grade how well we saved you?",
					next = "grade",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		grade = {
			speaker = "Priya",
			mood = "smirk",
			lines = {
				"B plus. You took a while on floor two.",
				"...I'm joking. Mostly. It's an A.",
			},
			next = "folder",
		},
		folder = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"Okay, real thing. At student council, Ms. Hale handed out this. The Focus Plan.",
				"No art club next term. The library goes on a 'review list'. Fewer clubs, less noise.",
			},
			next = "logo",
		},
		logo = {
			speaker = "Narrator",
			lines = {
				"At the bottom of the page, small and neat: PROUDLY SPONSORED BY STILLWATER. A grey ring logo.",
			},
			next = "think",
		},
		think = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"Same ring as the speakers in Juno's world. I checked twice. I always check twice.",
				"Ms. Hale says it's to help us focus. She really seems to believe that.",
			},
			options = {
				{
					text = "Rosa lives for art club. This will crush her.",
					next = "people",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "A company paying for fewer feelings. That's no accident.",
					next = "people",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Let's just ask Ms. Hale about it.",
					next = "ask",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		ask = {
			speaker = "Priya",
			mood = "shocked",
			lines = {
				"Walk into the vice principal's office and say 'are you in on the jar thing'?",
				"...Bold. Maybe later. With a plan. A good one.",
			},
			next = "people",
		},
		people = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"Rosa's sketchbook. Ms. Okafor's library. Those aren't noise. They're why people like it here.",
				"I'm keeping a list now. Every place and person that starts going quiet.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Priya",
			mood = "smirk",
			lines = {
				"Theo's been acting weird too, by the way. Louder than usual. That's never a good sign.",
				"Whatever's next, we go in together. I'll bring snacks. Organized snacks.",
			},
			effects = { setFlags = { "storyMemo" } },
		},
	},
}

return HalesMemo
