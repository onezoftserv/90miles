> v2. Change 6 of `docs/v2/steam.md`, the half that every copy gets; the other half is `logros-en-steam`. Three of its logros read what `lo-que-toca-hoy`, `las-medidas` and `vecinos-de-mar` count: without one of those, its file is not added and the list is that much shorter. Written on 2026-12-23 against main at `6b8b3e081`; check the file names again before starting.

![The side of the logros in Recuerdos, tried in the game's own page, with the drawings of docs/v2/art laid over it: some won, one begun, a new profile](../../../docs/v2/los-logros.png)

## Why

The profile has counted things for months that no screen says: a landing with nobody caught, one with no animal killed, El Tigre sent home alive, a wedding stayed for. A player with 30 runs and every keepsake open has nothing left with a name on it. And whoever buys the game in a store expects to find such a list there. The list has to be the game's own: most copies will never see a store, and none of it may depend on one.

It is also a place for a joke a row, about nothing worse than a mother who says you can't do a thing.

## What Changes

- **27 logros**, from finishing one run to taking nine of the ten companions across. All can be won alone and offline, and none is given for a death. Names, what they ask and what the player says of each are in `lines.md`.
- **They are worth nothing**: no points, no help. The page says so («como la vajilla buena: son pa' mirarlos»).
- **Won from the profile, not at the moment**: after each run and each time the title shows. So it works offline, a run that is cut counts, and whoever comes from v1 finds what they already did, told by a badge and one line and not by eleven fanfares.
- **On the summary, on the prize that is there already.** 15 of the 27 come with a prize that tells the same feat (a keepsake, a new way off, a new ending). Their name goes on that prize. The other twelve have a plate.
- **A side of their own in Recuerdos**, with how far each one is. What comes after another says so. What would spoil a surprise, or send somebody to get caught, is a "¿?" with a hint.
- **Solo:** every one, offline. In a group each wins their own, by the counts there are: a landing counts for whoever died on the way too.

What `docs/v2/steam.md` had listed on 2026-12-22 changes in most of its names and in several goals. `design.md` D12 and D13 have each with its reason.

## Capabilities

### New Capabilities

- `logros`: the list, what each asks, when it is won, how the summary and Recuerdos say it, how it is kept.

### Modified Capabilities

- `endings-progression`: MODIFIED "What a run leaves counted" (one count more, the neighbour met at sea, and a reader on screen).

## Impact

- New: `game/scripts/data/logro_data.gd`, `game/scripts/run/logros.gd` (static, no autoload), `game/scenes/shell/logros_page.gd`, the folder `game/resources/logros/` (27 files), `game/assets/art/ui/logros.png` and `logros_sello.png` (drawn already, `docs/v2/art/los-logros.md`).
- Changed: `scripts/content/content_catalog.gd` (one more type), `scripts/run/perfil.gd` and `perfil_merge.gd` (a section and three lists), `scripts/run/lifetime_counts.gd`, `scripts/run/run_prize.gd`, `scenes/shell/prize_row.gd` and `summary_screen.gd`, `scenes/shell/game_shell.gd` (three calls), `scenes/shell/recuerdos_screen.gd` and `.tscn` (a fifth side), `scenes/shell/title_screen.gd` (the badge), `resources/vitrina_art.tres` and `scripts/ui/vitrina_art.gd` (one more picture), `scripts/phone/finger_menus.gd`, `tests/manual/career.gd` (it prints what a career wins), `tools/text/en_menus.json`.
- No network message, no change to a run, nothing in the seed.
- Documents: `docs/GAME_DESIGN.md` §14, `docs/CONTENT_MANIFEST.md`, `docs/v2/steam.md`, `docs/JOKES.md`.
- About 1,700 lines: 520 of code and scenes, 540 of data, 480 of tests, 160 of texts and documents. One pull request.
