--!strict
-- Story beat (Logic/Story, StoryService): back in the hub after The Big Hush (world 5) falls. The closing
-- sign and the ARCHIVE boxes are gone, the book cart is full again, and Ms. Okafor has her color back.
-- She stops pretending she never heard the Afterbell. Sets "storyLibraryBack" at the end.

local LibraryReopens = {
	id = "LibraryReopens",
	title = "Story Time",
	cast = { "Priya", "Okafor", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"Back in the hallway, the pale sign is gone. So are the ARCHIVE boxes.",
				"Ms. Okafor's book cart is full again. Overfull, actually. Books are stacked on top of books.",
				"Somewhere a page turns. Then another. The hallway sounds like whispering.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Okafor",
			mood = "shocked",
			lines = {
				"Oh! There you are. I just unpacked every box. Every single one. I couldn't stop.",
				"One minute I was taping them shut, and the next I thought, what on earth am I doing putting stories in boxes?",
			},
			options = {
				{
					text = "You look like yourself again.",
					next = "color",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "What about Ms. Hale's Focus Plan?",
					next = "plan",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "So... about my overdue book.",
					next = "overdue",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		overdue = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"Oh, there's a fine now. One fine. You have to tell me if you liked it.",
			},
			next = "plan",
		},
		color = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"Do I? I feel like someone opened a window in a room I forgot had windows.",
			},
			next = "plan",
		},
		plan = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"I told Ms. Hale the library stays open. Lunch and after school. I'm not retiring quietly.",
				"She said the Focus Plan was 'not optional'. I said neither is reading. Then I left before she could answer.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "smirk",
			lines = {
				"You walked out on Ms. Hale? Ms. Okafor. That's the coolest thing anyone at this school has ever done.",
			},
			options = {
				{
					text = "Priya's right. You were amazing.",
					next = "bell",
					effects = { bond = { Priya = 1 } },
				},
				{
					text = "Stillwater won't like that.",
					next = "worry",
					effects = { stats = { Nerve = 1 } },
				},
			},
		},
		worry = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"No. First the arcade said no, now the library. They're going to notice the town pushing back.",
			},
			next = "bell",
		},
		bell = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"There's something else. The bell. The one that rang the morning they closed the library.",
				"When I was your age, I heard it too. I followed it once. I saw things down there I told myself were a dream.",
				"I've been pretending for forty years. I think I'm done pretending.",
			},
			next = "end",
		},
		["end"] = {
			speaker = "Okafor",
			mood = "smirk",
			lines = {
				"So. If you two ever need a quiet place to talk about loud things, the back room of the library is yours.",
				"And bring that book back. I'm serious about the fine.",
			},
			effects = { setFlags = { "storyLibraryBack" } },
		},
	},
}

return LibraryReopens
