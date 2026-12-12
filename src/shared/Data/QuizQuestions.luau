--!strict
-- Morning class quiz questions. Each right answer gives 1 point in the question's stat.
-- `answer` is the index of the right option. Options get shuffled per player, so order here doesn't matter.
-- Keep prompts short (they have to fit on a phone) and options to 3. Tests check all of this.
-- Mostly Smarts, with a few trivia questions for the other stats so every stat can grow in the morning.

export type QuestionDef = {
	id: string,
	stat: "Nerve" | "Heart" | "Style" | "Smarts",
	prompt: string,
	options: { string },
	answer: number,
}

local QuizQuestions: { QuestionDef } = {
	-- Smarts
	{
		id = "times7x8",
		stat = "Smarts",
		prompt = "What's 7 x 8?",
		options = { "54", "56", "64" },
		answer = 2,
	},
	{
		id = "closestPlanet",
		stat = "Smarts",
		prompt = "Which planet is closest to the Sun?",
		options = { "Venus", "Mercury", "Mars" },
		answer = 2,
	},
	{
		id = "hexagon",
		stat = "Smarts",
		prompt = "How many sides does a hexagon have?",
		options = { "5", "6", "8" },
		answer = 2,
	},
	{
		id = "plantsBreathe",
		stat = "Smarts",
		prompt = "Plants take in which gas to make food?",
		options = { "Oxygen", "Carbon dioxide", "Helium" },
		answer = 2,
	},
	{
		id = "biggestOcean",
		stat = "Smarts",
		prompt = "Which is the biggest ocean?",
		options = { "Atlantic", "Indian", "Pacific" },
		answer = 3,
	},
	{
		id = "halfOf150",
		stat = "Smarts",
		prompt = "What's half of 150?",
		options = { "65", "75", "85" },
		answer = 2,
	},
	{
		id = "waterFreezes",
		stat = "Smarts",
		prompt = "Water freezes at how many degrees Celsius?",
		options = { "0", "10", "32" },
		answer = 1,
	},
	{
		id = "spiderLegs",
		stat = "Smarts",
		prompt = "How many legs does a spider have?",
		options = { "6", "8", "10" },
		answer = 2,
	},
	{
		id = "mammal",
		stat = "Smarts",
		prompt = "Which one of these is a mammal?",
		options = { "Shark", "Dolphin", "Trout" },
		answer = 2,
	},
	{
		id = "capitalJapan",
		stat = "Smarts",
		prompt = "What's the capital of Japan?",
		options = { "Kyoto", "Osaka", "Tokyo" },
		answer = 3,
	},
	{
		id = "add12and19",
		stat = "Smarts",
		prompt = "What's 12 + 19?",
		options = { "31", "29", "33" },
		answer = 1,
	},
	{
		id = "noCorners",
		stat = "Smarts",
		prompt = "Which shape has no corners?",
		options = { "Circle", "Square", "Triangle" },
		answer = 1,
	},

	-- Style
	{
		id = "blueYellow",
		stat = "Style",
		prompt = "Mix blue and yellow paint and you get...",
		options = { "Green", "Purple", "Orange" },
		answer = 1,
	},
	{
		id = "primaryColor",
		stat = "Style",
		prompt = "Which one is a primary color in painting?",
		options = { "Pink", "Red", "Brown" },
		answer = 2,
	},
	{
		id = "guitarStrings",
		stat = "Style",
		prompt = "How many strings does a regular guitar have?",
		options = { "4", "6", "12" },
		answer = 2,
	},
	{
		id = "oppositeRed",
		stat = "Style",
		prompt = "What color sits opposite red on the color wheel?",
		options = { "Blue", "Green", "Yellow" },
		answer = 2,
	},

	-- Nerve
	{
		id = "chessFirst",
		stat = "Nerve",
		prompt = "In chess, which side moves first?",
		options = { "White", "Black", "Whoever's oldest" },
		answer = 1,
	},
	{
		id = "basketballTeam",
		stat = "Nerve",
		prompt = "How many players per team are on a basketball court?",
		options = { "5", "6", "11" },
		answer = 1,
	},
	{
		id = "tallestMountain",
		stat = "Nerve",
		prompt = "What's the tallest mountain on Earth?",
		options = { "K2", "Everest", "Kilimanjaro" },
		answer = 2,
	},
	{
		id = "ollie",
		stat = "Nerve",
		prompt = "On a skateboard, an ollie is a...",
		options = { "Jump", "Spin", "Wipeout" },
		answer = 1,
	},

	-- Heart
	{
		id = "dolphinPods",
		stat = "Heart",
		prompt = "Dolphins live together in groups called...",
		options = { "Pods", "Herds", "Flocks" },
		answer = 1,
	},
	{
		id = "beesHoney",
		stat = "Heart",
		prompt = "Bees make honey from flower...",
		options = { "Leaves", "Nectar", "Roots" },
		answer = 2,
	},
	{
		id = "lionPride",
		stat = "Heart",
		prompt = "A family of lions is called a...",
		options = { "Pride", "Pack", "School" },
		answer = 1,
	},
	{
		id = "babyKangaroo",
		stat = "Heart",
		prompt = "What's a baby kangaroo called?",
		options = { "Joey", "Kid", "Calf" },
		answer = 1,
	},
}

return QuizQuestions
