# Afterbell

A mobile-first Roblox JRPG social sim. Class by day, the Underside by night, recruit classmates and fight with your Echo.

Design doc: https://claude.ai/artifact/K48SPbSvCf7BFbwNyHSURr

## How this repo runs

- **`dev`**: Claude works here on a nightly schedule. Every green push auto-publishes to the private **test place**.
- **`main`**: stable. Merge `dev` into `main` when a milestone feels good.
- **Check-ins:** play the test place, skim `docs/CHANGELOG.md`, drop notes in `docs/FEEDBACK.md`.
- **Going live:** Actions tab > CI > Run workflow (on `main`) > tick "publish_live".

## Publishing setup (one time)

1. On the Roblox Creator Dashboard, create an experience. Add a second place for testing, or make a separate private experience just for testing.
2. Note the **Universe ID** (experience ID) and the **Place IDs** (test and live).
3. Creator Dashboard > Open Cloud > API Keys > Create key:
   - Access permissions: `universe-places`, select your experience, operation **write**.
   - Allowed IP addresses: `0.0.0.0/0` (GitHub's runners change IPs).
4. In this GitHub repo: Settings > Secrets and variables > Actions:
   - **Secret** `ROBLOX_API_KEY` = the key
   - **Variable** `ROBLOX_UNIVERSE_ID`
   - **Variable** `ROBLOX_TEST_PLACE_ID`
   - **Variable** `ROBLOX_LIVE_PLACE_ID` (when ready)

Until those exist, CI still lints, tests, and builds; it just skips publishing.

## Maps and models from Studio

Rojo builds the whole place from this repo, so anything built only in Studio gets overwritten on publish.
To keep Studio builds: right-click the model or folder in Studio > **Save to File** as `.rbxm`, put it in `assets/maps/`,
and add it to `default.project.json` under `Workspace` (Claude can wire it up if you just drop the file in).

## Local dev (optional)

Install [Rokit](https://github.com/rojo-rbx/rokit), then:

```
rokit install
rojo serve          # live-sync into Studio with the Rojo plugin
lune run tests/run  # logic tests
```

## Layout

```
src/shared/Logic   pure game rules (tested with Lune)
src/shared/Data    Echoes, classmates, enemies, dialogue
src/server         services: calendar, saves, combat...
src/client         UI controllers
tests/             *.spec.luau
docs/              backlog, changelog, feedback, design summary
```
