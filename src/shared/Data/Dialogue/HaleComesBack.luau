--!strict
-- Story beat (Logic/Story, StoryService): back in the hub after Office Hours (world 7) falls. Ms. Hale has
-- her color back. She gives Rosa back the art club, finally looks at the sketchbook, and says who A.P. is:
-- Augustin Pale, the quiet boy she never made time for, who grew up to found Stillwater. He was the
-- "someone she trusts". Sets up Act 3 (docs/STORY.md). Sets "storyHaleBack" at the end.

local HaleComesBack = {
	id = "HaleComesBack",
	title = "Act 2: Office Hours Are Over",
	cast = { "Hale", "Rosa", "Okafor", "Priya", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"The next morning, the FOCUS PLAN poster outside the office is gone. Someone has taped a kid's drawing in its place.",
				"Ms. Hale is in the art room, sleeves rolled up, wiping grey paint off an old easel. There's a teal smudge on her cheek.",
			},
			next = "hale",
		},
		hale = {
			speaker = "Hale",
			mood = "shocked",
			lines = {
				"Oh. You. I had the strangest night. A desk the size of a house, and all of you, and a lot of shouting.",
				"I woke up and the first thing I wanted to do was paint. I haven't wanted that in fifteen years.",
			},
			options = {
				{
					text = "Welcome back, Ms. Hale.",
					next = "back",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "So what happens to the Focus Plan now?",
					next = "plan",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "You've got paint on your face. It's a good look.",
					next = "paint",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		paint = {
			speaker = "Hale",
			mood = "smirk",
			lines = {
				"I know. I'm leaving it there. Vice principals are allowed one bold choice per decade.",
			},
			next = "plan",
		},
		back = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"Thank you. I'm not sure I deserve the welcome yet. But I'd like to earn it.",
			},
			next = "plan",
		},
		plan = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"The Focus Plan is in the recycling bin. The library stays open. The clubs stay open.",
				"And there's one thing I should have done a long time ago. Rosa? Could you come here, please?",
			},
			next = "rosa",
		},
		rosa = {
			speaker = "Rosa",
			mood = "worried",
			lines = {
				"Um. Am I in trouble for the sketchbook? I can give it back.",
			},
			next = "club",
		},
		club = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"Keep it. And keep this too. The art club's key. The room is yours on Tuesdays and Thursdays, and any day it rains.",
				"I'll bring snacks. I'll look at every single drawing. Today, not tomorrow.",
			},
			options = {
				{
					text = "Rosa, you're a club president now!",
					next = "rosaHappy",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Say something, Rosa. She means it.",
					next = "rosaHappy",
					effects = { stats = { Heart = 1 } },
				},
			},
		},
		rosaHappy = {
			speaker = "Rosa",
			mood = "smirk",
			lines = {
				"I, um. Okay. Okay! First meeting is today. Everybody's invited. Even people who think they can't draw.",
				"Especially them.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"Ms. Hale, can I ask about the last page? The boy at the back of the room. A.P.",
			},
			next = "ap",
		},
		ap = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"His name was Augustin. Augustin Pale. He drew cities. Huge, careful, perfectly quiet cities.",
				"He asked me to look at one, and I said tomorrow. His family moved away that week.",
				"Years later he came back to Kessler in a very nice suit, with a company called Stillwater.",
			},
			options = {
				{
					text = "He's the someone you trusted.",
					next = "pale",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Wait. Stillwater's boss went to OUR school?",
					next = "pale",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Did he at least get a gold star?",
					next = "star",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		star = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"No. That's rather the whole problem, isn't it.",
			},
			next = "pale",
		},
		pale = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"He told me feelings were what made me fail him. That a calmer town would be fairer to everyone.",
				"I believed him, because it was easier than saying sorry. He doesn't think anyone ever listened to him.",
				"And he means to make sure nobody in Kessler has to feel that way again. By making sure nobody feels anything.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"The jars. The calm drinks. The arcade, the library, the lake. It was all one plan, and it was always his.",
				"Then the next Hollow we have to face is the biggest one in town.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"If you go after him, go together. Don't do any of it alone. That was my mistake.",
				"And if you ever find that quiet city of his, tell Augustin I'm ready to look at his drawing now.",
			},
			effects = { setFlags = { "storyHaleBack" } },
		},
	},
}

return HaleComesBack
