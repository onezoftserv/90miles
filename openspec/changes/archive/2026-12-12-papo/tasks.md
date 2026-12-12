# Tasks

Built 2026-12-12 after `wreck-repair` and `el-estrecho`. The calls are recorded in design.md, with no owner answers.

## 1. Papo as content

- [x] 1.1 `NpcSpawnRuleData.route_id`, `RouteData.care_is_repair`, and the `CompanionData` flask, regen and skill-range fields (all pure content fields). `NpcPlacement.rule_for` takes the offered routes, and `NpcKeeper._place_all` stands a route rule's NPC by its carrier. Verified by `test_papo_solo.gd`.
- [x] 1.2 `resources/npcs/papo.tres`, `dialogue/papo_talk.tres`, `dialogue/papo_libreta.tres` (Spanish first, English), `scenes/npc/looks/papo.tres` (people parts, mechanic-blue ramp), and the `pomo_vacio` row in `animo_auras.tres`. Verified by `test_papo.gd` and `test_papo_solo.gd`.

## 2. Joining, the body, following

- [x] 2.1 `CompanionKeeper` (an `NpcRole` at `Npcs/Companions`): the join on the first talk, the `joined_party` and `receive_member` RPCs, and the joiner's record. `NpcKeeper.say_to` is shared. Verified by `test_papo_solo.gd` and `test_papo_net.gd`.
- [x] 2.2 `CompanionBody` (`scenes/npc/companion.tscn`), spawned through `CoopSession.spawn_companion` (entity kind `companion`), with a `MultiplayerSynchronizer` for position and state. It answers the companion state contract and carries the flask aura. Verified by `test_papo_net.gd`.
- [x] 2.3 `CompanionFollow`: the walk on the land grid, the gap, the run, the swimmer's shore. Verified by `test_papo.gd` and `test_papo_solo.gd`.

## 3. Meters, the need, the skill

- [x] 3.1 `CompanionVitals`: thirst ×1.5, the swig, health, death. `CompanionState.flask` and `CompanionNeed.FLASK` ("El pomo vacío"). Verified by `test_papo.gd`.
- [x] 3.2 Filling the flask by holding interact on him with a drink in hand (`prompt_flask`, per-item lines). Verified by `test_papo_solo.gd` and `test_papo_net.gd`.
- [x] 3.3 `CompanionSkill`: raft build, fit and mend ×2 within 4 tiles (`Crafter.recipe_time`), and the wreck's bailing ×2 (`RouteSighting.hold_time_for`). Verified by `test_papo_solo.gd` and `test_papo_net.gd`.

## 4. Crossing and the ending

- [x] 4.1 `IslandRoutes.start_for` lets companions board (radius, room after the players, seats, swimmers). He lands beside a living rider, is lost at sea, or is left behind (`companion_papo_left_behind`). Verified by `test_papo_solo.gd` and `test_papo.gd`.
- [x] 4.2 `CompanionKeeper.fates()`, `RunSummary.companion_fates` and `set_companions`. `EndingScene` picks *Todos* and fills slot lines from ending roles. `ending_todos.tres` and the `empty_chair` slot in *Los que llegamos*. `test_el_estrecho.gd` now expects Todos to be written. Verified by `test_papo.gd` and `test_papo_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate papo`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The test files about NPCs, routes, crossings, endings, summary, ánimo, building and mending, and the run bot, run one file at a time: 120 files, 972 of 972 tests passing on 2026-12-12 (`test_run_bot` 6/6, still pinned).

## 6. Follow-ups (not built)

- [x] 6.1 Draw him on the crossing's deck, and decide whether his meters run at sea. Done in `a-bordo`: seated on the deck or swimming beside it on every peer; his meters still wait at sea (its D5).
- [ ] 6.2 Creatures that hunt companions (sharks on ALONE already count him as company in the spec).
- [x] 6.3 A HUD warning when a route is about to leave a companion behind. Done in `a-bordo`: the launch prompt says "Papo se queda".
- [ ] 6.4 The other companions: Dayana and El Chino next, as the milestone lists.
