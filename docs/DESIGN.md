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
- Written up in `docs/STORY.md`.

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

## UI direction: Notebook Riot (Claude, 2026-12-23, Isaac can veto)

Mockup: https://claude.ai/artifact/T64xecss2rQkUz5mHDtJgu (hub HUD, dialogue, battle, kit). Tokens and helpers: `Theme.Riot`, `Theme.tilt`, `Theme.sticker` in `src/client/Theme.luau`.

- **Day is a doodled notebook.** Cream paper, 3 px ink outlines, riso pink, teal and highlighter yellow. Panels are stickers: tilted -3 to 3 degrees (neighbors never at the same angle) with a hard 4 to 7 px ink shadow. Names sit on strips of tape. The dialogue box is ruled notebook paper with a margin line.
- **Night is the same notebook under blacklight.** In the Underside the paper turns black, outlines glow (neon pink, cyan, lime), shadows become glow. Same shapes, so it reads as the same world flipped.
- **Type** (all Roblox fonts): Luckiest Guy for titles and big buttons (caps), Permanent Marker for short hand notes (places, gains, timers), Fredoka One for dialogue and menus.
- **Stillwater is flat grey** (#A9AEB8): no outline wobble, no tilt, no color. Anything of theirs (Collectors, the badge, the billboard) looks too neat on purpose.
- **Moves:** sticker pop (scale 1.3 to 1 with overshoot, 0.2 s; leaving peels off), stamp for big moments (WEAK!, RANK UP, title cards: tilted, with a white flash), page flip for day to night (the page tears on a slant and the neon page shows through, with the Afterbell's ring).
- **Layout:** calendar sticky note top left, stat stickers top right, place name bottom left, main action (NEXT, battle commands) bottom right in thumb reach. Every tap target 56 px or taller.
- **Battle on phones:** the HUD leaves a band across the middle of the screen. On short screens (phones held sideways) the enemy cards drop their stand-in shape and the camera frames the enemies in that band. `Logic/BattleFrame` holds the HUD sizes and tests every world's enemies on small phone, phone and tablet screens.
- Original look: no copied layouts, fonts or logos from any other game.

## Portraits (Isaac, 2026-12-23: "swag and style"; take 3 approved direction)

Drawn in code by `tools/portraits/make_portraits.py` (SVG, then PNG), uploaded by the Upload portraits job, ids in
`Data/PortraitIds`. The shape portraits in `Data/Portraits` are only a fallback. Rules learned the hard way:

- **Eyes are almonds, not ovals.** The heavy upper lid line sits over the top of the iris; white shows only at the
  sides. White all the way round reads googly or delirious, so only "shocked" gets it.
- **Moods change lid and brow shapes, not eye size.** Smirk = lower lids pushed up, one brow cocked, a side glance,
  one mouth corner hitched with a dimple. Never a half-closed droopy lid: that reads sleepy. Worried = brows and
  upper lids lift at the inner corners, eyes look down. Shocked = round eyes, small irises, shock lines.
- **Brows are tapered shapes**, thick at the inner end, sitting close to the eyes.
- **Swag comes from the outfit and attitude:** a signature color, one or two accessories that say who they are,
  a slight lean. Theo has loose curly locs (Isaac). Keep each design's idea when restyling.
- Blush is soft and fainter on darker skin. Ink line weight 3.6, two-tone cel shading, a jagged backdrop burst in
  the character's color.

