# Afterbell design summary

Full design doc (source of truth, edited by Isaac): https://claude.ai/artifact/K48SPbSvCf7BFbwNyHSURr
If this summary and Isaac's feedback disagree, Isaac's feedback wins.

## Pitch

Turn-based Roblox JRPG. You're a transfer student at Kessler Academy. By day: class, hangouts, recruiting classmates.
By night: the Underside, themed dungeon worlds built from students' unspoken problems. You fight with your Echo,
a spirit partner with one weird signature rule. Persona calendar + JoJo-flavored powers + Kingdom Hearts world hopping
+ PokeMMO-style shared hub.

## Locked decisions

| Topic | Decision |
| --- | --- |
| Multiplayer | Shared hub, instanced dungeons (1 to 4 players) |
| Calendar | Per player. Joining a friend's run never skips your story |
| Names | Afterbell, Echo, Underside, Kessler Academy |
| Co-op turns | Everyone picks at once, 30 second timer, timeout = guard |
| Protagonist | Player's avatar. 2 to 3 dialogue options, mostly reflective, about 1 in 4 silly |
| Platform | Mobile first |
| Classmates | Juno Vale (Mixtape, Gale), Theo Banks (Drip, Frost), Priya Nand (Overtime, Radiant) |

## Core loop

Morning (class quiz, stat) > After school (hangout, Bond) > Evening (Underside run, once per day) > wake up (loot, fatigue) > next day.
Slice = 5 days, one world, 2 classmates, about 90 minutes.

- Fatigue: +1 per floor finished, -2 each night, never above 6. At 3 or more you're Tired: your own fighter starts that night's run at 80% HP until you rest in a safe room. One night off always clears it.

## Story direction (from Isaac, 2026-12-22)

- Claude owns the story. Isaac's brief: a gang of misfit kids dealing with the Underside, which stands for the darker sides of people and of society. They fight it with their spirit and individuality (their Echoes).
- Themes: sadness, corruption, and others in that family, handled the way good all-ages stories do.
- Models: Persona's structure and tone as the baseline; JoJo (parts 4, 7, 8) for ideas and flair.
- There's an overarching RPG story that keeps the game going past each world. A short cinematic intro sets up the world and the stakes before you play.
- Written up in `docs/STORY.md` (once it exists).

## Combat

- Actions: Attack, Echo skill (SP), Guard (half damage, no knockdown, +3 SP), Item, Swap.
- Elements: Blaze, Frost, Volt, Gale, Radiant, Void (+ Physical).
- Weakness = 1.5x, knockdown, One More. All enemies down = Rush (all-out attack with pose splash).
- Optional timing tap on some skills: +20%, never required.

## Progression

Echo level (cap 30 in slice), social stats (Nerve, Heart, Style, Smarts), Bond ranks 1 to 10 (recruit at 3, slice cap 5),
gear (weapon, charm, cosmetic outfit), currency = Marks. Monetization: cosmetics only, later.

## Gear (from Isaac)

- One weapon and one charm, simple stat boosts: weapons add attack, charms add HP, SP or speed. You own one of each piece.
- From Underside drops (about 1 in 12 per won fight, a rare piece on a boss's first clear, and the Golden Mic only from The Critic), the hub gear stand (Marks), and side Bond gifts.
- Data: `src/shared/Data/Gear.luau`.
- Outfits (cosmetic only, never sold): one from each side Bond (Rosa at rank 4, the rest at their finale). Placeholder colored scarves until Isaac's art. `src/shared/Data/Outfits.luau`.

## Side Bonds (from Isaac)

- People around school and town with their own storylines who never join the night party. Mechanics inspired by Persona's social links, but the name and characters are original.
- Each has a stat they care about. Gates hold their story until that stat is high enough (Rosa: Style 1 to meet, Style 2 for rank 3).
- Each rank plays one story beat. Casual hangouts fill the gaps until the next rank. The top rank (5 in the slice) is a "best friends" finale.
- Ranks unlock perks you can feel: stat boosts, battle perks, cosmetic titles.
- You can hang out After school, or in the Evening if you skip the Underside that night. Each person is around on certain days only.
- Friendship only. No romance with anyone (kid friendly, and the students are kids).
- Data: `src/shared/Data/SideBonds.luau`. Perks are data too: a kind from `SideBonds.KINDS` plus an amount.
- The cast so far:
  - Rosa Quintero (Style), art club senior who never finishes anything.
  - Ms. Okafor (Smarts), the librarian, about to retire and worried the library gets forgotten.
  - Coach Dale (Nerve), the gym coach who yells too much.
  - Pip Alvarez (Heart), a first-year at the lost and found who feels invisible.
  - Mr. Hollis (no gate), the arcade owner whose arcade is going quiet.
  - Mrs. Lim (Nerve), the lunch lady who dreams of her own noodle stand but thinks it's too late.
  - Grandpa Joe (no gate), the crossing guard who's lonely since his grandkids moved away.
  - Dex Rivera (Smarts), a first-year who builds robots alone because he's scared people will laugh at his ideas.

## Echo design rules (from Isaac)

- Like Persona, every Echo has a root in myth, folklore or history whose story mirrors its owner. The root shapes the silhouette, an everyday object is the costume, and the names stay original.
- A classmate's Echo reflects their personality and problem, and changes form when they work through their arc.
- Don't use any figure that Persona 3, 4 or 5's main casts use.
- Only the main character can hold more than one Echo and Swap between them. Swap is free, once per turn. Each Echo has its own level.
- New Echoes are won from enemies: about a 1 in 4 chance after a win, the boss always asks on the first clear, and both crew players can get the ask.
- Classmate Echoes evolve at Bond 5 after a breakthrough scene: Mixtape into Side B (playback heals 1.5x and costs less, new skill Long Way Home), Drip into Flow (Style stacks for moving before at least one enemy, new skill Real Talk), Overtime into Day Off (guarding also heals 10%, new skill Recess). Same element and rule.
- Concept art canvas: https://claude.ai/artifact/UnzXK5o5nzb8w9itacvSLH

## Art direction (Isaac owns this)

Bold angled UI, one signature color per world. Warm pastel days, saturated surreal nights.
Echoes are glowing semi-transparent figures behind their user. Funny and heartfelt, never edgy.
