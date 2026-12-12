# Tasks: fishing-boat

Built on 2026-12-11 in the shared checkout, after `dolphins` (same checkout; it needs that change's SIGHTING starter).

## 1. Data
- [x] 1.1 `game/resources/routes/fishing_boat.tres` (the two night hours, a fire within 3 tiles, capacity all, `seen_at_launch`, BOAT 200, not kept, shark ×0.5, squall ×0.5, `success_chance` 0.6)
- [x] 1.2 `reef_traps.tres`: a `fishing_boat` row (weight 1, with a hint)
- [x] 1.3 `crossing_text.tres` vessel name "Barco"; `hud_text.tres` `route_fishing_boat`, `climb_aboard.boat`, `tie_down.boat`, `untie.boat`

## 2. Code
- [x] 2.1 `IslandRoutes.start_for`: a carrier below `success_chance` 1 is asked once an in-game hour (`ask_key`), answered by `carrier_stops` (seeded by run seed, route and hour); a refusal emits `carrier_passed` and spends nothing
- [x] 2.2 `RouteSighting` draws a hull with a lamp for any vessel other than the pod

## 3. Tests
- [x] 3.1 `test_fishing_boat_route_solo.gd` (8, exactly 1 player offline): data, the reef roll, the two hours, no fire no signal, one answer an hour, the roll near its chance and fixed per hour, a patrol light on the hail is a spot, and through the shell: hailed with a real fire and landed on the coast cay with the boat not beached
- [x] 3.2 `test_route_sightings_net.gd` (host and client): the boat placed at the same cell on both peers, apart from the pod
- [x] 3.3 Re-pinned with a comment: `test_vessel_prompts.gd` (the boat has its own words now; the wordless vessel is the turtle)

## 4. After
- [ ] 4.1 A boat on the crossing (deck art) and a lamp sprite at the sighting
- [x] 4.2 Decided: no day boat for the mirror in this change; the mirror keeps `SIGNAL_DAY` for a later day route.
- [x] 4.3 Ramón as the sandbar's carrier, and the chain row's `chance` (`la-esperanza`, 2026-12-12: the sandbar's own row at 0.3; the reef row keeps 1)
