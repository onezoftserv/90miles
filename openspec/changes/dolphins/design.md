# Design: dolphins

## Shape

A dawn-only carrier off the beach. Everything that decides is data: the route's `requirements` (DAY_PHASE_IS dawn, WEATHER_IS_CLEAR), `rider_requirements` (energy ≥ 75), `discover_conditions` and `reveal_radius_tiles`, the crossing profile (`riders_swim`, `swim_drain_multiplier` 0.2, `shark_multiplier` 0). The code adds one starter kind (SIGHTING), one node class (`RouteSighting`), two condition kinds that were never interpreted, and a placement rule.

## Decisions (each with its reason)

1. **A new starter kind instead of a POI.** `StarterKind.POI` expects a `pois/` entry and the generator's starter-POI forcing (`ChainRouteEntryData.starter_poi_id`) is not built. A pod is not a place on the island; it is a moment off its beach. SIGHTING needs no content folder (`get_reference_fields` returns none for it), so no POI file, no generator change and no island hash change beyond the route line.
2. **Placed by the raft site.** The pod sits on the water cell touching land nearest the raft site (the solo spawn on a layout without one), reading order breaking ties, so it is on every island the same way on every peer and close to where the party already works. A second sighting keeps 4 cells away (the fishing boat).
3. **The window is the route's own requirements.** `RouteSighting.showing` reads only the clock and weather conditions of `requirements` (an ANY_OF of only such counts). No second "phase" field that could disagree with the host's check. The host still checks every requirement at start.
4. **Dawn only (60 s of real time) and clear weather.** `docs/CHARACTERS.md` "The dolphin pod": appears at dawn in clear weather. 60 s is a tight window, which is the route's whole risk ("timing only"); missing it means waiting the 12-minute day.
5. **Found by being near it at dawn.** `reveal_radius_tiles` 12 (the view is 40×22 tiles; 12 is "on the beach by it"). Discovery is checked every second on the host because the window opens with the clock, not with an event.
6. **Riders: per swimmer, energy ≥ 75, within 6 tiles of the pod.** With drain 0.2 a 60 s crossing costs 36 energy and the longest one (120 s, the final crossing) 72, so nobody who boards at 75 can drown from the drain alone. A tired player stays with the other routes, which keeps "Everyone, swimming" honest without a free ride.
7. **No shark (`shark_multiplier` 0).** "Swimming inside the pod keeps sharks away for one crossing" (`docs/CHARACTERS.md`). Rocks and debris still roll, so the crossing is played, not skipped.
8. **Rolled on the reef, never guaranteed.** One row of weight 1 beside binoculars-and-swim; the raft stays the guarantee (escape-routes "Rolled routes are never the guarantee"). The reef's `route_count` stays (2, 3). Binoculars-and-swim now rolls less often; that is the point (islands roll different ways out).
9. **Handmade islands unchanged.** Their route lists are pinned by many tests and the docs do not give them the dolphins.
10. **Placeholder art drawn in code.** No pack has a dolphin; three outlined fins are drawn in `_draw` (client-side only). A real sprite is a follow-up (tasks.md).

## Reference games

`reference/` was cloned for this change (`./tools/clone_references.sh`). Ideas and structure only; nothing copied.

- **DCSS**, `crawl-ref/source/dat/dlua/lm_timed.lua`, `TimedMarker:new` / `TimedMarker:timeout`: a level exit (a timed portal) that is only open for a while and then is gone. Borrowed: an exit you can miss, with no penalty but the wait. Changed: ours reopens every dawn instead of closing for good.
- **Shattered Pixel Dungeon**, `levels/features/LevelTransition.java`: exits are objects placed on the level with a destination, used by standing on them. Borrowed: the pod as a placed exit object the level owns. Rejected: a fixed tile; ours is placed by a rule beside the raft site.
- **Brogue CE**, `RogueMain.c` `startLevel`: allies near the stairs follow the player to the next level, by their distance to the stairs. Borrowed: riders are whoever stands within the boarding radius of the pod (as the raft already does).
- **Don't Starve Together**, wiki pages *Day-Night Cycle* and *Ocean/DST*: segment-based time, with things that happen only in one segment, and a sea that is dangerous to cross without a boat. Borrowed: an action open only in one part of the day. Rejected: anything from DST's sea creatures (no data, names or numbers).

## Risks

- Dawn is short: a party working at the far end of the island can miss it several days in a row. The pod sits by the raft site, where the party gathers.
- `DAY_PHASE_IS` and `TIME_IN_PHASE` now evaluate. No content used them before (checked by grep), so nothing else changes.
