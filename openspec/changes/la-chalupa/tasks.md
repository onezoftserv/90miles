## 1. Data

- [x] 1.1 `set_pieces/patrol_dinghy.tres` (families [0..4], min_island 2, chance 0.5, POINT, its text) and `chalupa_tuning.tres` with `scripts/world/chalupa_tuning.gd` (piece, route, flag, alone tiles)
- [x] 1.2 `RouteData.carrier_leaves` and `RouteData.guard_radius_tiles`; `routes/chalupa.tres` (SIGHTING, FIXED 4, radius 5, not seen at launch, BOAT 120, 75–90 s, sharks 0.75, start effects: the flag, the page)
- [x] 1.3 `items/bitacora_guardia.tres`: LOGBOOK, NEXT_UNREAD, four handwritten entries in formal Spanish and English, +10 Ánimo first read (as every found text), weight 0.1, READ use
- [x] 1.4 HUD text: the prompt verb and label, `chalupa_sola_n/s/e/w`, `chalupa_vuelve`, the flag line; two arrival lines in `survivor_one_liners.tres`
- [x] 1.5 `beat_la_captura.tres`: the dinghy's `open` state (5), the refusal `outcome` (4), the plea's release needs no theft, the letter's "no plea" reads the theft

## 2. Routes and the boat

- [x] 2.1 `IslandRoutes.leaves_with_riders` reads `carrier_leaves`; `RouteSighting` is disabled while a shore soldier stands within `guard_radius_tiles`
- [x] 2.2 `SightingArt.drawn_elsewhere` (art data names `chalupa`); the carrier draws nothing
- [x] 2.3 `Creature.dinghy_stolen` (synced with the squad's fields); `SquadLook` draws no stolen dinghy
- [x] 2.4 `PatrolRoute.lose_dinghy`: the squad heads back, goes aboard with no row, no more landings or sweeps that stay

## 3. The keeper

- [x] 3.1 `scripts/world/chalupa.gd`: furnish (fits_family, the roll), setup, `of`; furnished in `SandbarIsland` after the creatures, never off the graph
- [x] 3.2 Host step: the dinghy left alone (the flag read at the moment, 10 tiles, a player on the island) grants the route and says where it lies; the squad going back takes the carrier away and says so; once a stay
- [x] 3.3 The theft: `route_started` frees captive riders and tells the boat (`lose_dinghy`)
- [x] 3.4 Clients and joiners: `receive_alone`, `receive_back`, `receive_state` (no line), host-only messages

## 4. Art

- [x] 4.1 The logbook page's 16×16 icon by hand (`tools/art/fixes/items/bitacora_guardia.png`), `item_icons.json`, built into `assets/art/items/`, both `License.txt`, the icon count

## 5. Tests

- [x] 5.1 `test_la_chalupa.gd`: data; roll rate and families; the moment (not near, left alone, a player needed, once a stay, once a run); the guard radius; the carrier's going; the theft (flag, page, full bag, captive freed, raft left); the boat (no look, heads back, no row, no second landing, no sweep); the capture scene (the opening, no plea, the letter, a second acta, the almendrón, plural)
- [x] 5.2 `test_la_chalupa_solo.gd`: one offline player through the shell: left alone, steals it, lands on the next island with the page; captured later and remembered
- [x] 5.3 `test_la_chalupa_net.gd`: host and client (both read the line from their places, the client steals it, the captive teammate freed, the boat's dinghy gone on both), a joiner while it waits, a soldier on the client's screen

## 6. Docs, bot and checks

- [x] 6.1 `docs/ISLANDS.md` (row 3 and §"Set pieces"), `docs/ITEMS.md` (the logbook row), `docs/CONTENT_MANIFEST.md`, `TASKS.md`
- [x] 6.2 `tests/helpers/run_bot.gd` steps the keeper and logs its events; bands measured, main against this
- [ ] 6.3 Import twice, smoke, the full GUT suite, the Python tool suites, `openspec validate la-chalupa`
