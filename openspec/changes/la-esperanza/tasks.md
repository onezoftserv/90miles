# Tasks: la-esperanza

Built on 2026-12-12 on top of `las-cartas` (stacked after the queue), on main 45b8f4dc.

## 1. Data
- [x] 1.1 `IslandLayoutData.route_rows` (rows of `ChainRouteEntryData`, rolled once per run's own island)
- [x] 1.2 `sandbar.tres`: `fishing_boat` row, chance 0.3, carrier `ramon`, hints in both languages
- [x] 1.3 `hud_text.tres` refusal line `route_passed_by` (rutas-claras' passed line, naming the carrier)
- [x] 1.4 `ContentValidator`: a rolled row that is always offered, or whose chance is not between 0 and 1, is an error

## 2. Code
- [x] 2.1 `IslandRoutes.offered_ids(layout)`: `route_ids`, then each row whose carrier is there (`PoiPlacer.carrier_here`, seeded by the island hash); none without a hash
- [x] 2.2 `IslandRoutes.setup(..., rows)` fills `carriers` from the rows' `starter_npc_id`
- [x] 2.3 On a carrier that goes past, the host's refusal to the hailer names the island's carrier (`IslandRoutes.passed_reason`, `RouteRefusal.PASSED` with the NPC id, read as `PASSED_BY`). Reconciled with `rutas-claras` (#205) on 2026-12-13: the first build's own bubble and RPC (`receive_passed`) are gone, so a hail is answered once
- [x] 2.4 `SandbarIsland.furnish` offers `IslandRoutes.offered_ids(layout)` with the layout's rows

## 3. Tests
- [x] 3.1 `test_la_esperanza_solo.gd` (7, exactly 1 player offline)
- [x] 3.2 `test_la_esperanza_net.gd` (2, host and client)
- [x] 3.3 Run unchanged: fishing boat, route sightings, content, HUD text, island layout, parajes; `test_run_bot` (seed 39) 6/6

## 4. After
- [ ] 4.1 Ramón remembers on the first reef that his boat took the party off the sandbar (a run flag and a line in `ramon_talk`)
- [ ] 4.2 The coast cay's "Ramón's cove" with *La Esperanza II* (docs/ISLANDS.md, 40%): a quest route of its own
