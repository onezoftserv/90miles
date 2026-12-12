# Tasks: el-nido

Built on 2026-12-12 in the shared checkout, after `turtle-route` and `deriva-a-la-vista` (PR #172).

## 1. Data
- [x] 1.1 `RouteData` group "Nest" (`nest_item_id`, `nest_count`, `nest_hold_s`, `nest_chance`), `has_nest()`, and `nest_item_id` as an item reference
- [x] 1.2 `turtle.tres`: a nest of 4 `turtle_eggs`, dug in 4 s, on 60% of her islands
- [x] 1.3 `items/turtle_eggs.tres` (raw: hunger +8, 20% upset stomach, `cooks_into` the roasted form) and `items/turtle_eggs_cooked.tres` (hunger +15); both "carne" in `caldero.tres`
- [x] 1.4 `reef_traps.tres`: the `turtle` row's `chance = 0.7` (the ghost net)
- [x] 1.5 `hud_text.tres`: `nest_turtle` and `spurned_turtle`

## 2. Code
- [x] 2.1 `PoiPlacer._roll_routes` reads `ChainRouteEntryData.chance` through `PoiPlacer.carrier_here` (own dice; a failed net hands the slot on)
- [x] 2.2 `TurtleNest` (scripts/routes/turtle_nest.gd): the hold, the prompt, dug on this peer, drawn from its sheet
- [x] 2.3 `IslandRoutes`: `place_nests`, `nest_seed`, `nest_avoid`, `nest_rolls`, `nest_cell`; the host's dig lays the eggs and spurns the carrier; `receive_nest` to every client and to a joiner in `send_progress`; `nest_dug` signal
- [x] 2.4 `RouteSighting.spurned`: her refusal prompt at every stage, using her does nothing, `ready_to_ride` false
- [x] 2.5 `SandbarIsland.furnish` lays the nests after the sightings

## 3. Art
- [x] 3.1 `structures/turtle_nest.png` (mound, dug pit) from `tools/art/fixes/structures/turtle_nest.png` via `structure_sheets.json`, in `StructureArtData.stills`
- [x] 3.2 Icons `turtle_eggs.png`, `turtle_eggs_cooked.png` via `item_icons.json` (the python recipe pin 104 -> 106, dated); License.txt entries

## 4. Tests
- [x] 4.1 `test_el_nido_solo.gd` (8, exactly 1 player offline): data, the reef row's seeded 70%, a failed net hands the slot on, the real reef keeps the raft and its count, the nest in dry sand near Vieja, dig by a real hold and she refuses for good, eat raw, cook in the pot
- [x] 4.2 `test_el_nido_net.gd` (host and clients): the nest at the same cell, the dig and the eggs reach a client and a joiner, the host refuses the client's ride
- [x] 4.3 Turtle, route, reef, item, icon and food test files run one at a time (no pins moved)

## 5. After
- [ ] 5.1 The ghost net as a generator POI forced by `starter_poi_id` once that step exists (design.md D5)
