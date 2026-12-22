> v2. Third of the daily's ten changes (`docs/v2/README.md` has the order). Needs `la-misma-suerte`; `quien-es-el-ultimo` if it is already in. Nothing a player can reach yet: it is the ground the clave and the daily stand on. Written on 2026-12-22 against main `5f42786b`; check the file names again before starting.

## Why

Every run today is the same kind of run: it takes in what the profile won and gives back what it won itself. A clave (a friend's number typed in) must do neither, or a good number would be a way to farm keepsakes. The daily must give and not take: everybody starts equal, and what you earn is yours. And a trip played again "por amor al arte" does neither.

There is no place in the code that says which one is being played. There is not even a way to tell two runs of one number apart: the number is the run's identity in the profile, so two windows that finish the same daily count as one run (tried: the second one disappears).

## What Changes

- **A run has a kind:** normal, daily, repeated, clave. The host decides it before the first island is made, tells everybody who joins, and keeps it with the run that is put down.
- **What a run takes in** depends on it. Only a normal run brings the Experiencia level, the keepsakes, the practice, the recipes, the bought help, the known plants, the quicker notes and the cross where you last died.
- **What a run gives back** depends on it. A normal run and a daily count for everything, as today. The other two count for nothing at all.
- **What you know is always yours.** Who greets you as an old friend comes in with every kind, and only a run that counts adds to it. What you have already been told, the animals and places you saw and the pages you read come and go with every kind. They are words; no fight is won with them.
- **A run has a name of its own** (`run_id`), apart from its number, so two runs of one number are two runs.
- **The summary of a run that does not count says so in one line** and leaves out the points and prizes: «Este viaje no suma. Pero lo bailao no te lo quita nadie.» / "This run doesn't count. But nobody can take the good times away from you."
- **Solo:** all of it, offline. The lone player is the host.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "A run knows its kind", "What a run takes in", "What a run gives back", "A trip that does not count says so".
- `coop-networking`: ADDED "The host says what kind of trip it is".
- `core-services`: ADDED "A kept run keeps its kind".

## Impact

- New: `game/scripts/run/run_kind.gd` (static; no autoload).
- Changed: `scenes/shell/game_shell.gd` (`next_run`, `_build_run`, `_check_run_over`, `_on_world_state`), `scenes/net/coop_session.gd` (`WORLD_STATE_TYPES`, `request_carried`), `scripts/run/run_trail.gd`, `recuerdos_keeper.gd`, `libreta_keeper.gd`, `album_keeper.gd`, `herencia.gd`, `perfil.gd` (`LOG_NUMBERS`), `scripts/animo/animo_places.gd`, `scripts/run/run_save.gd`, `party_save.gd`, `run_save_keeper.gd`, `run_summary.gd`, `scenes/shell/summary_screen.gd`, `journey_strip.gd`, `tools/text/en_menus.json` and `locale/en.po`, `docs/GAME_DESIGN.md` §14.
- **A normal run does not change**, and a test proves it field by field.
- The release that first carries this plays with no older copy (design D9).
- About 820 lines: 270 of code, 390 of tests, 160 of documents.
