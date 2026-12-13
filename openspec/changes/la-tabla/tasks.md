# Tasks: la-tabla

Built on 2026-12-12 in the shared checkout, after `el-alisio` (the trade wind by chain, merged first from another thread).

## 1. Data
- [x] 1.1 `items/tabla_surf.tres`, `items/tabla_vela.tres` (use: ACTIVATE in the trade wind, starts `tabla`, keeps the item; the route spends it)
- [x] 1.2 `recipes/vela_tabla.tres` (workbench; board, tarp, hardwood, 2 rope; 60 s; Building ×2)
- [x] 1.3 `routes/tabla.tres` (item use; trade wind; each rider's own board, spent, not bleeding; BOARD 60, lost; 10–20 scatter; 30–40 s; sharks ×1.3; current 1 ×1.5; squall and shark dumps; found holding a board)
- [x] 1.4 `pois/caseta_alquiler.tres` (WORKBENCH, SHADE; beach two tiles from water; 3×3 shade; 1–2 boards, tarp, hardwood, 2 rope)
- [x] 1.5 `chains/reef_traps.tres`: a `tabla` row (weight 0.4, starter `caseta_alquiler`, hint) and the shack's walk band
- [x] 1.6 `dialogue/tomas_talk.tres`, `dialogue/marisol_talk.tres`: `refuse_tabla`

## 2. Code
- [x] 2.1 ~~`PoiPlacer._place_route_starters`~~ (replaced 2026-12-12 by `la-red-fantasma`'s `place_starters`); `PoiPlacer.workbench()` from the placed starters; `IslandLayoutWriter` bench glyph `=` and `bench` line (written and parsed only when present)
- [x] 2.4 `ChainRouteEntryData.starter_required` (the reef's `tabla` row sets it): a required starter that fits nowhere takes its route off the island
- [x] 2.2 `CompanionKeeper.may_ride` (no companion on a board), `_state_or` for route-specific refusals
- [x] 2.3 `RouteStay` and the inventory strip's launch warning

## 3. Art
- [x] 3.1 Hand sources `tools/art/fixes/items/tabla_surf.png`, `tabla_vela.png`; built with `items.build_icon` into `game/assets/art/items/`; `item_icons.json`; `test_items.py` pin 108 → 110 on main (dated); `python3 -m pytest -q tools/art` passes

## 4. Tests
- [x] 4.1 `test_la_tabla_solo.gd` (8; exactly 1 player, offline): data, the reef roll with its shack, the bench round-trip, a missed shack takes the board off the island, companions, calm/bleeding refusals spend nothing, sharks/drift/dumps at sea, and through the shell on a real reef: shack, bench, 60 s rig, trade wind, launch, land without the board
- [x] 4.2 `test_la_tabla_net.gd` (2): one board one rider (the warning names the teammate; the client sees the same departure), two boards two riders on both peers
- [x] 4.3 `test_la_tabla_companions.gd` (2, solo through the shell): Marisol and Tomás refuse the board out loud and stay
- [x] 4.4 Re-pinned with dated comments: the reef's route rows and island hashes (with `el-almendron`), `test_island_pois` (a bench only with the shack)
- [x] 4.5 Reconciled 2026-12-12 with `la-red-fantasma` and `parajes-del-arrecife`: the shack is a start (`route_starts`, `route_start_pois`), the bench on its anchor, `starter_required` pinned; tests that travel to a reef use `ReefSamples.dressed`

## 5. After
- [ ] 5.1 A drawn hut for the shack; the tourist wreck's 30% board and the yacht vault when their islands exist
