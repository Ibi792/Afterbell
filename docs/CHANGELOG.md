# Changelog

Newest first. Each entry says how to try it.

## 2026-12-11: Greybox hub

- The world is no longer an empty baseplate. You spawn in a school hallway with a classroom (desks, chalkboard), stairs up to a rooftop, and front doors out to a town street with an arcade, sneaker shop, skate ramp and a basketball court.
- Every area has a floating name sign, and a small tag under the date shows where you are right now.
- Juno and Theo's hangout spots are marked with little signs, ready for the hangouts item.
- It's all plain blocks built from code. When your Studio map is ready, name the model "Hub" and save it to `assets/maps/` (see README), and the blocks step aside.
- **Try it:** join the test place, walk into the classroom (door north of spawn), then west up the stairs to the rooftop, then east out the front doors to the street. The tag under the date should change in each area.

## 2026-12-10 (evening): Safer saves

- Saves now have a version number, so future changes can upgrade old saves instead of breaking them. Your old saves upgrade on their own.
- Only one server can own your save at a time. If you hop servers fast, the new one waits for the old one to finish saving first, so you never lose progress.
- The game also autosaves every 2 minutes, not just when you leave.
- One save now holds the calendar, stats, and a spot for Bonds (ready for hangouts).
- **Try it:** tap a stat a few times, then leave and rejoin right away. Stats and the day should still be there. Note: the test place only updates once the publish settings are in (see Questions in the backlog).

## 2026-12-10: Social stats

- Added the four social stats: Nerve, Heart, Style, Smarts. Each goes from rank 0 to 5 as you earn points.
- New panel on the left shows dots for rank and a bar for progress to the next rank. A pop-up shows when one ranks up.
- Stats save in the same save as the calendar. Heart rank is what boosts Bond gains later.
- Nothing gives points yet (the Morning quiz will). For now, as the game owner you can tap a stat row to add a point.
- **Try it:** join the test place on your phone, tap "Nerve" 3 times and watch it hit rank 1. Leave and rejoin, it should still be there.
- Fixed the lint error that kept CI red since kickoff, so builds publish to the test place now (if the Roblox publish settings are in).

## 2026-12-10: Project kickoff

- Set up the repo, Rojo, tests, and CI that auto-publishes the `dev` branch to the test place.
- Calendar works: Day 1 Morning through Day 5, with the Underside button showing up in the Evening.
- Combat math, Bonds, and all 6 Echoes are written and tested, just not playable yet.
- **Try it:** join the test place on your phone. Tap "Next" in the bottom right and watch the day change at the top.
