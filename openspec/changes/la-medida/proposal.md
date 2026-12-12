# Proposal: la-medida

## Why

A lot landed on 2026-12-11 and 12: meta-progression (Experiencia levels, keepsakes, skill carry, points and boosts), three more escape routes, the raft locker and stove, a coast guard that tightens, combat, new creatures, bigger islands. Nobody had measured them together. The owner felt the coast guard was too easy to escape and wants a careful run to be a real challenge without being hopeless. Island 6's collect-everything tour was still under its 220–280 s target.

## What Changes

- **The run bot measures a run carried from earlier runs.** `RunBot.meta` writes the run's profile at the top of the between-runs layer (every keepsake opened, the Medalla and the Nudo chosen, every skill carried to the cap, every boost at its top rank) at `meta_level` (default the top Experiencia level). The table takes `--meta[=<level>]`, `--meta-parts=keepsakes,carry,boosts` and `--sight=<tiles>`. The extra bodies of a party (no peer of their own offline) get the same carry straight from the host.
- **"Careful" is measured as a careful player who has to explore**: `--policies=attentive --sight=11`, which knows only what has been within a screen of it. The all-knowing attentive bot overstated a careful human by 25 to 30 points.
- **The permanent layer is trimmed** (a veteran at Experiencia 0 with everything won 70–75% against 40–55% with nothing; each part alone added little, together a lot):
  - carried skill XP stops at level 2 (`carry_cap_level` 3 to 2);
  - the Nudo del pescador takes 15% off rock and debris damage (it took 25%);
  - Pomo de agua, Soga and Cuero curtido have one rank each (they had two). Aguante keeps two, Chispa one. The ranks now cost 15 points in all against a 12-point bank, so a veteran chooses, and gives back to change their mind.
- **Experiencia levels are not trimmed.** They are dynamic difficulty: +1 per lost run, −2 per landing, so a player settles where they land about one run in three. At level 8 the novice wins 35% solo, which is where a struggling player should end up.
- **Island 6's tour reaches 225 s** (it was 199–213): its far arms lay 6 hicaco and 12 dry grass (4 and 7) at 80% of the walk out (50%), 12 and 11 tiles apart (24 and 20), and the late reefs' far-arm pieces are "monte" pieces with a short hold, 1 s for a hicaco and 1.5 s for dry grass. Island 5's far arms take the same holds.
- The coast guard: see the companion change `el-rastro` (a soldier reads a lost player's tracks).

## Solo

Every number here is measured and held with exactly 1 player, offline: the table's solo rows, `test_los_puntos.gd` "solo bought boosts are on the player from the start", `test_la_herencia.gd` "solo a landing keeps all and the carry stops at level 2", `test_far_arms.gd` and `test_reef_growth.gd` (a lone arrival's tour).

## Capabilities

- Modified: `endings-progression` (ADDED "The between-runs layer is held to a measured band"), `island-generation` (ADDED "The last reef's tour").

## Impact

- Data: `experiencia_tuning.tres`, `puntos_tuning.tres`, `items/nudo_pescador.tres` (and its effect text), `island_growth.tres`, `crafting_tuning.tres`.
- Test tooling: `tests/helpers/run_bot.gd`, `tests/manual/run_bot_table.gd`.
- Tests re-pinned: `test_los_puntos.gd`, `test_los_recuerdos.gd`, `test_la_herencia.gd`, `test_la_herencia_net.gd`, `test_reef_growth.gd` (bands, the 220–280 assert, the last reef's hash), `test_far_arms.gd`, `test_harvest_holds.gd`.
- Docs: `GAME_DESIGN.md` §14 (carry stops at level 2) and the keepsake table, `ITEMS.md`.
- Supersedes la-herencia's "never past level 3" and its scenario "Carried XP stops at level 3", and los-recuerdos' 25% knot.
