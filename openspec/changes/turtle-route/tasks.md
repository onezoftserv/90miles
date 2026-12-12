# Tasks: turtle-route

Built on 2026-12-12 in the shared checkout, after `dolphins` and `fishing-boat` (it needs their SIGHTING starter).

## 1. Data
- [x] 1.1 `RouteData` "Carrier care" fields (`free_hold_s`, `free_tool_kind`, `feed_item_id`, `feed_count`), `needs_care()`, and `feed_item_id` as an item reference
- [x] 1.2 `game/resources/routes/turtle.tres` (SIGHTING `vieja`, free 8 s, 3 raw fish, FIXED 2 within 3 tiles, TURTLE 80 not kept, 70–90 s, squall ×0.5, dumps on shark and squall)
- [x] 1.3 `reef_traps.tres`: a `turtle` row (weight 1, with a hint); the raft stays guaranteed
- [x] 1.4 `tool_verbs.tres`: a blade cuts the net (`net`, CUT_NET, ×0.375, wear 1, `cut_net`)
- [x] 1.5 `hud_text.tres`: `route_turtle`, `free_turtle`, `cut_net`, `feed_turtle`, and `climb_aboard.turtle`, `tie_down.turtle`, `untie.turtle`; `crossing_text.tres` vessel name "Tortuga"

## 2. Code
- [x] 2.1 `RouteSighting` stages (FREE, FEED, RIDE, GONE): hold, prompt and tool kind per stage; feeding offered only to a player with the item; the host's use frees, feeds or starts; a placeholder shell in a net
- [x] 2.2 `IslandRoutes`: `carrier_ready` in `start_for`, `share_care` / `receive_care`, the care sent to a joiner in `send_progress`, gone on every peer in `_depart`, discovery by sight for a SIGHTING route with no conditions

## 3. Tests
- [x] 3.1 `test_turtle_route_solo.gd` (7, exactly 1 player offline): data, the reef roll, placed and found by sight, freed by hand and quicker with a knife (real holds), fed three fish then ridden alone and gone, she dives on a shark and a squall and a tied rider holds on, and through the shell: freed, fed, ridden and landed on the coast cay
- [x] 3.2 `test_turtle_route_net.gd` (host and clients): the care reaches a client and a joiner; three beside her, two ride, the third stays, she is gone for everyone
- [x] 3.3 Re-pinned with a comment: `test_vessel_prompts.gd` (the turtle has her own words; the wordless vessel is the dolphin pod), the reef's route rows (`test_reef_traps_data`, `test_island_pois`, `test_island_generator_solo`) and the three reef hashes (`test_island_layout_writer`, `test_island_zones`, `test_reef_growth`)

## 4. After
- [ ] 4.1 Turtle art: Vieja at the sighting and on the crossing (the deck draws as the raft's)
- [ ] 4.2 The turtle nest set piece: taking the eggs sets a run flag that keeps Vieja from carrying anyone (no turtle nest exists in content yet)
- [ ] 4.3 The ghost net as a reef POI with its 70% chance, once the generator forces a rolled route's starter POI
- [x] 4.4 Decided: she dives on a shark or a squall in the crossing, not on a patrol or a noise before launch (design.md D5).
