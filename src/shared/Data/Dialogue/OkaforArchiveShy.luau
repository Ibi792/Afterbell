--!strict
-- Plays at Ms. Okafor's rank 3 until your Smarts is rank 2. No time used.

local OkaforArchiveShy = {
	id = "OkaforArchiveShy",
	title = "Not ready",
	cast = { "Okafor", "Narrator" },
	start = "hold",
	nodes = {
		hold = {
			speaker = "Okafor",
			lines = {
				"I was going to show you the archive room today. The one with all the old zines.",
				"Hmm. Maybe another day. It's a lot of reading.",
			},
			next = "hint",
		},
		hint = {
			speaker = "Narrator",
			lines = { "(Ms. Okafor wants to see you're ready for it. Raise Smarts to rank 2.)" },
		},
	},
}

return OkaforArchiveShy
