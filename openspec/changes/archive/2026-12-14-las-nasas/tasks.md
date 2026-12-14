# Tasks: las-nasas

## 1. Favours asked in turn

- [x] 1.1 `NpcTalk`: `asked_in_turn()`, per-player heard offers, `was_asked(quest_id)`, the offer after a paid favour, the offer or `_active` on a later talk, the closing `_after` of the last done favour with one; `talk()` returns `asked`
- [x] 1.2 `NpcRole.favour_asked(id, quest_id)`; `NpcKeeper._on_talked` tells the roles when a talk asked a favour

## 2. What a favour lays

- [x] 2.1 `NpcSpawnRuleData.lays` and `lays_for`; `SpawnEntryData` doc names rule lays as the second home of CREATURE rows
- [x] 2.2 `CreatureSpawner.spawn_at(data, at)` (the island's world and the creature's nest)
- [x] 2.3 `FavourLays` role: `pick_cells` and `guard_cells` (pure, seeded, three passes), lay on the ask and on a new load of the island while open and asked, once a load; added to the NPC keeper's roles

## 3. A route granted by an effect

- [x] 3.1 `IslandRoutes.grant(route_id, npc_id, near)`, `receive_grant`, `granted`, the joiner told before its departures; `place_sightings` keeps the terrain and size; `setup` keeps the last-island flag
- [x] 3.2 `NpcKeeper._pay` reads GRANT_ROUTE (the NPC carries it from his cell) and grants it again on a new load of its island; `EffectApplier` grants it near the actor; `EffectApplier.INTERPRETED` and `EffectLine.HANDLED` list it

## 4. Las nasas content

- [x] 4.1 `items/nasa_de_ramon.tres` with a hand-drawn icon (`tools/art/fixes/items/nasa_de_ramon.png`, `item_icons.json`, the built icon and its import); `tools/art/test_items.py` count
- [x] 4.2 `routes/esperanza_nasas.tres`; HUD prompt words; arrival lines in `survivor_one_liners.tres`
- [x] 4.3 `npcs/ramon.tres`: *Las nasas* between *La nasa* and *La foto*; the first reef's lays (four traps, two morays)
- [x] 4.4 `dialogue/ramon_talk.tres`: `ramon_las_nasas_offer` (and its variant for a player holding the four), `_active`, `_done`, `_after`, `_prompt`, and the whispered `watched_` offer, active and done while the inspector watches
- [x] 4.5 `crafting_tuning.tres`: the 4 s hold of the set `nasas_ramon`

## 5. Tests

- [x] 5.1 `test_las_nasas.gd` (pure): asked in turn (solo order, teammate, before the wood, taken by hand never asked, closing line), the lay cells (terrain, reach, spacing, passes, guards at 2, seeded), the grant (offer, carrier, cell, refusals), the route's data, the effect lists
- [x] 5.2 `test_las_nasas_solo.gd`: one offline player through the shell on the shipped first reef: nothing laid before the ask, *La nasa* then the ask lays the traps and morays, the pull, three traps refused, the hand-over, the boat by Ramón, the ride to island 4, Ramón gone, `rode_with_ramon`; a restart lays them again
- [x] 5.3 `test_las_nasas_net.gd`: a client is asked and sees the traps; a client pays and both peers have the boat at one position; a joiner is told; a grant not from the host is ignored
- [x] 5.4 Re-pin the tests that count Ramón's favours or list every route (dated comments); `test_item_sources.gd` reads rule lays as a source; `test_el_ingles_solo.gd` and `test_las_malas_palabras_solo.gd` unpause the tree their run menu paused (a net test after either in one process waited forever)

## 6. Docs and checks

- [x] 6.1 `TASKS.md` and `docs/CHARACTERS.md` (Ramón: *Las nasas* built)
- [x] 6.2 Import twice clean, smoke run clean, the new and touched tests green, the full suite green (683 scripts, 5536 of 5537 tests; the one red is `test_run_bot`'s seed 14, which loses the same way on main ea11deb)
