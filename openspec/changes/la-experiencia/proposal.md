# Proposal: la-experiencia

## Why

The 2026-12-10 adversarial review found that nothing carries over between runs: `GameState` meta is a stub, `PatrolLoop.experiencia_level()` returns 0, `SpawnEntryData.experiencia_bonus_per_level` is never read and `SurvivalMeters.downed_bonus_s` is never set. The run-bot's novice policy loses 20 of 20 solo runs, most on island 3 or 4, and the design (`docs/GAME_DESIGN.md` §14) answers exactly that: "the first run is brutal; by run five it is hard; it never becomes easy". This change builds the first piece of the between-runs layer, the world's easing ("Experiencia levels"), and fixes the plan for the rest.

## What Changes

- **The level lives in the profile.** `Perfil` (`user://perfil.cfg`) gains an `experiencia` section: the level (0 to 8), the runs this install finished, the landings among them and the furthest island reached. `Perfil.keep_run(landed, islands)` counts a run and moves the level: +1 for a lost run (every player dead, or returned), -2 for a landing.
- **The run plays at the host's level.** The shell reads the host's (or the solo player's) profile when it builds the run and keeps the level in `GameState.experiencia_level`; it goes to joiners in the world state (`experiencia`). Outside a run it is 0.
- **What a level does** (all numbers in `game/resources/experiencia_tuning.tres`): thirst and hunger drain x0.97 per level, compounding, never under x0.76; the downed timer and a solo last stand +5 s per level; the coast guard's loop +10 s per level (`PatrolLoop.period_s`, which a client's `PatrolView` also re-reads); one more driftwood and one more coconut per level on every island of the journey, never on the secret cay (coconuts go on the palms).
- **The summary says so.** Under the libreta, "La experiencia" shows the new level, the old one and a line in Cuban voice for it ("El mar ya te tiene fichao.").
- **Run end.** `LibretaKeeper.close_run` (each peer, its own profile) counts the run. Abandoning from the run menu counts nothing: easing is the reward of a death, so there is nothing to farm by quitting.

Not in this change (planned in design.md, each its own change): keepsakes (los-recuerdos), skill and recipe carry-over (la-herencia), Experiencia points (los-puntos), the profile page on the title screen (la-memoria).

## Solo

Everything is the same with exactly one player, offline: the peer is the host and its profile sets the run. `test_la_experiencia.gd` plays the solo shell at levels 0, 2, 3 and 5, and a one-player reef at level 3.

## Capabilities

- Modified: `endings-progression` ("Experiencia levels (world easing)").

## Impact

- New: `game/scripts/run/experiencia.gd`, `experiencia_tuning.gd`, `game/resources/experiencia_tuning.tres`, `game/tests/unit/test_la_experiencia.gd`.
- Changed: `perfil.gd`, `game_state.gd` (one field), `survival_meters.gd` (`world_drain_factor`), `patrol_loop.gd`, `patrol_view.gd`, `sandbar_island.gd` (`party_pickups` and `party_coconuts` take extras), `coop_session.gd` (one world-state key), `game_shell.gd`, `libreta_keeper.gd`, `run_summary.gd`, `summary_screen.gd`, `test_patrol_loop.gd` (message only).
- No new autoload, no new network message.
