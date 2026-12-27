--!strict
-- Story beat (Logic/Story, StoryService): Act 2, the day after the arcade lights back up. Ms. Hale's Focus
-- Plan (Priya brought it up in HalesMemo) closes the library early. Ms. Okafor is packing books and greying
-- out. Then the Afterbell rings and she hears it, for the first time since she was a kid.
-- Sets "storyLibrary" at the end.

local LibraryOnTheList = {
	id = "LibraryOnTheList",
	title = "Act 2: Closed for Review",
	cast = { "Priya", "Okafor", "Narrator" },
	start = "hall",
	nodes = {
		hall = {
			speaker = "Narrator",
			lines = {
				"The next morning the hallway is too quiet. Ms. Okafor's book cart is half empty.",
				"A pale sign stands next to it: LIBRARY CLOSED FOR REVIEW. Smaller: Focus Plan. Sponsored by Stillwater.",
				"Ms. Okafor is putting books into a box marked ARCHIVE. Slowly. One at a time.",
			},
			next = "priya",
		},
		priya = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"It's the list. Ms. Hale's Focus Plan. I told you the library was on it.",
				"I thought we had until next term. She moved it up.",
			},
			options = {
				{
					text = "You warned us. This isn't on you.",
					next = "okafor",
					effects = { bond = { Priya = 1 } },
				},
				{
					text = "Can student council stop it?",
					next = "council",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Quick, we check out every book so they can't close it.",
					next = "checkout",
					silly = true,
					effects = { stats = { Style = 1 } },
				},
			},
		},
		council = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"I asked. Ms. Hale said the council doesn't set priorities. Then she smiled at me like I was a pop quiz.",
				"So, no.",
			},
			next = "okafor",
		},
		checkout = {
			speaker = "Priya",
			mood = "smirk",
			lines = {
				"There are four thousand books in there. I did the math. We'd be done when we're forty.",
				"...I'm not saying no, though.",
			},
			next = "okafor",
		},
		okafor = {
			speaker = "Narrator",
			lines = {
				"Ms. Okafor looks up. Same cardigan. Same little book pin.",
				"But the color has gone out of her, like a page left in the sun too long.",
			},
			next = "okaforTalks",
		},
		okaforTalks = {
			speaker = "Okafor",
			mood = "normal",
			lines = {
				"Oh, hello, you two. Don't mind me. Ms. Hale says it's more efficient this way.",
				"Fewer distractions, more focus. And I'm retiring anyway. So it's tidy. Everything in its box.",
			},
			options = {
				{
					text = "The library isn't a distraction. It's where people go.",
					next = "tidy",
					effects = { stats = { Heart = 1 } },
				},
				{
					text = "Who decided this? Ms. Hale, or Stillwater?",
					next = "tidy",
					effects = { stats = { Smarts = 1 } },
				},
				{
					text = "Can I still return my overdue book? It's been... a while.",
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
				"No fine, dear. There's no library left to fine you for.",
				"Huh. That should have been a joke. It doesn't feel like anything.",
			},
			next = "bell",
		},
		tidy = {
			speaker = "Okafor",
			mood = "worried",
			lines = {
				"Somebody has to stop caring first. It may as well be me.",
				"It's easier. Mr. Hollis said so too, before he changed his mind.",
			},
			next = "bell",
		},
		bell = {
			speaker = "Narrator",
			lines = {
				"Then it rings. Deep, slow, wrong. The Afterbell, in the middle of a school morning.",
				"Ms. Okafor's hand stops over the box. She goes very still.",
			},
			next = "heard",
		},
		heard = {
			speaker = "Okafor",
			mood = "shocked",
			lines = {
				"That bell. I haven't heard that bell since I was your age.",
				"I told myself I imagined it. For forty years, I told myself that.",
				"...Never mind. Old ears. Run along to class.",
			},
			next = "plan",
		},
		plan = {
			speaker = "Priya",
			mood = "worried",
			lines = {
				"She heard it when she was a kid. Juno is going to lose it.",
				"First the arcade, now the library. Stillwater isn't picking random places. It's picking the places people go to feel things.",
			},
			options = {
				{
					text = "Then the Underside is building a world out of her next.",
					next = "end",
					effects = { stats = { Nerve = 1 } },
				},
				{
					text = "We need to see the rest of that list.",
					next = "end",
					effects = { stats = { Smarts = 1 } },
				},
			},
		},
		["end"] = {
			speaker = "Priya",
			mood = "normal",
			lines = {
				"I'll get a copy of the whole Focus Plan. Somehow. Without getting in trouble. Probably.",
				"And when the way in opens, we go down for Ms. Okafor. She still has my favorite book on hold.",
			},
			effects = { setFlags = { "storyLibrary" } },
		},
	},
}

return LibraryOnTheList
