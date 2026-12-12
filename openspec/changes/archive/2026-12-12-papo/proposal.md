# Proposal: papo

## Why

The adversarial review counted "0 companions". `docs/GAME_DESIGN.md` §11 says rescued balseros join the party as AI companions, like Brogue's freed captives: each needs something to survive the trip, and each changes the ending. The endings table needs them for *Todos* and for the empty chair in *Los que llegamos*. The data model has been ready for a while (`CompanionData`, `EndingRoleData`, the companion badge's `CompanionState` contract), but nothing joins, follows or crosses. This change builds exactly one companion end to end: Papo (`docs/CHARACTERS.md`, "Papo — AI").

## What Changes

- **Papo is content** (`resources/npcs/papo.tres`, `dialogue/papo_talk.tres`, `dialogue/papo_libreta.tres`, `scenes/npc/looks/papo.tres`): 52, a former state-bus mechanic. He stands by the launch on a reef that offers the wreck (`NpcSpawnRuleData.route_id = wreck_repair`, island 3 or later). His companion block holds thirst ×1.5, a flask of 100 (a swig of 20 at thirst 60, filled by rain, still or well water, a coconut, suero or rum), BUILD_SPEED ×2 and REPAIR_SPEED ×2 within 4 tiles, one seat, and two ending roles. His figure is a look composed from the tracked people parts with a mechanic-blue clothing ramp, so there is no new art.
- **Joining** (`CompanionKeeper`, an `NpcRole` at `Npcs/Companions`): the first talk plays his greeting and his joining line, and he joins. His standing figure goes on every peer, and the host spawns his `CompanionBody` through the session's entity spawner (`CoopSession.spawn_companion`, new entity kind `companion`).
- **Following** (`CompanionFollow`): the host walks him after the nearest living player on the island's `AStarGrid2D` land grid. He stops 2 tiles short, runs when more than 5 tiles behind, wades the shallows, waits at the shore for a swimmer, and has no collision.
- **Meters** (`CompanionVitals`): thirst drains at the players' base rate ×1.5, a swig comes from the flask, health drains at 0 thirst, and at 0 health he dies and lies where he fell. His body syncs position, health, thirst, flask, alive and facing (`MultiplayerSynchronizer`) and answers the companion state contract. The contract gains `flask`, and the badge gains "El pomo vacío".
- **The need**: a player holding something his flask takes gets the prompt "Llenarle el pomo a Papo" on him, and the hold pours one unit in. With a drink in the flask he carries the company aura. A dry flask carries the new `pomo_vacio` aura (−0.1 Ánimo/s within 6 tiles, no company).
- **The skill** (`CompanionSkill`): a raft built, fitted or mended within 4 tiles of him takes half the time (`Crafter.recipe_time`), and so does the wreck's bailing hold (`RouteData.care_is_repair`, `RouteSighting.hold_time_for`).
- **Crossing**: when a route starts (`IslandRoutes.start_for`), he boards if he is within its boarding radius and there is room after the players (on a FIXED route his seat counts; on a swimmers' route he swims). He has no body at sea. He lands beside the first living rider of his route, or is lost at sea if none lives. If the route takes the last players off his island without him, he is left behind (`companion_papo_left_behind`).
- **The ending**: `CompanionKeeper.fates()` → `RunSummary.companion_fates`, `companions_saved` and `companions_lost`. `EndingScene` now picks *Todos* (at least one companion met and none lost, with 2+ survivors counting companions) and fills slot lines from the companions' ending roles. New `dialogue/ending_todos.tres` has a `beach` slot, where Papo is the last off the boat. *Los que llegamos* gains an `empty_chair` slot, where his flask sits on the chair.

## Solo

One offline player meets him, keeps him, mends beside him, fills his flask, sails the launch with him and lands with him. Landed at the end, that is two survivors with everyone met alive: *Todos*. Alone after losing him, the design's order still says *Solo*. `test_papo_solo.gd` plays all of this through the real shell, including his death and his being left behind. `test_papo.gd` holds the pure rules. `test_papo_net.gd` checks a client's talk, his body, path and state on every peer, and a joiner.

## Out of scope

- The other companions (Dayana, El Chino, Marisol and the rest), Yunior and El Niño.
- Creatures hunting him. In v1 only thirst can kill him (see design.md).
- Drawing him on the crossing's deck, and his meters at sea.
- Statuses, the 1–3 companion budget per run, and the spawn chance (the wreck's own roll stands in for it).
- AI lines. He is handwritten in v1, as CLAUDE.md asks.
