# Afterbell: instructions for Claude sessions

Afterbell is a mobile-first Roblox JRPG social sim (Persona-inspired) that Isaac (Ibi) is building for his nephew.
Most work happens in unattended nightly sessions. Isaac checks in a few times a week.

## Read first, every session

1. `docs/FEEDBACK.md`: Isaac's latest notes. These override the backlog.
2. `docs/BACKLOG.md`: take the top unticked item that isn't `[needs-isaac]`.
3. `docs/DESIGN.md`: the design rules. The full design doc is linked there.

## Workflow

- Work on the `dev` branch. Never commit to `main`; Isaac merges `dev` into `main` when a milestone feels good.
- Every push to `dev` runs CI and, if green, publishes to the private test place. So never push a red build.
- One backlog item per session (two if both are small). Small, finished, tested beats big and half-done.
- Before pushing, all of these must pass:
  - `stylua src tests`
  - `lune run tests/run`
  - `rojo build -o /tmp/Afterbell.rbxl`
- Add an entry to the top of `docs/CHANGELOG.md`: date, what changed, how Isaac can test it on his phone in 1 or 2 lines.
- Tick the backlog item in the same commit. If you find new work, add it to the backlog in the right spot.
- If a design question blocks you, add it under Questions in the backlog tagged `[needs-isaac]`, then move to the next item.

## Toolchain (if not installed)

Download into a folder on PATH (same versions as `rokit.toml`):
rojo 7.4.4, lune 0.8.9, selene 0.27.1, stylua 0.20.0 from their GitHub releases (see `.github/workflows/ci.yml` for URLs).
Selene needs network access to Roblox's API dump; if it can't run locally, CI will lint.
If it can't, still lint before pushing: copy `src` to a temp folder with a `selene.toml` of `std = "luau"`, run `selene src` there, and ignore only the `undefined_variable` errors for Roblox globals (game, Instance, UDim2, ...). Anything else will fail CI.

## Code rules

- **Pure logic goes in `src/shared/Logic/`** with no Roblox APIs, and gets Lune tests in `tests/*.spec.luau`.
  Services in `src/server/Services/` are thin wrappers that call that logic.
- **Requiring between Logic modules** uses this pattern so the same file works in Roblox and in Lune:
  `local Elements = if script then require(script.Parent.Elements) else require("./Elements")`
  Put `-- selene: allow(incorrect_standard_library_use)` on the line above it, or CI lint fails on the string require.
- **Content is data.** Echoes, enemies, dialogue, classmates live in `src/shared/Data/`. Add data tests when adding a data file.
- **Server is the source of truth** for combat, rewards, saves, and time. Clients only request; the server validates.
- Use `--!strict` and typed exports.
- **Mobile first:** big tap targets (at least 56 px tall), main actions in bottom-right thumb reach, nothing hover-only.
- **Look and feel matter now** (Isaac, 2026-12-22). Claude styles the UI: bold, animated, full of attitude, in the spirit of Persona but our own design (no copied layouts, fonts or logos). Keep the colors and fonts in `src/client/Theme.luau` so Isaac can tweak them.
- **Look at what you build.** For any map, Underside or decor change, render previews and actually look at them (Read the PNGs) before pushing:
  `cd tools/preview && npm install` once, then from the repo root `lune run tools/preview/export && node tools/preview/render.js` (add `hub Street` for one zone, `intro` for the opening's camera shots after changing the map or Data/Intro, `battle` for the fight stages and enemy models after changing Data/BattleStages or Data/EnemyLooks, `centers` for every room kind's centerpiece after changing them, `town` for close-ups of the crew and side Bond people, greyed out or not, after changing who greys out, or `act2` for the arcade before and after the Act 2 opener, the library's closing sign and the Lakeday sign, after changing story-tagged decor).
  Pictures land in `tools/preview/out/` (not committed). Positions, sizes, colors and shapes match the game; lighting and materials are rough.

## Content rules

- **Original IP only.** Nothing named or designed after Persona, JoJo, Kingdom Hearts, Scott Pilgrim, or other existing works.
- **All ages, real stakes** (Isaac, 2026-12-22). The story can go to serious places: sadness, corruption, pressure, people and society at their worst, the way the best all-ages stories do. Told through fantasy and metaphor, never graphic: cartoon combat, no blood or gore, no romance, nothing a Roblox kid audience shouldn't see.
- **Storytelling models:** Persona (misfit crew, a hidden world made from people's darker sides, fighting it with who you are) and JoJo, especially parts 4, 7 and 8 (a strange town with secrets, flair, weird power rules). Learn from how they tell stories; never copy names, characters, designs or plot beats.
- No custom player-to-player text. Roblox's filtered chat only.
- No monetization code unless Isaac asks. Cosmetic only, ever.

## Writing style for changelogs and notes

Plain and short, like talking to a friend. No em dashes. Say what changed and how to try it.
