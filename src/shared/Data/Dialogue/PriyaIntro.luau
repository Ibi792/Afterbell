--!strict
-- First talk with Priya Nand, the class president who signs up for everything.
-- Meeting her sets the "metPriya" flag. After that she opens with a short "you again" chat
-- that gives no points, so it can't be farmed. Real Bond scenes are the hangouts (Data/Hangouts).

local PriyaIntro = {
	id = "PriyaIntro",
	title = "Clipboard girl",
	cast = { "Priya" },
	start = "hello",
	starts = {
		{ ifFlag = "metPriya", node = "hiAgain" },
	},
	nodes = {
		hello = {
			speaker = "Priya",
			lines = {
				"Oh! You're the transfer student. Perfect. I'm Priya, class president.",
				"Can you sign up for the bake sale, the cleanup crew, and the spring play? Just kidding. Unless?",
			},
			options = {
				{
					text = "That's a lot of stuff. Are you running all of it?",
					next = "all",
					effects = { stats = { Smarts = 1 }, bond = { Priya = 2 } },
				},
				{
					text = "Sure, put me down for one.",
					next = "one",
					effects = { stats = { Heart = 1 }, bond = { Priya = 2 } },
				},
				{
					text = "Can I sign up to eat the bake sale?",
					next = "eat",
					silly = true,
					effects = { bond = { Priya = 3 } },
				},
			},
		},
		all = {
			speaker = "Priya",
			lines = { "All of it. Plus the debate team. And the garden club. It's fine! Totally fine." },
			next = "tired",
		},
		one = {
			speaker = "Priya",
			lines = { "Really? Nobody ever says yes on the first ask. Writing you in. In pen." },
			next = "tired",
		},
		eat = {
			speaker = "Priya",
			lines = { "That's not a job.", "...Actually, we do need a taste tester. Don't tell anyone." },
			next = "tired",
		},
		tired = {
			speaker = "Priya",
			lines = {
				"Sorry, I talk fast. I've had three meetings today and it's not even lunch.",
			},
			options = {
				{
					text = "You should take a break sometime.",
					next = "break",
					effects = { stats = { Heart = 1 }, bond = { Priya = 3 } },
				},
				{
					text = "Three meetings? That's impressive.",
					next = "impressive",
					effects = { stats = { Nerve = 1 }, bond = { Priya = 2 } },
				},
				{
					text = "I've had zero meetings. I'm the champion of resting.",
					next = "champion",
					silly = true,
					effects = { stats = { Style = 1 }, bond = { Priya = 2 } },
				},
			},
		},
		["break"] = {
			speaker = "Priya",
			lines = { "A break. Ha. Maybe after exams. And the play. And..." },
			next = "bye",
		},
		impressive = {
			speaker = "Priya",
			lines = { "Thanks! If I stop being impressive, I don't know what I'd be." },
			next = "bye",
		},
		champion = {
			speaker = "Priya",
			lines = { "That sounds amazing. And also illegal. Is it illegal?" },
			next = "bye",
		},
		bye = {
			speaker = "Priya",
			lines = { "Oops, I'm late for something. I'm always late for something. See you!" },
			effects = { setFlags = { "metPriya" }, bond = { Priya = 2 } },
		},

		hiAgain = {
			speaker = "Priya",
			lines = { "Hi! Can't talk long, I've got a list. I've always got a list." },
			options = {
				{ text = "Need a hand with it?", next = "hand" },
				{ text = "Good luck with the list.", next = nil },
				{ text = "Is the list about me? Be honest.", next = "aboutMe", silly = true },
			},
		},
		hand = {
			speaker = "Priya",
			lines = { "Maybe later. Thanks for asking, though. People never ask." },
		},
		aboutMe = {
			speaker = "Priya",
			lines = { "Item seven: 'Be nice to the transfer kid.' So, kind of?" },
		},
	},
}

return PriyaIntro
