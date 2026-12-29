--!strict
-- Story beat (Logic/Story, StoryService): Act 2's twist, the day after Lakeday comes back. Ms. Okafor digs
-- up an old yearbook: Ms. Hale used to be the art teacher, the one who started the art club she later cut.
-- Rosa found her old sketchbook, with a note about a quiet boy, "A.P.", she never made time for (a first
-- hint of Augustin Pale, docs/STORY.md). Ms. Hale walks in and says why she thinks feelings get in the
-- way. Then the Afterbell rings and she greys out: her own Hollow is up. Sets up world 7 (pitched in the
-- backlog Questions). Sets "storyHale" at the end.

local HalesHollow = {
	id = "HalesHollow",
	title = "Act 2: The Art Teacher",
	cast = { "Okafor", "Priya", "Rosa", "Hale", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"The next morning, Ms. Okafor waves you into the library's back room. Priya is already there.",
				"On the table sits an old Kessler Academy yearbook, open to the staff page.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"Lakeday got me thinking about who else in this town went quiet. So I went digging.",
				"Look at the art teacher. Paint on her cheek, laughing at something you can't see.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "shocked",
			lines = {
				"That's... Ms. Hale. That's MS. HALE?",
				"Ms. 'fewer clubs, less noise' Hale started the art club?",
			},
			options = {
				{
					text = "What happened to her?",
					next = "story",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "People don't change for no reason.",
					next = "story",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Maybe the paint dried and so did she.",
					next = "dried",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		dried = {
			speaker = "Priya",
			mood = "smirk",
			lines = {
				"That is a terrible joke. It's also weirdly the best theory we have.",
			},
			next = "story",
		},
		story = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"She cared about every kid like they were her own. Art shows, late nights, happy tears at every one.",
				"Then one spring she just stopped. Left the club, moved into the office, never painted again.",
				"I never asked why. Sensible people don't pry. I'm done being that sensible.",
			},
			next = "rosa",
		},
		rosa = {
			speaker = "Rosa",
			mood = "worried",
			lines = {
				"Um, hi. I found this when they emptied the art closet. It's her old sketchbook.",
				"Everything in it is kids. Hundreds of them. Laughing, painting, falling asleep on the desks.",
			},
			next = "sketch",
		},
		sketch = {
			speaker = "Narrator",
			lines = {
				"The last page is a small boy alone at the back of the art room, holding up a drawing nobody is looking at.",
				"Under it, in neat pencil: 'A.P. asked me to look at his work. I said tomorrow. Then he moved away.'",
				"The door swings open.",
			},
			next = "hale",
		},
		hale = {
			speaker = "Hale",
			mood = "normal",
			lines = {
				"The library is closed before first period. And that sketchbook is school property.",
			},
			options = {
				{
					text = "Why did you stop painting?",
					next = "why",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Who's A.P.?",
					next = "ap",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "We were just admiring your old haircut.",
					next = "hair",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		hair = {
			speaker = "Hale",
			mood = "smirk",
			lines = {
				"It was a bold choice. I stand by it. ...Give me the book, please.",
			},
			next = "why",
		},
		ap = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"A student. A long time ago. He isn't anyone you'd know.",
			},
			next = "why",
		},
		why = {
			speaker = "Hale",
			mood = "worried",
			lines = {
				"I felt everything. Every kid, every show, every bad day. I thought that made me a good teacher.",
				"And while I was busy feeling all of it, one quiet boy needed five minutes. I never gave them.",
				"Feelings get in the way. Someone I trust helped me see that. A calmer school is a fairer school.",
			},
			next = "answer",
		},
		answer = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"Ms. Hale, I used to say that to myself in the mirror. Be calm, be perfect, don't need anyone.",
				"It didn't make me fair. It just made me tired. And alone.",
			},
			options = {
				{
					text = "Caring didn't fail him. Doing it alone did.",
					next = "bell",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Is the someone you trust Stillwater?",
					next = "bell",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"Then the Afterbell rings. In the middle of the morning, deep and slow.",
				"Ms. Hale's hand stops on the door handle. Her colors drain all at once, like someone turned a dial down.",
			},
			next = "leave",
		},
		leave = {
			speaker = "Hale",
			mood = "shocked",
			lines = {
				"I don't hear anything. There is nothing to hear.",
				"Excuse me. I have a meeting.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"She's greying. And I'd bet my library card her Hollow just woke up down there.",
				"Tonight, then. Bring the sketchbook. Somebody should finally look at those drawings.",
			},
			effects = { setFlags = { "storyHale" } },
		},
	},
}

return HalesHollow
