# Tasks: el-almendron

Built on 2026-12-12 in the shared checkout, after `la-tabla`.

## 1. Data
- [x] 1.1 `items/tanque_55.tres`, `items/propela.tres`
- [x] 1.2 `routes/almendron.tres` (SIGHTING with care; free 12 s, `car_shaft`; drums 4, rope 4, driftwood 4, nails 6, propeller, fuel; finds 2 drums, 2 rope, 4 driftwood, fuel; CAR 160, not kept; 32–40 s; threat ×1.2, sharks ×0.6, squall ×1.5 and dump; seen at launch; start: noise 25, flag `almendron_a_bordo`)
- [x] 1.3 `pois/almendron_varado.tres` (beach, 3×3 shade; pliers, propeller, 6 nails, 2 drums, 2 rope, group `almendron_varado`)
- [x] 1.4 `chains/reef_traps.tres`: an `almendron` row (weight 0.6, starter `almendron_varado`, hint) and the car's walk band
- [x] 1.5 `tool_verbs.tres` (`car_shaft`, pliers' REPAIR, hold ×0.5), `item_card_tuning.tres` (its word), `hud_text.tres` (9 prompts and labels)
- [x] 1.6 `dialogue/tomas_talk.tres`, `dialogue/marisol_talk.tres`: `board_almendron`
- [x] 1.7 `assets/art/creatures/almendron_frames.tres` from the car sheet; `sighting_art.tres` (route frames, CAR offset)

## 2. Code
- [x] 2.1 `IslandRoutes.start_for` applies `on_start_effects`; ~~`IslandRoutes.starter_cells` and `place_sightings(..., near_of)`~~ (replaced 2026-12-12 by `la-red-fantasma`'s `place_sightings(..., built.route_starts)`, which `SandbarIsland.furnish` passes)
- [x] 2.3 The reef's `almendron` row is `starter_required` (`la-tabla` 2.4): no car, no route
- [x] 2.2 `CompanionKeeper.board`: `board_<route id>` call before the body leaves

## 3. Art
- [x] 3.1 Hand sources `tools/art/fixes/items/tanque_55.png` (recoloured from the wreck drum, dented) and `propela.png`; built into `game/assets/art/items/`; `item_icons.json`; `test_items.py` pin 110 → 112 on main (dated); `python3 -m pytest -q tools/art` passes

## 4. Tests
- [x] 4.1 `test_el_almendron_solo.gd` (4; exactly 1 player, offline): data, the reef roll with its parts and shade and the car by them, a squall at sea, and through the shell on a real reef: find, free with pliers, fit, fuel, start (noise, flag), cross, land
- [x] 4.2 `test_el_almendron_net.gd` (2): care and prompt reach a client and a joiner, a client lays no parts; a client's start takes all three, the host's flag, gone on every screen
- [x] 4.3 `test_el_almendron_companions.gd` (3, solo through the shell): both may ride, Tomás rides and says his line, Marisol rides with hers
- [x] 4.4 Re-pinned with dated comments: the reef's route rows and island hashes (with `la-tabla`)
- [x] 4.5 Reconciled 2026-12-12 with `la-red-fantasma` and `parajes-del-arrecife`: the car is the route's start (`route_starts`, `route_start_pois`) and the carrier waits by it; `starter_required` pinned; tests that travel to a reef use `ReefSamples.dressed`

## 5. After
- [ ] 5.1 The coast village and storm-key resort variants when those islands exist; the botija; the capture's generation side (`almendron_hundido` keeps the row off); a drawn car on the beach for the POI
