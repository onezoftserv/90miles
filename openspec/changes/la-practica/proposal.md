# Proposal: la-practica

## Why

A review found the run has no arc: nothing about the player grows between island 1 and island 6. `docs/GAME_DESIGN.md` §10 says each background has "a skill that grows with use", and §14 caps skills at level 5 for a background's own skill and 3 for the others. `DataEnums.Skill` exists, but only `Crafter._skill_factor` and Sabor read a background's skill, and nothing grows. A balsero who has built four rafts should be better at it than one who has built none.

## What Changes

- **Skills grow with use, inside one run.** Four skills gain XP where the action already completes, on the host: Construcción (a bench or ground craft, a raft built, a mend or fitting finished), Pesca (a cast that brings fish up, a fish landed on the stern line, la nasa's catch collected, a lobster out of its trap), Medicina (a medicine used, somebody stood up) and Navegación (a crossing finished alive, more for a longer one).
- **Levels.** 10, 30, 60, 100 and 150 XP make levels 1 to 5. A background's own skill starts at 1 and stops at 5; every other skill starts at 0 and stops at 3.
- **What a level gives** (7 to 8% each, read where the number is already computed): Construcción shortens bench, build and mend work; Pesca shortens the cast and betters la nasa's odds; Medicina adds health to a medicine; Navegación lowers the energy a fall into the water costs.
- **Feedback.** The player who gains a level reads one line on the notice row ("Le vas cogiendo la vuelta: Pesca 2"; at their last level "Ya eres un bárbaro: Construcción 5"). The run menu shows one row with their four levels ("Pes 1 · Con 2 · Med 0 · Nav 1").
- **Data.** `game/resources/practica_tuning.tres` holds every number and word; no number is in code.
- **Net.** XP lives on the host. Every peer hears every player's XP in one host message, sent again to a peer that joins. There is no message from a client: a client cannot report XP.

Not in this change: Ánimo, Sigilo and Combate have no practice events yet; carry-over between runs (endings-progression "Experiencia carry-over") is untouched and still unbuilt.

## Solo

Every event and every effect is the same with exactly 1 player, offline: that peer is the host. A revive needs somebody down, so alone it counts only when a player in a last stand stands themself up; a lone player still reaches Medicina's levels by using medicine. `test_la_practica.gd` earns a level through real bench crafts with one offline player in the shell, and its crossing, reef and trap cases are 1-player too.

## Capabilities

- Modified: `endings-progression` (ADDED "Practice in a run", "Practice events", "What a level gives", "Practice is the host's", "Practice feedback").

## Impact

- New: `game/scripts/crafting/practica.gd`, `practica_tuning.gd`, `game/resources/practica_tuning.tres`, `game/tests/unit/test_la_practica.gd`, `test_la_practica_net.gd`.
- Changed: `oficio.gd` (makes the node, seeds it when the background is set), `crafter.gd` (work time, finished work), `hand_work.gd`, `crossing_troll.gd`, `nasa.gd`, `world_item.gd`, `item_user.gd`, `crossing.gd`, `coop_session.gd` (one host message), `run_hud.gd` (the notice), `pause_menu.gd` and `.tscn` (the row).
- A Mecánico now builds and mends at 2.14 times the base speed from the first minute (it was 2.00) and at 2.70 at level 5; a default Pescador casts 8% faster and his bait has 8% better odds. Existing tests that pinned those numbers are re-pinned (tasks.md 6).
- No new autoload. One new host-to-peers message on the session.
