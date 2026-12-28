--!strict
-- Story beat (Logic/Story, StoryService): Act 2, the day after the library reopens. Stillwater has bought
-- the pier and cancelled Lakeday, the town's summer fair, where Mrs. Lim was finally going to open her
-- first noodle stand. She greys out. Ms. Okafor tells Juno and the player what she saw down there as a kid:
-- a lake, flat as glass. Sets up world 6 (the lake, pitched in the backlog Questions).
-- Sets "storyLake" at the end.

local LakeGoesStill = {
	id = "LakeGoesStill",
	title = "Act 2: Calm Waters",
	cast = { "Juno", "Lim", "Okafor", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"The next morning there's no line at the lunch counter. The bell on it doesn't ring once.",
				"A pale sign stands next to it: LAKEDAY FAIR CANCELLED. Smaller: The pier is now Stillwater Calm Waters.",
				"Mrs. Lim is rolling up a red banner that says LIM'S NOODLES. Her colors are fading.",
			},
			next = "lim",
		},
		lim = {
			speaker = "Lim",
			mood = "worried",
			lines = {
				"Oh. Hello, dear. Pasta today. Or not. It doesn't matter much, does it?",
				"I signed up for a stand at Lakeday. My first one ever. Then they bought the pier, and the fair is gone.",
				"Maybe it's a sign. Some dreams are better kept in a notebook.",
			},
			options = {
				{
					text = "Your noodles deserve more than a notebook.",
					next = "juno",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Who decided to cancel it?",
					next = "who",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "I'll eat a whole stand's worth of noodles. Watch me.",
					next = "eat",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		who = {
			speaker = "Lim",
			mood = "normal",
			lines = {
				"A very polite letter. 'For a calmer Kessler.' Ms. Hale signed it too. Town council, school board, both.",
			},
			next = "juno",
		},
		eat = {
			speaker = "Lim",
			mood = "smirk",
			lines = {
				"Ha. You'd need a bigger stomach and a smaller spoon. ...Thank you, dear. Almost made me laugh.",
			},
			next = "juno",
		},
		juno = {
			speaker = "Juno",
			mood = "worried",
			lines = {
				"Stillwater. Still water. They named the whole company after our lake. How did I never notice that?",
				"First the arcade, then the library. Now the pier. They're not buying shops. They're buying the loud places.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"Back room. Both of you. Now, please.",
				"When I was a kid and I followed the bell, I didn't find a party or an exam. I found a lake.",
				"Flat as glass. Not a ripple. And under the water, every voice in town, talking, and nobody could hear them.",
			},
			options = {
				{
					text = "That's where the lake's feelings went.",
					next = "bell",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "Did you ever go back?",
					next = "back",
					effects = { stats = { Heart = 1 } },
				},
			},
		},
		back = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"No. I told myself it was a dream and became a very sensible librarian. Forty years of sensible.",
			},
			next = "bell",
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"Then the Afterbell rings. In the middle of the morning, again. Deep and slow.",
				"Through the window, the lake doesn't sparkle anymore. It just sits there, perfectly still.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Juno",
			mood = "smirk",
			lines = {
				"Okay. So the lake's next. And Mrs. Lim's stand is down there with it.",
				"Tonight we go in. Ms. Okafor, you're the only one who's seen it. Want to finally finish that dream?",
			},
			effects = { setFlags = { "storyLake" } },
		},
	},
}

return LakeGoesStill
