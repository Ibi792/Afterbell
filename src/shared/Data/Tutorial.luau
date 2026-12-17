--!strict
-- The how-to-play cards. They show once on a brand new save (before the Echo pick), and any time
-- from Settings > How to play. Plain, short, kid friendly. Edit freely; tests keep them phone sized.

export type Page = { title: string, body: string }

local Tutorial: { Page } = {
	{
		title = "Welcome to Kessler Academy!",
		body = "You're the new transfer student. Every day has three parts: Morning, After school and Evening. Tap Next to move the day along.",
	},
	{
		title = "Morning",
		body = "Class starts with a quick 3 question quiz. Right answers raise your Nerve, Heart, Style or Smarts.",
	},
	{
		title = "After school",
		body = "Hang out with classmates and people around school. Friends get closer, and some of them join you at night.",
	},
	{
		title = "Evening",
		body = "Go Into the Underside and fight with your Echo. Wins give XP, Marks, snacks and sometimes gear. Or skip it and hang out instead.",
	},
	{
		title = "Your Echo",
		body = "Your Echo is a spirit partner with one weird rule. Pick one that sounds fun. You can win more Echoes in the Underside later.",
	},
}

return Tutorial
