> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, "Base"). Written on 2026-12-22 against main plus #529, #530 and #541; check the file names again before starting.

## Why

"¿Quién es el último?" is what a Cuban asks on reaching a line. Here the cays are the ones waiting.

A new run takes any number as its seed, and the game does not remember what the last one brought. On paper, 31% of runs open with the same two drawings on islands 1 and 2 as the run before, and 47% of what a run holds was also in the run before it. Meanwhile the wedding, which stands in 1 village of 5, comes to 1 run in 16. The six new pieces of v2 (parts 1 to 6 of `docs/v2/new-content.md`: neighbours at sea, whoever has your raft, Felo, the man in yellow, the places to land and the tin) also need somebody to give them their turn. Nothing does.

## What Changes

- **The game can tell what a number brings.** `LoQueTrae` reads from a run number, without building any island, which looks, scenes and people the six islands would hold. It asks the same functions the game places them with. What only a built island knows is left out, and so is the secret cay: that one is not even asked about.
- **The profile keeps a small book** (section `reparto`): how many trips this player has begun, which run numbers the last eight were, and for each look, scene and person the last trip it came out in.
- **The host chooses among eight.** Where a run took one number, it now draws eight, and keeps the first of the best: never the same two drawings on islands 1 and 2 as the trip before, and then the one that brings something that has not come out in more than ten trips.
- **The libreta says whose turn it is**, only when one of five things long unseen is certain on the first two islands: «Hoy le toca a la boda, que lleva 14 viajes haciendo cola.» / "It's the wedding's turn today. It's been waiting in line for 14 trips."
- **None of these is chosen:** a run that was put down and goes on, a number somebody gives (the daily; a *clave*, which is a run's number written as four words so a friend can type it; a test) and a guest's game. What comes out in them is written in the book all the same, because it was seen. A player's very first run is the number the dice gave.
- **Solo:** the lone player is the host, and it is their own book.

What it changes, on paper: the same two drawings twice running falls from 31% to 0 (careful) and 1.5 to 4% (novice, by how often one dies on the first island). It adds almost nothing new by itself (`design.md` D8): it deals better what there is, and gives v2's new things their place in the line.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `endings-progression`: ADDED "The book of what came out", "The host's next number"; MODIFIED "A fresh run starts clean" (the new number is chosen, the run still starts clean).
- `island-generation`: ADDED "What a run number brings".
- `libreta`: ADDED "Whose turn it is".

## Impact

- New: `scripts/run/lo_que_trae.gd`, `scripts/run/quien_sigue.gd`, `scripts/run/quien_sigue_tuning.gd`, `scripts/run/turno_line.gd`, `resources/quien_sigue_tuning.tres`.
- Changed: `scripts/run/perfil.gd` and `perfil_merge.gd` (the section, and a rule to merge it), `scripts/run/recuerdos_keeper.gd` (notes what came), `scripts/run/libreta_keeper.gd` (the page), `scripts/run/run_snapshot.gd` (each new variable of those two keepers has its row in `LEFT`), `scenes/shell/game_shell.gd` (`_roll_seed`, `_build_run`), `scripts/world/avioneta_keeper.gd` (a `stands` of its own, as the other keepers have), `scripts/levels/set_piece_sites.gd` (`of_ship`: the freighter's two scenes, asked without building it), `resources/hud_text.tres`, `docs/GAME_DESIGN.md` (between runs), `tests/helpers/run_bot.gd` and `tests/manual/career.gd` (an option to let the game choose), `tests/unit/test_libreta_page.gd`, `test_el_mapa_solo.gd` and `test_aunque_se_vaya_la_luz.gd` (they lean on a run in progress leaving no profile file; now it does).
- About 1,600 lines, two thirds of them tests (the draft came to 1,560). No art, no sound, nothing sent over the network.
- `docs/v2/daily-seeds-challenges.md`: a daily and a clave bring their own number, so they never pass through here.
