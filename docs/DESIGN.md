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
| Slice classmates | Juno Vale (Mixtape, Gale) and Theo Banks (Drip, Frost) |

## Core loop

Morning (class quiz, stat) > After school (hangout, Bond) > Evening (Underside run, once per day) > wake up (loot, fatigue) > next day.
Slice = 5 days, one world, 2 classmates, about 90 minutes.

## Combat

- Actions: Attack, Echo skill (SP), Guard (half damage, no knockdown), Item, Swap.
- Elements: Blaze, Frost, Volt, Gale, Radiant, Void (+ Physical).
- Weakness = 1.5x, knockdown, One More. All enemies down = Rush (all-out attack with pose splash).
- Optional timing tap on some skills: +20%, never required.

## Progression

Echo level (cap 30 in slice), social stats (Nerve, Heart, Style, Smarts), Bond ranks 1 to 10 (recruit at 3, slice cap 5),
gear (weapon, charm, cosmetic outfit), currency = Marks. Monetization: cosmetics only, later.

## Echo design rules (from Isaac)

- Like Persona, every Echo has a root in myth, folklore or history whose story mirrors its owner. The root shapes the silhouette, an everyday object is the costume, and the names stay original.
- A classmate's Echo reflects their personality and problem, and changes form when they work through their arc.
- Don't use any figure that Persona 3, 4 or 5's main casts use.
- Only the main character can hold more than one Echo and Swap between them. Swap is free, once per turn. Each Echo has its own level.
- New Echoes are won from enemies: about a 1 in 4 chance after a win, the boss always asks on the first clear, and both crew players can get the ask.
- Concept art canvas: https://claude.ai/artifact/UnzXK5o5nzb8w9itacvSLH

## Art direction (Isaac owns this)

Bold angled UI, one signature color per world. Warm pastel days, saturated surreal nights.
Echoes are glowing semi-transparent figures behind their user. Funny and heartfelt, never edgy.
