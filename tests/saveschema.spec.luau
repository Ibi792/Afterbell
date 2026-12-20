local SaveSchema = require("../src/shared/Logic/SaveSchema")

local A, B = "server-a", "server-b"

return function(t)
	t.test("new players get an empty current-version save", function()
		local blob = SaveSchema.migrate(nil) :: any
		t.eq(blob.version, SaveSchema.VERSION)
		t.eq(next(blob.bonds), nil)
		t.eq(blob.calendar, nil)
	end)

	t.test("kickoff saves (no version) upgrade and keep progress", function()
		local old = { calendar = { day = 3, block = "Evening" }, stats = { Nerve = 4 } }
		local blob = SaveSchema.migrate(old) :: any
		t.eq(blob.version, 1)
		t.eq(blob.calendar.day, 3)
		t.eq(blob.stats.Nerve, 4)
		t.ok(type(blob.bonds) == "table")
		t.eq(old.version, nil, "input not mutated")
	end)

	t.test("saves from a newer game version are left alone", function()
		t.eq(SaveSchema.migrate({ version = SaveSchema.VERSION + 1 }), nil)
		local blob, why = SaveSchema.claim({ version = 99 }, A, 0)
		t.eq(blob, nil)
		t.eq(why, "tooNew")
		t.eq(SaveSchema.write({ version = 99 }, { stats = {} }, A, 0, true), nil)
	end)

	t.test("junk fields get cleaned", function()
		local blob = SaveSchema.migrate({
			version = 1,
			calendar = "oops",
			bonds = { Juno = 12.7, Theo = "lots", [5] = 3 },
			lock = { jobId = 7 },
		}) :: any
		t.eq(blob.calendar, nil)
		t.eq(blob.bonds.Juno, 12)
		t.eq(blob.bonds.Theo, nil)
		t.eq(blob.lock, nil)
	end)

	t.test("claiming an unlocked save takes the lock", function()
		local blob, why = SaveSchema.claim(nil, A, 100)
		t.eq(why, "ok")
		t.eq((blob :: any).lock.jobId, A)
		t.eq((blob :: any).lock.at, 100)
	end)

	t.test("another server can't claim a fresh lock", function()
		local held = SaveSchema.claim(nil, A, 100)
		local blob, why = SaveSchema.claim(held, B, 150)
		t.eq(blob, nil)
		t.eq(why, "locked")
	end)

	t.test("a stale lock (crashed server) can be taken over", function()
		local held = SaveSchema.claim(nil, A, 100)
		local blob, why = SaveSchema.claim(held, B, 100 + SaveSchema.LOCK_TIMEOUT)
		t.eq(why, "ok")
		t.eq((blob :: any).lock.jobId, B)
	end)

	t.test("the same server can reclaim its own lock", function()
		local held = SaveSchema.claim(nil, A, 100)
		local _, why = SaveSchema.claim(held, A, 110)
		t.eq(why, "ok")
	end)

	t.test("one blob holds calendar, stats, and bonds", function()
		local held = SaveSchema.claim(nil, A, 100)
		local written = SaveSchema.write(held, {
			calendar = { day = 2 },
			stats = { Heart = 3 },
			bonds = { Juno = 10 },
		}, A, 120, false) :: any
		t.eq(written.version, SaveSchema.VERSION)
		t.eq(written.calendar.day, 2)
		t.eq(written.stats.Heart, 3)
		t.eq(written.bonds.Juno, 10)
		t.eq(written.lock.at, 120, "autosave refreshes the lock")
	end)

	t.test("writing keeps sections this server didn't send", function()
		local held = SaveSchema.write(SaveSchema.claim(nil, A, 0), { bonds = { Theo = 5 } }, A, 1, false)
		local written = SaveSchema.write(held, { stats = { Smarts = 2 } }, A, 2, false) :: any
		t.eq(written.bonds.Theo, 5)
		t.eq(written.stats.Smarts, 2)
	end)

	t.test("sections can't overwrite version or lock", function()
		local held = SaveSchema.claim(nil, A, 0)
		local written =
			SaveSchema.write(held, { version = 99, lock = { jobId = B, at = 0 } }, A, 1, false) :: any
		t.eq(written.version, SaveSchema.VERSION)
		t.eq(written.lock.jobId, A)
	end)

	t.test("leaving releases the lock so the next server can load right away", function()
		local held = SaveSchema.claim(nil, A, 100)
		local released = SaveSchema.write(held, { stats = {} }, A, 110, true) :: any
		t.eq(released.lock, nil)
		local _, why = SaveSchema.claim(released, B, 111)
		t.eq(why, "ok")
	end)

	t.test("a failed save on leaving retries a few times, autosaves don't", function()
		local total, tries = 0, 1
		while true do
			local wait = SaveSchema.retryWait(tries, true)
			if wait == nil then
				break
			end
			total += wait
			tries += 1
		end
		t.ok(tries >= 3, "more than one retry")
		t.ok(total <= 15, "fits well inside the 30 seconds a closing server gets")
		t.eq(SaveSchema.retryWait(1, false), nil)
	end)

	t.test("retrying a last save that did go through changes nothing", function()
		local sections = { stats = { Heart = 3 } }
		local first = SaveSchema.write(SaveSchema.claim(nil, A, 0), sections, A, 1, true)
		local again = SaveSchema.write(first, sections, A, 2, true) :: any
		t.eq(again.stats.Heart, 3)
		t.eq(again.lock, nil)
		-- but not once another server has picked the save up
		t.eq(SaveSchema.write(SaveSchema.claim(first, B, 3), sections, A, 4, true), nil)
	end)

	t.test("a server that lost the lock can't overwrite the new owner", function()
		local held = SaveSchema.claim(nil, A, 0)
		local stolen = SaveSchema.claim(held, B, SaveSchema.LOCK_TIMEOUT + 1)
		t.eq(SaveSchema.write(stolen, { stats = { Nerve = 1 } }, A, SaveSchema.LOCK_TIMEOUT + 2, true), nil)
	end)
end
