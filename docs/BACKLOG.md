# Backlog

Work top to bottom. One item per nightly session (two if both are small).
Each item says how to prove it's done. Tick the box in the same commit that finishes it.
Items tagged `[needs-isaac]` wait for Isaac. Skip them.

## Now: Isaac's playtest feedback (2026-12-22)

Top priority, in this order. See docs/FEEDBACK.md for his words.

- [x] **Previews so Claude can see the world.** `tools/preview`: Lune exports the hub and one floor of each Underside world, three.js renders them, Playwright saves overhead, outside and eye-level pictures to `tools/preview/out/`. CLAUDE.md says to check them on every map change.
- [x] **Hub ground.** The baseplate is pavement, two town roads run past the school, grass is only in bordered lawns, and rows of town buildings line the roads (`Kits.TownRoad`, `Lawn*`, `TownBuilding`, the `ground` list in Data/Decor). The old hills backdrop is gone.
- [x] **Hub spacing.** `Logic/HubSpread` scales the hub 1.4x on the ground (raw numbers now live in `Data/HubBase`): rooms are bigger, things have room between them, wall kits stay on walls, furniture keeps its size.
- [x] **Hub, next pass.** The street's sidewalks and road lines run the whole way from the front door to the park, a gate in the south fence (`exits` in HubBase) opens onto a path and a crosswalk over the town road, the lawn that sat on the road moved, a north-row building that hung off the map is gone, and invisible walls at the baseplate's edge (`TownEdge`) keep anyone from walking or jumping off the world.
- [x] **Story.** `docs/STORY.md`: Kessler, the Afterbell, Hollows and greying out, the crew, Stillwater (Ms. Hale, Augustin Pale, the Collectors), side Bonds as the town's stakes, three acts plus the ongoing loop, and the intro shot list.
- [x] **Story in the game, Act 1.** `Logic/Story` and `StoryService` play story beats once per save. Juno's "You heard it too" scene (`JunoHeardIt`) right after the Echo pick, crewmates greyed out in the hub until their Hollow falls (`BossesCleared` attribute), the Stillwater billboard over the street, grey jars in every world's corners, a Stillwater ring on the party speakers, a rare Collector enemy in each world (grey symbol, no Echo), and the Act 1 ending after The Critic (`TheBadge`).
- [x] **Cinematic intro.** About 64 seconds, skippable, before the Echo pick for new players: letterbox bars, camera glides over the hub (Juno, Theo, Priya, the arcade, the billboard), your figure walking up to school, the Afterbell at 6 PM, the title card, then drawn screens for the fall into the Underside, the Hollow and the four lights. Shots are data (`Data/Intro`, checked by `Logic/Intro`), `IntroController` plays them, `IntroGate` holds the pick and the how-to-play cards. New sounds: school bell, the Afterbell, the drop, the Echo burst. `node tools/preview/render.js intro` renders every camera shot.
- [x] **UI style direction.** Notebook Riot: day is a doodled notebook (cream paper, ink outlines, riso pink, teal, highlighter, tilted stickers with hard shadows), night is the same notebook under blacklight (black paper, neon lines). Mockup: https://claude.ai/artifact/T64xecss2rQkUz5mHDtJgu. Written into DESIGN.md and `Theme.Riot` (plus `Theme.tilt` and `Theme.sticker` helpers).
- [ ] **UI style pass (v2).** Restyle every HUD in Notebook Riot v2 (mockup: https://claude.ai/artifact/T64xecss2rQkUz5mHDtJgu). Steps:
  - [x] Portraits (`Data/Portraits`, `Logic/Portrait`, `PortraitView`) and moods on dialogue nodes. Dialogue restyled.
  - [x] Battle: YOUR MOVE banner, turn order strip (`BattleResolver.previewOrder`), HP and SP numbers, fanned commands, WEAK! stamp, world colors.
  - [x] RUSH! splash with crew cut-ins, and the Victory screen.
  - [x] Portraits, take 2: line art, cel shading, swag outfits (`tools/portraits/make_portraits.py`), uploaded as images by the Upload portraits job (`Data/PortraitIds`), frame portraits as the fallback.
  - [x] Portraits for side Bond people (Rosa, Ms. Okafor, Coach Dale, Pip, Mr. Hollis, Mrs. Lim, Grandpa Joe, Dex) in the same style.
  - [x] Calendar, stats and NEXT (hub HUD). `Calendar.weekday`, `Calendar.nextLabel`.
  - [x] Echo pick and Morning quiz.
  - [x] Underside HUD, Bond panel, Echo Book, Gear screen.
  - [x] Snack machine and gear stand, settings panel, crew list, how-to-play cards, zone tag.
  - [ ] Isaac may get the portraits redrawn by an artist later: the game swaps images by character and mood (`Data/PortraitIds`), so new art drops straight in.
- [x] **Battle presentation.** Enemy models built from parts per enemy, attack and hit animations, damage numbers, a camera that moves, effects per element, a big Rush splash. (First pass: a 3D stage per world (`Data/BattleStages`), every enemy built from parts (`Data/EnemyLooks`), `Logic/BattleStage` for spots and camera shots, `src/client/BattleView` acts out the events. Preview with `render.js battle`.)
- [x] **Battle presentation, pass 2.** Each element its own effect shape (flames, ice shards, sparks, wind swirl, light rays, a void hole), enemies wind up before their attacks, little idle moves per enemy (the Jukebox's record spins, the curtain trembles, the disco ball turns), the Echo appearing behind its user on a skill, and a check on a real phone that the HUD doesn't hide the enemies. (Done: `Logic/ElementFx` (effect shapes and the Echo figure), `Logic/EnemyIdle` + `Data/EnemyIdles` (every enemy has idle moves), a 0.15 s wind-up in `BattleView`. The phone check is `Logic/BattleFrame`: it projects the camera onto small phone, phone and tablet screens and tests that every enemy shows between the HUD boxes. Phones held sideways get compact enemy cards and their own camera. Previews: `render.js battle` (phone shots with the HUD boxes drawn on) and `render.js fx`. The stage's disco ball is a plain ball, so spinning it wouldn't show; left as is.)
- [ ] `[needs-isaac]` **Battle phone check on a real phone.** The math says the enemies show on a phone now. If something still hides them on yours, send a screenshot of a fight.
- [x] **Underside looks, first pass.** Checkered floors, glowing trim on every wall, corner pillars with glowing caps (`UndersideBuilder`, `Palette.trim`), and a night mood per world (`Data/Mood.underside`, `MoodController`, `UndersideWorld` attribute): dark, foggy, glowing.
- [x] **Underside centerpieces.** Every room kind has a centerpiece (`centers` in Data/UndersideDecor, `UndersideDecor.centers`): a landing circle where you arrive, a battle centerpiece per world (light-up dance floor, giant answer bubble with pencils, round stage with footlights), a pedestal the gift sits on, a lounge round the bench, a column of light with floating steps at the stairs, and a boss stage per world. Solid bits stay out of the lanes between doors (tested). Preview with `render.js centers`.
- [x] **Underside room shapes.** Floors are still all squares. Vary the shapes (cut corners, an L, a narrow hall, a big double room) without breaking FloorGen's grid or the door and lane checks. (Done: `Logic/RoomShapes` gives each room `square`, `cut`, `hall` or `notch` (an L) plus sometimes one double room (`open`: two linked battle rooms with no wall between). Shapes are filler inside the room's own cell, so the grid and doors don't change, and they roll on their own rng so old seeds keep their layout. Tests check the middle box and every door lane stay open. UndersideDecor drops kits that would poke into filler; enemies roam the open middle (`RoomShapes.roam`).)

## Now: Act 2, The Quiet Town (from docs/STORY.md)

The playtest list is done, so the story moves on. In this order.

- [x] **Act 1 scenes between worlds.** `AfterJukebox` (Juno, the grey jars and the suit in the doorway, Grandpa Joe going grey) after world 1, `HalesMemo` (Priya, Ms. Hale's Focus Plan sponsored by Stillwater) after world 2. New `skipIf` on story beats so saves past the Act 1 ending never get them out of order.
- [x] **Townspeople grey out.** The story's first grey townspeople: tint Grandpa Joe and Pip grey in the hub (same `Story.drain` as the crew) once `storyJukebox` is seen, until they come back (see the question below). Done when: Lune tests cover who is grey when, and the preview shows them grey. (Done: `Story.TOWNSFOLK` and `Story.townGreyedOut`. StoryService mirrors the beats that happened to the `StorySeen` attribute and NpcController tints side Bond figures from it plus `Bond_<id>`. They come back at side Bond rank 3 for now, the proposal in the question below; change `backAt` in Logic/Story if Isaac wants something else. Preview: `render.js town`.)
- [x] **Act 2 opener.** A story beat the day after `storyBadge`: Stillwater's sign goes up on Mr. Hollis's block, the arcade goes dark, Hollis greys out, and the Afterbell rings for a grown-up for the first time. Done when: the scene plays once and sets its flag, with tests. (Done: `ArcadeGoesDark`, a new `nextDay` kind of beat (`Story.stamp` keeps the day each beat happened in the new "story" save section). Decor placements can carry `showAfter` / `darkAfter` and Ambience `quietAfter`; `StoryHubController` applies them per player. Hollis is in `Story.TOWNSFOLK` with `backWorld = 4`. Preview: `render.js act2`.)
- [ ] **World 4: The Dark Arcade** (Mr. Hollis). Built like worlds 2 and 3. Steps, in order:
  - [x] Playable world: `Data/Worlds` entry (a `town` world, built from Hollis, so it never greys out the crew), Game Over Screen, Claw Grabber, Token Gobbler, Old High Score, Button Masher and the boss Closing Time (levels 16 to 20) plus a Collector, looks and idle moves for all of them, `FloorPieces.World4`, palette 4, night mood, UI colors, a battle stage (dead cabinets, pixel carpet), Underside decor (cabinets, tickets, plushies, INSERT COIN signs, a pixel carpet centerpiece, the LAST CREDIT boss stage) and a rare piece (First Token). The world picker goes two by two once 4 worlds are open. Beating Closing Time brings Mr. Hollis's color back.
  - [x] **The arcade lights back up.** After Closing Time falls, the hub arcade turns back on for that player (the ARCADE sign and bulbs, the window, the bleeps; the SOLD banner comes down), and a short scene with Mr. Hollis plays back in the hub. Needs a way to undo `darkAfter` / `showAfter` / `quietAfter` by a cleared world (for example `lightWorld = 4` on the placement, checked in `Story.hubLook`). (Done: `lightWorld` on decor placements and ambience spots, `Story.hubLook` and `Story.quiet` take the cleared worlds, the client listens to `BossesCleared`. New beat `storyArcadeBack` plays `ArcadeLightsUp` back in the hub after world 4. Preview: `render.js act2` now also saves `act2-back`.)
  - [ ] `[needs-isaac]` **World 4 Echoes.** Waiting on the pitch below. When building: add `["4"] = true` to `OwnedEchoes.LATE_BOSS_ECHOES` so saves that beat Closing Time before its Echo existed still get the sure ask.
- [x] **The library goes on the list.** A story beat the day after the arcade lights back up: Ms. Hale's Focus Plan closes the library early, a Stillwater sign stands by Ms. Okafor's book cart, she greys out, and she hears the Afterbell for the first time since she was a kid (sets up the "grown-up who heard it as a kid" crewmate from STORY.md). (Done: `storyLibrary` beat, `LibraryOnTheList` scene with Priya, `Kits.LibraryClosing` (`showAfter = "storyLibrary"`, `lightWorld = 5`), Okafor in `Story.TOWNSFOLK` with `backWorld = 5`. Preview: `render.js act2` saves `act2-library`.)
- [ ] **World 5: The Library Archive** (Ms. Okafor). Built like world 4. Steps, in order:
  - [x] Playable world: `Data/Worlds` entry (a `town` world from Okafor), Shushing Lamp, Due Date Stamp, Dust Jacket, Card Catalog, Sorting Cart and the boss The Big Hush (levels 21 to 25) plus a Collector, looks and idle moves for all of them, `FloorPieces.World5`, palette 5, night mood, UI colors, a battle stage (tall shelves half boxed up, QUIET PLEASE, falling dust), Underside decor (half empty shelves, ARCHIVE boxes, green lamps, book piles, SHHH signs, a story rug centerpiece, THE END boss stage) and a rare piece (Brass Bookend). Beating The Big Hush brings Ms. Okafor's color back and takes the closing sign down (`lightWorld = 5`, already on the sign).
  - [x] **The library reopens.** New beat `storyLibraryBack` plays `LibraryReopens` back in the hub after world 5: the book cart is full again, Ms. Okafor tells Ms. Hale the library stays open, and she stops pretending she never heard the Afterbell (sets her up as the grown-up crewmate from STORY.md).
  - [ ] `[needs-isaac]` **World 5 Echoes.** Waiting on the pitch below. When building: add `["5"] = true` to `OwnedEchoes.LATE_BOSS_ECHOES` like world 4.
- [x] **What comes after the library.** STORY.md's Act 2 list ends with the lake, then Ms. Hale's own Hollow. Next session: write the next story beat (the day after `storyLibraryBack`) and pitch world 6 under Questions before building it. (Done: `storyLake` beat, `LakeGoesStill` scene with Juno, Mrs. Lim and Ms. Okafor. Stillwater buys the pier and cancels Lakeday, Mrs. Lim's first noodle stand goes with it, she greys out (`Story.TOWNSFOLK`, `backWorld = 6`), and Ms. Okafor tells the crew about the glass-flat lake she saw as a kid. `Kits.LakedayCancelled` by the lunch counter (`showAfter = "storyLake"`, `lightWorld = 6`). Preview: `render.js act2` saves `act2-lake`. World 6 pitch is under Questions.)
- [ ] **World 6: The Still Lake** (Mrs. Lim). Built like world 5, from the pitch under Questions. If Isaac left notes on the pitch, follow them; if not, build it as pitched. Steps, in order:
  - [x] Playable world: `Data/Worlds` entry (a `town` world from Lim), the five enemies and the boss (levels 26 to 30) plus a Collector, looks and idle moves, `FloorPieces.World6`, palette 6, night mood, UI colors, a battle stage, Underside decor, a centerpiece, the boss stage and a rare piece. Beating the boss brings Mrs. Lim's color back and takes the Lakeday sign down (`lightWorld = 6`, already on the sign). (Done: Flat Ripple, Unlit Lantern, Pier Post, Deflated Floatie, Cold Noodle Knot and the boss Last Lakeday plus a Collector, a glassy lake battle stage with a pier, lantern strings and a dark Ferris wheel, Underside decor (fair stalls, lantern posts, mooring posts, floatie piles, NO SWIMMING signs, Lakeday posters, lantern strings), the `GlassPond` centerpiece, the `WheelStage` boss stage (CLOSED FOR CALM) and a rare charm, Grandma's Ladle. Built as pitched since there were no notes on it.)
  - [x] **Lakeday is back on.** New beat `storyLakeBack` back in the hub after world 6: the pier is the town's again, Mrs. Lim opens her stand for real, and Ms. Okafor asks to come along next time (sets her up to join the crew). (Done: `LakedayIsBack` scene with Juno, Mrs. Lim and Ms. Okafor. Whether she actually joins now or in Act 3 is still the open question on the world 6 pitch.)
  - [ ] `[needs-isaac]` **World 6 Echoes.** Waiting on the pitch below. When building: add `["6"] = true` to `OwnedEchoes.LATE_BOSS_ECHOES`.
- [x] **Ms. Hale's own Hollow.** The Act 2 twist from STORY.md. After the lake: write the beat where the crew finds out why Ms. Hale believes feelings get in the way, and pitch world 7 under Questions before building it. (Done: `storyHale` beat the day after `storyLakeBack`, `HalesHollow` scene with Ms. Okafor, Priya, Rosa and Ms. Hale. She used to be the art teacher who started the art club; her old sketchbook ends on a quiet boy, "A.P.", she never made time for (first hint of Augustin Pale). Then the Afterbell rings and she greys out. New `Data/StoryCast` lets people with no Bond talk in scenes (name stamp, portrait); Ms. Hale has a drawn frame portrait in `Data/Portraits`. World 7 pitch is under Questions.)
- [ ] **World 7: The Blank Canvas** (Ms. Hale). Built like world 6, from the pitch under Questions. If Isaac left notes on the pitch, follow them; if not, build it as pitched. Steps, in order:
  - [x] Playable world: `Data/Worlds` entry (a `town` world from Hale, so it never greys out the crew), the five enemies and the boss (levels 31 to 35) plus a Collector, looks and idle moves, `FloorPieces.World7`, palette 7, night mood, UI colors, a battle stage, Underside decor, a centerpiece, the boss stage and a rare piece. (Done: Grey Roller, Permission Slip, Sticky Note Swarm, Dried Brush, Empty Frame and the boss Office Hours plus a Collector, a battle stage (a half painted-over mural with an APPROVED stamp, rows of desks, grey easels, filing cabinets, teal splashes on the floor), Underside decor (grey easels, filing cabinets stuffed with rolled paintings, desks, paint cans, FOCUS PLAN notices, painted-over paintings, TO DO walls), the `DropCloth` centerpiece, the `DeskStage` boss stage (OFFICE HOURS) and a rare charm, the Art Club Pin. Town worlds may now come from `Data/StoryCast` too, since Ms. Hale has no side Bond. Built as pitched since there were no notes on it.)
  - [x] **Ms. Hale comes back.** A beat back in the hub after world 7 (`after = "boss", world = 7`): she has her color back, gives Rosa back the art club, and says who A.P. is (sets up Act 3 and Augustin Pale). (Done: `storyHaleBack` plays `HaleComesBack` with Ms. Hale, Rosa, Ms. Okafor and Priya. A.P. is Augustin Pale, the quiet kid who drew silent cities, Stillwater's founder and the "someone she trusts".)
  - [x] Ms. Hale's uploaded art portrait (`hale` in `tools/portraits/make_portraits.py`, PNGs in `assets/portraits/Hale_*`). The Upload portraits job picks them up on push; the frame portrait shows until Roblox approves them.
- [x] **Act 3 opener.** STORY.md's Act 3: Pale opens the Underside wide to bottle the whole town in one night. Next: write the beat the day after `storyHaleBack` (how the crew learns Pale's plan, who joins for the finale) and pitch Act 3's shape and Pale's world under Questions before building. (Done: `storyPale` beat the day after `storyHaleBack`, `OneQuietNight` scene with Juno, Priya, Theo, Ms. Okafor and Ms. Hale. Stillwater announces One Quiet Night (the whole town at the lake on Saturday, free Calm), Priya works out that every grey jar was a test run and Pale means to open the whole Underside at once, Ms. Okafor says she saw a silent city under the lake and is coming on the big night, Ms. Hale reads out Pale's message and keeps the school open and loud, and Juno says to bring everyone the crew helped. `Kits.OneQuietNight` banner under the billboard (`showAfter = "storyPale"`). Preview: `render.js act2` saves `act3-banner`. Act 3 pitch is under Questions.)
  - [ ] `[needs-isaac]` **World 7 Echoes.** Pitch them once Isaac answers the world 4 to 6 Echo pitches (so the style matches). When building: add `["7"] = true` to `OwnedEchoes.LATE_BOSS_ECHOES`.
- [x] **Rallying the town.** The first piece of the Act 3 pitch under Questions (build as pitched if there are no notes on it). One short scene per side Bond friend at rank 3 or higher, after `storyPale`, where they agree to show up on Saturday. Done when: a new `Story` helper says who's rallied from the Bond ranks, with tests, and the hub shows a small sign at each rallied person's spot. (Done: a `rally` kind of beat in `Story.BEATS`, one per side Bond friend (`RallyRosa` and so on). `Story.canRally`, `Story.rallyReady` (the day after `storyPale`, one rally scene a day) and `Story.rallied` (who said yes). StoryService passes `SideBondService.ranks`. NpcController stands a "SAT: I'M IN!" sign next to each rallied friend's figure, so it follows them to their spot for the day. Friends below rank 3 don't get a "scared" scene yet; they just wait.)
- [x] **Saturday night.** Step 2 of the Act 3 pitch under Questions. Waits on Isaac's call (c) there (a fixed day or an "I'm ready" button); build it as "I'm ready" if there's no answer. A special Evening at the lake: the town with Calm cans, Pale on the big screen, the Afterbell rings for everyone, the crowd starts to grey, and each rallied friend (`Story.rallied`) shouts one line that keeps a piece of the crowd in color. Done when: the Evening plays once from the button, with tests for who shouts. (Done: built as "I'm ready" since call (c) had no answer. A `ready` kind of beat, `storySaturday`, never plays by itself. `Story.saturdayOpen` shows a yellow I'M READY sticker above SKIP TONIGHT in any Evening from the day after `storyPale` (with how many friends are coming); the `StartSaturday` remote checks it again and plays `SaturdayNight`, then the Evening ends. Dialogue nodes can now carry `ifFlag` / `ifNotFlag` and get skipped, so the scene has one shout node per side Bond friend, gated by `Story.shoutFlags` (set by the server from `Story.rallied`), and one of three crowd endings by `Story.crowdFlags` (0 to 2 friends, 3 to 5, 6+). It plays where you stand; there's no lake set in the hub yet.)
- [ ] **World 8: The Silent City** (Pale). Step 3 of the Act 3 pitch under Questions, built like world 7 as pitched if there are no notes. Opens once `storySaturday` is seen. Steps, in order:
  - [x] Playable world: `Data/Worlds` entry (a `town` world from a new `Pale` in `Data/StoryCast`), Mute Button, Grey Can, Doorless House, Pencil Line, Elevator Music and the boss The Quiet Architect (levels 36 to 40) plus two Collectors, looks and idle moves, floor pieces, palette, mood, UI colors, battle stage, decor, centerpiece, boss stage, rare piece. A lit window per rallied friend (`Story.rallied`) somewhere in the city. (Done: Worlds can now carry `needs` (a story beat), so world 8 opens only once Office Hours is beaten and `storySaturday` is seen (`Underside.openWorlds` takes a `seen`; LevelService recounts `WorldsOpen` when `StorySeen` changes). "Two Collectors" is one `CollectorW8` with `pair = true`: when it rolls, a second one takes the next slot (`Encounters.roll`). Lit windows: `windows = true` on the world, `UndersideDecor.windows` stands a little `LitWindow` house per rallied friend in the start room of every floor, glowing in that friend's Bond color. Decor: `RowHouse`, `CalmMachine`, `DarkLamp`, `DraftingTable`, `BlueprintSheet`, `QuietSign`, `CityPoster`, the `EmptyCrossing` centerpiece, the `PlanStage` boss stage (THE QUIET PLAN). Rare charm: Pale's Compass. Built as pitched since there were no notes. Preview: `render.js underside` and `battle` (world 8 shows all 8 windows).)
  - [x] Boss phase 2 and the ending: the Architect erases the crew's color and each rallied friend's line puts it back, then Pale at his desk and Ms. Hale's message. Needs Isaac's call (a) on Ms. Okafor (party member or helper) before the party part; build her as a story-only helper if there's no answer. (Done: BattleResolver rule 13. `erase = true` on QuietArchitect: the first round it starts at half HP or lower, the party is erased (hits `ERASE_SOFT` as hard). One voice a round (`state.voices`, from `Story.finaleVoices` + `Data/FinaleVoices`, one line per rallied friend) brings one ally's color back, leftover voices heal, and after `ERASE_ROUNDS` everyone recolors alone. Ms. Okafor is a story-only helper (`helper = "Okafor"` on world 8, `Underside.HELPER_HP/SP` on top of the breather). Finale beat `storyFinale` plays `TheQuietDesk` back in the hub after world 8. The One Quiet Night banner has `lightWorld = 8`. No answer on call (a), so she's story-only.)
  - [ ] The lake in the hub glows grey after `storySaturday` until world 8 falls (`showAfter` / `lightWorld = 8` like the other signs). There's no lake in the hub yet, so this needs a small lake kit first (by the park?) and a preview check.
  - [ ] **After the finale.** The Stillwater billboard goes blank once world 8 falls (`lightWorld = 8`, or a swap to a blank kit), Pale's lit windows stay lit, and the after-story loop from STORY.md (the Afterbell still rings for new townspeople). Pitch the after-story shape under Questions before building it.


## Done

- [x] Repo scaffold, Rojo project, CI, auto-publish to test place
- [x] Pure logic: Calendar, CombatMath, Bonds, Elements, with Lune tests
- [x] Echo and classmate data (Reverb, Bookmark, Vandal, Tardy, Mixtape, Drip, Juno, Theo)
- [x] CalendarService + mobile calendar HUD with a big "Next" button

## Slice: day phase

- [x] **Social stats.** `Logic/Stats.luau` with Nerve, Heart, Style, Smarts (0 to 5 each, gain points to rank up). Saved with the calendar. Done when: Lune tests cover gains and caps, stats show in a small HUD panel.
- [x] **Save schema v1.** Move SaveService to `UpdateAsync` with a schema version and session lock. Done when: one save blob holds calendar + stats + bonds, and a version field allows future migrations.
- [x] **Greybox hub.** `WorldBuilder` server module that builds a simple classroom, hallway, rooftop, and one town street out of parts, with labeled zones. Replaced later by Isaac's Studio maps. Done when: you can walk between all 4 areas on the test place.
- [x] **Dialogue system.** Data-driven dialogue in `Data/Dialogue/*.luau`: lines, 2 to 3 options, flags, Bond and stat effects. Mobile UI with big option buttons at the bottom. About 1 in 4 options is silly. Done when: a test conversation with Juno plays start to end, and Lune tests validate every dialogue file links to real nodes.
- [x] **Morning class quiz.** 3 quick multiple-choice questions when Morning starts. Each right answer gives a stat point. Done when: quiz appears each Morning and awards points. Call `StatsService.gain`, then remove the dev stat taps in `StatsService`/`StatsHud`.
- [x] **After-school hangouts.** Juno and Theo NPCs stand at one of their hangout spots. Talking to them in After school uses the block, plays a dialogue, and adds Bond points (Heart bonus applies). Done when: Bond rank rises and is saved. Already in place: `BondsService.gain` (saves, applies Heart), `DialogueService.begin(player, id)`, and `NpcService` which builds placeholder NPCs with a Talk prompt (Juno is on the rooftop any time of day as a dialogue test; make her follow the calendar and add Theo). Spot markers are in `Workspace.Hub.Spots`, and the server sets each player's `Zone` attribute. Needs real hangout dialogue files for Juno and Theo.
- [x] **Bond panel.** Show Bond rank with Juno and Theo somewhere on the HUD (`Bond_<id>` player attributes already hold the points). Small.
- [x] **Recruit moment.** At Bond 3, a short scene where their Echo wakes up; they join the night party. Done when: the party list shows them.
- [x] **More hangout scenes.** Juno and Theo have 2 scenes each, then the last one repeats. Write 2 to 3 more each in `Data/Dialogue/` and add them to `Data/Hangouts.luau` (tests check Bond gains and links). Recruits happen after hangout 2 now, so scene 3 onward can be "after joining" scenes.
- [x] **Pick your Echo on day 1.** Before the first Morning quiz, show the 4 player Echoes (Reverb, Bookmark, Vandal, Tardy) with their rule text and let the player pick one. Saved, and set as the `Echo` player attribute (CombatService already reads it, Reverb is the placeholder). Done when: a new save gets the pick screen once, and the pick shows up in battle.

## Slice: night phase

- [x] **Enemy data.** `Data/Enemies.luau` with 5 enemy types for world 1 (stats, affinities, 2 skills each). Done when: data tests validate them.
- [x] **CombatService core.** Server state machine: start battle, collect actions with the 30 second timer (timeout = guard), resolve by speed, apply CombatMath, knockdowns, One More, win/lose. Done when: Lune tests simulate a full fight using pure resolver logic in `Logic/BattleResolver.luau`.
- [x] **Battle UI.** Mobile-first: action buttons in thumb reach, enemy targets tappable, HP/SP bars, damage numbers, WEAK popup. Done when: a solo fight against 2 enemies is playable on the test place.
- [x] **Items.** Juice Box, Trail Mix and Fizzy Pop in `Data/Items.luau`, a saved bag with a starter kit, and an Item button in battle.
- [x] **Swap.** Isaac: like Persona, only the main character can hold more than one Echo and switch between them in a fight (classmates keep their one Echo). New Echoes are won from enemies: sometimes after a fight, a defeated enemy's Echo asks to join you. Swap is free, once per turn, then you still act. Steps, in order:
  - [x] The 6 joinable Echoes in `Data/Echoes.luau` (`joinsFrom` = the enemy id; kept off the day 1 pick screen).
  - [x] `Logic/OwnedEchoes.luau` (owned list, active Echo, per-Echo level and XP, active gets full XP and the rest get `BENCH_SHARE` = half, joins at its enemy's level, old-save carry-over) and `Logic/EchoJoin.luau` (1 in 4 roll, boss always asks on first clear, skips owned ones), with tests.
  - [x] Save it: an `echoes` section in SaveSchema cleaned by `OwnedEchoes.fromSave` (starter = the `echo` pick, old `level` section carries over). LevelService gives XP through `OwnedEchoes.addXp`, and the stats panel shows the active Echo's level. Track first boss clear per world for `EchoJoin.roll`.
  - [x] Join prompt on the Victory screen ("Fanfare wants to join you!" Yes / Not now). Each crew player rolls on their own. `LevelService.award` already returns `firstBossClear` and `LevelService.owned` has the collection; add a `LevelService.addEcho` that calls `OwnedEchoes.add`.
  - [x] Swap in battle: actions move to a 2 x 3 grid, Swap opens a picker of owned Echoes (free, once per turn, then you still act). CombatService uses the active Echo instead of the `Echo` attribute.
  - [x] Echo Book screen: found Echoes, "???" hints for the rest.
  - [x] Rules for the 6 won Echoes, one per item, like the starter rules. Each can get an effect skill (power 0) once its rule works.
    - [x] Fanfare: partyHype
    - [x] Laurel: standFirm
    - [x] Shuffle: passTheBaton
    - [x] Wisp: fadeOut
    - [x] Refill: spRefill
    - [x] Singalong: chorus
- [x] **Rush.** When `canRush`, offer the all-out attack with a pose splash and comic sound-effect text. Done when: it triggers in play.
- [x] **Echo rules, one per item:**
  - [x] Tardy: delayTurn
  - [x] Vandal: punishActed
  - [x] Drip: styleStacks
  - [x] Reverb: repeatLastSkill
  - [x] Bookmark: hpRewind
  - [x] Mixtape: reverseLastEnemySkill
- [x] **Floor generator.** `Logic/FloorGen.luau` shuffles room pieces into a connected floor from a seed. Done when: tests prove every room is reachable for 100 seeds.
- [x] **World 1: 3 floors + boss.** Greybox rooms, visible enemies (first hit = free turn, caught from behind = enemy free turn), a safe room per floor, boss at the top. Done when: a full run is playable.
- [x] **Entering the Underside.** Remove the hallway practice dummy (in `CombatService`) once this is in. "Into the Underside" button in Evening teleports to world 1; fatigue builds per floor; leaving returns to hub and advances to next day. Done when: the full day/night loop works.

## Slice: multiplayer

- [x] **Parties.** Form a party of 2 in the hub (invite by tapping a player). Done when: two test accounts can party up.
- [x] **Co-op runs.** Party enters the Underside together; both pick actions under the timer. Story credit only to the host. Done when: a 2-player fight resolves correctly.

## Slice: progression

- [x] **Echo levels.** `Logic/Levels.luau`: XP from won fights (enemy `xp` in `Data/Enemies`), level curve, cap 30, saved as its own section. Players fight at their level, classmates at the host's. Victory screen shows XP and level-ups, stats panel shows level and an XP bar.
- [x] **Timing tap.** The design's optional timing tap: some skills show a quick tap ring, hitting it gives +20% damage, missing it is never worse than not trying. The server decides the window and checks the tap time loosely (phones lag), so it can't be farmed. Done when: Lune tests cover the bonus math, and it shows up on at least one skill per player Echo.
- [x] **End of the slice.** Isaac: keep going in world 1. Days keep counting past 5 and the Underside stays open every Evening until world 2 exists.

## Slice: items and Marks

- [x] **Marks and drops.** `Logic/Wallet` (saved Marks) and `Logic/Loot` (Marks from every beaten enemy, a 1 in 5 snack drop each, bosses always). Shown on the Victory screen and the stats panel.
- [x] **Snack machine.** A machine in the hub hallway that sells Juice Box, Fizzy Pop and Trail Mix for Marks (`Data/Shop` prices, `Logic/Shop`). Done when: you can tap it, buy a snack, and see it in your battle bag.

## Slice: side Bonds

Isaac: people with their own storylines outside the party, a stat they care about, and perks as you rank up. Friendship only (no romance). Hang out After school or in an Evening you skip the Underside.

- [x] **System + Rosa.** `Logic/SideBonds` (schedules, stat gates, one story beat per rank, casual hangouts, finale at rank 5, perks), `SideBondService`, Rosa's 11 scenes, Art corner spot, Bond panel rows and perk toasts. Rosa's perks: Fresh Eyes (+1 Style per Style gain), Color Theory (skills cost 1 less SP), Rosa's Muse title, Masterpiece (Rush +25%).
- [x] **Perks as data.** Each perk is a kind (`SideBonds.KINDS`) plus an amount, so new characters mostly need data and scenes.
- [x] **Ms. Okafor, librarian** (Smarts gate, Book cart in the hallway). Perks: +1 Smarts per Smarts gain, quiz hint, 15% more XP, Library Legend title.
- [x] **Coach Dale, gym coach** (Nerve gate, Bleachers on the street). Perks: +1 Nerve per Nerve gain, +20 max HP in fights, every other Underside floor is free of fatigue, Team Captain title.
- [x] **Pip, lost and found kid** (Heart gate, Lost and found in the hallway). Perks: +1 Heart per Heart gain, +10% snack drop chance, 20% off snacks, Pip's Hero title.
- [x] **Mr. Hollis, arcade owner** (no gate, Arcade counter on the street, there every day). Perks: 20% more Marks, timing taps do 10% more, +2 speed in fights, Arcade Legend title.
- [x] **Mrs. Lim, lunch lady** (Nerve gate, Lunch counter in the hallway, off every third day). Perks: +1 Nerve per Nerve gain, snacks restore 25% more in fights, a free Juice Box every morning, Lunch Legend title. Gift: Big Ladle. Outfit: Checkered Scarf.
- [x] **Grandpa Joe, crossing guard** (no gate, Crosswalk on the street, off every fourth day). Perks: 15% more Marks, enemy cards show their weaknesses, +15 max HP in fights, Crosswalk Hero title. Gift: Stop Sign. Outfit: Safety Orange Scarf.
- [x] **Dex Rivera, robot builder** (Smarts gate, Robot table in the classroom, off every second day of three). Perks: +1 Smarts per Smarts gain, Robot Buddy (8 extra damage after each real turn), 10% more XP, Bot Boss title. Gift: Circuit Band. Outfit: Circuit Scarf.
- [x] More side Bonds? Isaac: good with the 8 we have for now.

## Slice: gear

Isaac: one weapon and one charm, simple stat boosts (weapon = attack, charms = HP, SP or speed). From Underside drops, a hub gear stand for Marks, and side Bond gifts. You own one of each piece. Outfits wait for Isaac's art.

- [x] **Gear data + logic + save.** `Data/Gear` (8 pieces, prices, `rare` for boss and gift only), `Logic/Gear` (owned, slots, equip, totals), `GearService` saving the `gear` section.
- [x] **Gear in fights + equip screen.** CombatService adds `GearService.totals` to the player's fighter. A Gear button on the HUD opens a screen with the two slots and your owned pieces (tap to equip, tap again to take off). Done when: equipping the Foam Bat raises your attack in battle.
- [x] **Gear drops.** `Logic/Loot` gives a 1 in 12 chance of a non-rare piece you don't own per won fight, and the world boss gives a rare piece on its first clear. Shown on the Victory screen. Done when: Lune tests cover the rolls and a drop lands in your gear.
- [x] **Gear stand.** A stand next to the snack machine sells pieces with a `price`. Owned pieces show OWNED. Done when: you can buy the Foam Bat and equip it.
- [x] **Side Bond gifts.** A `gifts` map on each side Bond (rank to gear piece), since every rank already has a perk. Rosa gives Rosa's Brush and Coach Dale gives Coach's Whistle at rank 3, with a toast. Saves already past rank 3 get theirs on join.
- [x] More gifts. Isaac: yes for all three, and the rank 3 scenes hand them over. Okafor: Library Card (+10 SP), Pip: Lucky Key (+25 HP, +4 SP), Hollis: Joystick (+4 attack, +2 speed).

## Slice: polish

- [x] **Settings + how to play.** A Settings button (Music and Sound effects volume, 0 to 10, saved) and 5 how-to-play cards that show once on a brand new save, with a replay button in Settings. `Logic/Settings`, `Data/Tutorial`, `SettingsService` makes `Music` and `Effects` SoundGroups.

## Slice: Echo evolutions

Isaac: at Bond 5 (the slice's top rank), after a breakthrough scene. Same element and rule, with an upgrade and one new skill.

- [x] **Side B and Flow.** `Logic/Evolution`, `SideB` and `Flow` in `Data/Echoes`, breakthrough scenes for Juno and Theo, `playbackBoost` and `styleEasy` in BattleResolver, the party panel shows the new names.
- [x] **Day Off.** Priya's Overtime evolves at Bond 5: guarding also heals 10% of her max HP, new skill Recess hits everyone.

## Slice: third classmate

- [x] **Priya Nand.** Class president who thinks she has to be the best at everything. Echo Overtime (Radiant, root Atlas): guarding builds Rest stacks, and her next skill hits 50% harder per stack. Intro, 5 hangouts, recruit scene, new Council table and Notice board spots.

## Slice: world 2, The Endless Exam

Isaac: built from Priya's problem. A school where the test never ends and the clocks only go forward. Chalkboard green and gold-star yellow. Opens after beating the world 1 boss; then the Evening button lets you pick a world. Priya can't be recruited until the world 1 boss is beaten either.

- [x] **Enemies.** Pop Quiz, Red Pen, Late Bell, Overdue Book, Grade Curve, and the boss The Final Exam in `Data/Enemies` (world 2, levels 6 to 10).
- [x] **Priya is busy until the world 1 boss.** Isaac: like a Persona link, no Bond at all until then. `unlockAfterBoss` on classmates, `Party.unlocked`, and her "swamped" talk (`busy` in Data/Hangouts) is all that plays, with no points and no time used.
- [x] **World pick.** `Data/Worlds` (names are placeholders), `Underside.openWorlds`, the server checks the pick, and "Into the Underside" shows a world picker once world 2 is open. World 2 uses world 1's room pieces until the greybox step.
- [x] World names. Isaac: keep "The After-Party" (world 1) and "The Endless Exam" (world 2).
- [x] **World 2 greybox.** `FloorPieces.World2` (Desk Rows, Locker Maze, Exam Hall and friends) and per-world colors in `UndersideBuilder.Palettes` (chalkboard green and gold for world 2).
- [x] **World 2 Echoes.** Isaac approved the pitch. Eureka (Pop Quiz), Second Draft (Red Pen), Snooze (Late Bell), Shush (Overdue Book), Upswing (Grade Curve) and Summit (The Final Exam), each with a working rule.

## Slice: wardrobe

Isaac: cosmetic outfits unlocked by side Bonds, simple color swaps until his art is ready. Cosmetic only, never sold.

- [x] **Outfits.** `Data/Outfits` (a placeholder scarf piece in a color per outfit), `Logic/Wardrobe` (what's unlocked, what's worn, saved), `OutfitService` puts the piece on your avatar for everyone to see, and an Outfits section in the Gear screen. Rosa's unlocks at rank 4, everyone else's at their finale (rank 5). Done when: ranking up unlocks an outfit and wearing it shows on your avatar.

## Slice: world 3, The Big Stage

Isaac: built from Theo's problem. A theater where the show never ends and the crowd never stops judging. Velvet red and spotlight white. Opens after The Final Exam.

- [x] **Enemies, world entry, rooms and colors.** Spotlight Hog, Heckler, Applause Sign, Mic Feedback, Stage Fright and the boss The Critic (levels 11 to 15). `FloorPieces.World3`, palette 3, and a third rare gear piece (Golden Mic).
- [x] **World 2 and 3 fixes.** Floors 2 and up used world 1's rooms no matter which world you picked, and every boss win said you beat the Lonely Jukebox. Each run now keeps its own world's rooms, and the win message lives in `Data/Worlds` (`clearedText`).
- [x] **Golden Mic fix.** Any boss's first clear could give the Golden Mic, and The Critic could end up never giving it. Rare gear can now have a `world` in `Data/Gear`: only that world's boss gives it, and it always does if you don't have it yet.
- [x] **World 3 Echoes.** Isaac approved the pitch. Footlight (Spotlight Hog), Hooray (Heckler), Bravo (Applause Sign), Soundcheck (Mic Feedback), Curtain Up (Stage Fright) and Perfect Ten (The Critic), each with a working rule. Saves that beat The Critic before its Echo existed still get the sure ask on the next win (`bossAsks` in `OwnedEchoes`).
- [x] **Echo rule fixes.** Found in a bug hunt: bookmarks now scale through a Swap, Snooze counts in a Rush, and Encore repeats a Sip as SP.

## Slice: day side fixes

- [x] **Finale and calendar fixes.** Found in a bug hunt: an Evening hangout that reaches rank 5 now plays the finale before the Morning quiz, time can't move mid-talk or while a quiz is waiting to open, and Head home can't replace the boss win message.

## Slice: night rules from the design doc

- [x] **Tired and Guard SP.** Tired players start the run at 80% HP until they rest (`Underside.setTired`), fatigue stops at 6 so one night off always clears it, and every guard gives 3 SP back.

## Slice: save safety and small fixes

- [x] **Save on leaving.** Found in a bug hunt: the last save when you leave had one try, and a server closing because its only player left didn't wait for it. It now retries (`SaveSchema.retryWait`), the server waits for it, and a quick rejoin waits for it before loading.
- [x] **Underside messages.** Gifts only hold snacks that fit your bag and stay closed if it's full (`Inventory.fitting`). The "more tired" note on the stairs only shows when it's true, and only to the host.

## Slice: crew fixes

- [x] **Team up fixes.** Found in a bug hunt: two players inviting each other now team up right away (`Crew.invite`), a crew that fills up clears its leftover invites, and leaving while a floor is loading can't drop you into empty space.

## Slice: battle screen fixes

- [x] **Fair timer, asks and end messages.** Found in a bug hunt: the 30 second pick timer starts after the round has played out on screen (`Logic/BattlePace`, used by both sides), an Echo's ask waits if a crewmate starts the next fight (`EchoJoin`), end of night messages wait for the battle and quiz screens to close, and Laurel can't get hit again after going down mid-skill.

## Slice: talk fixes

- [x] **Names and fast taps in talks.** Found in a bug hunt: side Bond people showed up by a short id ("Okafor") in talks, and perk and gift toasts could say just "Ms." or "Grandpa". `Logic/Names` gives the right name everywhere. Fast taps can't freeze a talk or pick an answer that just popped up.

## Slice: the real hub

Isaac: hands off. Claude builds the map in code: kits (furniture recipes) in `Data/Kits`, where they go in `Data/Decor`, built by `Logic/Decor`, and the lighting mood in `Data/Mood`. One area per session. Isaac sends a phone screenshot or a quick note when something looks off.

- [x] **Classroom 2-B.** Desks and chairs, teacher's desk, framed chalkboard, clock, windows, bookshelf and reading corner, posters, plants, Rosa's easel, Bolt on Dex's table. Warm afternoon lighting for the whole hub. Publishing retries when Roblox is busy.
- [x] **Hallway.** Tile pattern, real lockers, trophy case, windows. Give each spot its own furniture: notice board (Priya), lunch counter (Mrs. Lim), lost and found (Pip), book cart (Ms. Okafor). Snack machine and gear stand with real shapes (keep the part names `SnackMachine` and `GearStand`).
- [x] **Stairs and rooftop.** Railings, water tank, benches, plants, a view over town.
- [x] **Town street.** Sidewalks and road lines, the crosswalk (Grandpa Joe), arcade and sneaker shop fronts with signs, skate spot, basketball court with a hoop, bleachers (Coach Dale), street lights, trees.
- [x] **Outside of the school.** Outer walls and roof so the school looks like a building from the street, trees around the edges.
- [x] **Underside rooms.** Detail kits for each world's rooms (party, exam, theater).

## Slice: sound

Isaac: hands off. Claude makes original sounds and a GitHub job uploads them to Roblox. The API key already has asset read and write.

- [x] **Sound effects.** Generate originals (tap, confirm, back, hit, crit, heal, guard, level up, rank up, win, lose, quiz right and wrong). Files in `assets/sounds/`, a `Data/Sounds` list, and a client controller that plays them on the Effects group.
- [x] **Upload job.** Uploads new files in `assets/sounds/` with Open Cloud, waits for Roblox to approve them, and saves the ids for the game to use.
- [x] **Music.** Short original loops for the day, the Underside, battles and bosses, on the Music group.
- [x] **More sound cues.** Found while adding sounds: talks, the Underside (gift, stairs, rest), Rush and Echo asks had none. Six more originals, played from the client (and from UndersideService's notices).
- [x] **Hub ambience.** Quiet looping sounds that fade with distance: birds outside, bleeps by the arcade, wind on the rooftop. On the Effects group.

## Slice: Underside fixes

- [x] **Floor change, boss exit, gift and menu fixes.** Found in a bug hunt: nothing can start while a new floor loads (`loading` in UndersideService), the boss cleared message survives the host leaving, the full bag message names whose bag, and the snack and gear menus close when you're pulled into a run.
- [x] **Host quits mid-run.** Suspected, not proven: if the save on leaving runs before UndersideService's leave handler, the host comes back to an Evening with the Underside already used and the day not moved on. Make the run's end and the save on leaving happen in a fixed order. Done: `SaveService.beforeLeave` steps run before the last save, and UndersideService uses it.

## Slice: save hardening

- [x] **Calendar save check.** Found in a bug hunt: every other save section was cleaned on load, but the calendar was used as is. A broken field (like an unknown time of day) would make every "Next" tap fail and lock time for good. `Calendar.fromSave` now fixes each bad field on its own and keeps the good ones.

## Questions

- [ ] `[needs-isaac]` **Act 3 pitch: One Quiet Night** (the finale). Written 12-31; the opener scene is in. I'll build it in this order unless you say otherwise. Names are placeholders:
  - **Shape:** three steps. (1) **Rallying the town:** the crew asks everyone they helped to show up Saturday. Side Bond friends at rank 3 or higher say yes in a short scene each; anyone lower says they're scared, which is fine, and you can still raise their Bond before Saturday. (2) **Saturday night:** a special Evening at the lake. The town is there with their Calm cans, Pale speaks on the big screen, the Afterbell rings for everyone at once, and the crowd starts to grey. Every rallied friend shouts one line (their rank 5 moment) and that keeps a piece of the crowd in color. (3) **The Silent City**, Pale's world, and the finale.
  - **World 8: The Silent City.** Pale's Hollow under the lake. Flat grey roofs, streets with no doors, buildings drawn in careful pencil lines like the cities he drew as a kid. Accent: every rallied friend's color shows up as a lit window you pass, so the more of the town you rallied, the more lit the city is. Rooms like the Empty Square, the Quiet Office, the Waiting Room, the Drawing Desk.
  - **Enemies (levels 36 to 40):** Mute Button (a remote with one big button), Grey Can (a walking can of Calm that fizzes nothing), Doorless House (a little house that shuffles around and won't let anyone in), Pencil Line (a ruler-straight line that cuts across the room), Elevator Music (a speaker that plays the same calm loop). Plus two Collectors at once.
  - **Boss: The Quiet Architect.** Pale's Hollow as a huge figure made of drafting paper and grey rooftops, holding a pencil like a baton. Phase 2: it starts erasing your crew's color, and each rallied friend's line puts it back. Its theme: "if nobody feels anything, nobody gets left out." After it falls, Pale himself is just a tired man at a desk in the middle of the city, and Ms. Hale's message (she's ready to look at his drawing) is how you get through to him. He doesn't get punished in a big way; he has to start over, and Stillwater closes.
  - **Ending:** you don't destroy the Underside (STORY.md). The crew becomes its keepers, the Afterbell keeps ringing, and the after-story loop opens up.
  - **Your calls:** (a) Does Ms. Okafor become a real party member with her own Echo for world 8, or a story-only helper who heals between fights? (b) Ms. Hale: story-only, or a side Bond after Act 3? (c) Should Saturday be a fixed calendar day, or start whenever the player taps "I'm ready"? I'd go with "I'm ready" so nobody misses it. (Built as "I'm ready" on 01-01. Say so if you'd rather have a fixed day.) (No answer on (a) yet, so on 01-02 Ms. Okafor went in as a story-only helper who patches the crew up between fights in the Silent City. Turning her into a party member later means giving her an Echo and a Classmates-style entry.)

- [ ] `[needs-isaac]` **World 7 pitch: The Blank Canvas** (Ms. Hale). Written 12-29; I'll build it as pitched next unless you say otherwise. Her Hollow is her old art room, turned into a tidy grey office where every painting is being painted over. Names are placeholders:
  - **Look:** an art room that turns into an office the deeper you go. Easels with grey canvases, filing cabinets full of rolled-up paintings, rows of identical desks, APPROVED stamps on everything. Accent: one teal paint color (the fleck on her collar) that splashes back as you clear rooms. Rooms like the Supply Closet, the Gallery, the Hall of Desks, the Memo Room.
  - **Enemies (levels 31 to 35):** Grey Roller (a paint roller painting over everything), Permission Slip (a folded form that won't let anyone pass), Sticky Note Swarm (a cloud of TO DO notes), Dried Brush (a stiff old paintbrush that cracks when it swings), Empty Frame (a gold frame that judges whatever stands in it). Plus a Collector with a jar of grey paint.
  - **Boss: Office Hours.** A giant tidy desk with a desk lamp for a head, an IN tray and an OUT tray for hands, and a sketchbook locked in its drawer. Its theme: "caring about everyone means failing someone."
  - **Rare piece:** Art Club Pin (a charm, the original club pin from the yearbook photo).
  - **Echoes:** one per enemy, same as worlds 4 to 6. I'll pitch them once the world is in.
  - **Your call:** after she comes back, does Ms. Hale stay a story-only character, or become a side Bond (or even help the crew in Act 3)? And should she have a figure in the hub (her office window)? Right now she only appears in scenes.

- [ ] `[needs-isaac]` **World 6 pitch: The Still Lake** (Mrs. Lim, plus the whole town). Built 12-29 as pitched; tell me what to change. Stillwater bought the pier and the lake went flat as glass; down there it's the Lakeday fair that never happened, frozen on still water at night. Names are placeholders:
  - **Look:** glassy teal-grey water you can walk on, a long pier, rows of paper lanterns that never got lit, closed fair stalls. Accent: warm lantern orange that slowly comes back as you clear rooms. Rooms like the Pier, the Boathouse, the Lantern Row, the Empty Stalls.
  - **Enemies (levels 26 to 30):** Flat Ripple (a ring of water frozen mid-splash), Unlit Lantern (a paper lantern that sulks), Pier Post (a barnacled post with a NO SWIMMING sign for a face), Deflated Floatie (a sad duck float that wheezes), Cold Noodle Knot (Mrs. Lim's recipes, tangled up and gone cold). Plus a Collector with a jar of lake fog.
  - **Boss: Last Lakeday.** A dark Ferris wheel standing in the still water, every car empty, a CLOSED FOR CALM sign on its hub. Its theme: "some dreams are better kept in a notebook."
  - **Rare piece:** Grandma's Ladle (a charm, from Mrs. Lim's grandmother's river stand in her rank 1 scene).
  - **Echoes:** one per enemy, same as the world 4 and 5 pitches. I'll write them up next to this once the world is in.
  - **Ms. Okafor:** in the scene she's the only one who's seen the lake. Should she join the crew after world 6 (the "grown-up who heard it as a kid" from STORY.md), or wait until Act 3?

- [ ] `[needs-isaac]` **World 6 Echoes pitch.** One per enemy, rooted in water, festivals and keeping a dream going (Mrs. Lim's problem). Names are placeholders, rules get checked against the others when built:
  - **Ripple** (Flat Ripple, Volt). Root: Poseidon, who stirs up still seas. When its user hits a weakness, the next ally's skill costs half SP.
  - **First Lantern** (Unlit Lantern, Radiant). Root: the Lantern Festival story, lights hung so no one is forgotten. At the start of each round, any ally below half HP gets 8% HP back.
  - **Steady Post** (Pier Post, Physical). Root: Atlas, holding the sky up without complaining. Its user takes 10% less damage from every hit.
  - **Second Wind** (Deflated Floatie, Gale). Root: Aeolus, keeper of the winds. Once per fight, when its user drops below a quarter HP, they get 25% back.
  - **Family Recipe** (Cold Noodle Knot, Blaze). Root: Hestia, goddess of the hearth and the shared meal. Snacks its user eats heal 50% more.
  - **Lakeday** (Last Lakeday, Frost). Root: the Lady of the Lake, who kept a gift safe under the water until the right day. When an enemy falls, the whole crew gets 4 SP.
  Yes to all, or tell me which to change.

- [ ] `[needs-isaac]` **World 5 Echoes pitch.** One per enemy, rooted in stories about stories, memory and speaking up (Ms. Okafor's problem). Names are placeholders:
  - **Night Light** (Shushing Lamp, Radiant). Root: Prometheus, bringing light to people. Its user's Radiant skills also give each ally 3 SP.
  - **First Page** (Due Date Stamp, Blaze). Root: Janus, god of beginnings. Its user's first skill each fight costs no SP.
  - **Cover Story** (Dust Jacket, Gale). Root: Scheherazade, who kept telling stories to stay alive. Its user's hits get 6% stronger each round it stays out, up to +30%.
  - **Index** (Card Catalog, Frost). Root: Thoth, keeper of every book. Hitting a weakness gives its user 5 SP.
  - **Return Trip** (Sorting Cart, Volt). Root: Hermes, the messenger who always comes back. When its user uses a snack, one ally gets the same snack for free.
  - **Read Aloud** (The Big Hush, Void). Root: Calliope, the muse of telling stories out loud. When its user guards, the whole crew's next skill hits 15% harder.
  Yes to all, or tell me which to change.

- [ ] `[needs-isaac]` **World 4 Echoes pitch.** One per enemy, each rooted in a myth that fits Mr. Hollis's story (a place everyone forgot, giving up, coming back). Names are placeholders, rules get checked against the others when built:
  - **Extra Life** (Game Over Screen, Void). Root: the phoenix. The first time its user would be knocked out in a fight, they hang on with 1 HP instead.
  - **Grabby** (Claw Grabber, Volt). Root: Tantalus, always reaching. Hitting a knocked down enemy also gives its user 4 SP.
  - **Piggy Bank** (Token Gobbler, Blaze). Root: King Midas. Fights won with it out give 25% more Marks.
  - **Hall of Fame** (Old High Score, Gale). Root: Mnemosyne, the memory keeper. Its user's hits get 10% stronger for each enemy already beaten this fight.
  - **Combo** (Button Masher, Frost). Root: Anansi the trickster, all those arms. Its plain Attack hits twice at 60% power.
  - **Open Late** (Closing Time, Radiant). Root: Hestia's hearth fire that never goes out. When its user guards, the whole crew heals 5% of their max HP.
  Yes to all, or tell me which to change.

- [x] UI direction "Notebook Riot". Isaac: v2 is much better; do all the suggested fixes, and the art comes from Claude.

- [x] What should being Tired do? Isaac: yes, start that night's run at 80% HP, and resting in a safe room fixes it.
- [x] Should Guard give a little SP back? Isaac: yes, 3 SP per guard.

- [x] World 3 Echoes pitch. Isaac: yes to all six.
- [x] Hooray's changed rule (once per fight, a knocked out ally pops back up with a quarter of their HP, never its own user). Isaac: good as is.

- [x] Priya's Echo evolution. Isaac: yes, Day Off at Bond 5 (guarding also heals her 10%, new skill Recess). Her world idea, "a test that never ends", is saved for world 2.

- [x] Music and sound effects: the game has none yet, so the volume settings don't change anything you can hear. Want me to wire up sounds? You'd pick the tracks or effects from the Roblox Creator Store (or upload your own) and put the IDs in the backlog, and I'll hook them to the Music and Effects groups. Isaac: Claude makes originals instead (Slice: sound).

- [x] What's next after side Bonds? Isaac: Gear. Weapon and charm, simple stat boosts, from Underside drops, a hub shop and side Bond gifts. The outfit slot waits for his art. Other ideas for later: Juno and Theo's Echo evolutions past Bond 5, world 2, a third classmate.

- [x] Swap details. Isaac: Swap is free, once per turn (then you still act). Each Echo has its own level. About a 1 in 4 chance an enemy's Echo asks to join after a win, and the boss always asks the first time. Both crew players can get the ask.
- [x] Echo roots. Isaac: keep Ariadne for Mixtape (and Side B). No other changes asked for.
- [x] Test place publishing was off (Roblox publish settings missing). Done: every green push to `dev` publishes now (checked 2026-12-22, test place version 19).
- [x] How does the player get their Echo? Isaac: pick one of Reverb, Bookmark, Vandal, Tardy on day 1.
- [x] Can players ever hold more than one Echo? Isaac: yes, only the main character, like Persona. Won from enemies after fights.
- [x] How do players get more items? Isaac: go with the proposal, enemies sometimes drop them in the Underside, plus a snack machine in the hub that costs Marks.
- [x] Drip's Style stacks only build when Theo moves before every enemy. Isaac: keep Drip as is, and Flow (his evolved form) builds a stack for moving before at least one enemy.
- [ ] `[needs-isaac]` Act 2: is world 4 the dark arcade (Mr. Hollis), then the library archive (Ms. Okafor), then the lake? And how do greyed out townspeople get their color back? Proposal: beating the world built from their problem brings them back, same as the crew. Grandpa Joe and Pip (no world of their own) come back when their side Bond reaches rank 3. (Built this way for now so the item could ship: one number per person in `Story.TOWNSFOLK`.)
- [ ] `[needs-isaac]` Sound reviews: the upload job can upload sounds, but Roblox says the API key isn't allowed to read an asset's review result (403 on `assets/v1/assets/{id}`). Not urgent, the sounds still work once Roblox approves them. If you want the job to wait and tell you about rejected sounds, add the **asset read** permission to the key on the Creator Dashboard (Open Cloud > API Keys). If a sound stays silent, check it under Creations > Audio.
- [x] Maps from Studio. Not needed: Claude builds the whole map in code (Slice: the real hub). If Isaac ever builds something in Studio, he saves it as `.rbxm` to `assets/maps/` and Claude wires it up (see README).
- [x] What happens after day 5? Isaac: keep going with world 1 until world 2 exists.
- [x] Wardrobe. Isaac: yes, with simple color swaps until his art is ready. See Slice: wardrobe.
- [x] Echo levels for crew guests. Isaac: keep full XP for guests. Story credit stays host only.
