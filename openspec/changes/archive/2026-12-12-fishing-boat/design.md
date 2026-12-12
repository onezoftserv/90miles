# Design: fishing-boat

## Shape

A night carrier off the beach that may not stop. Depends on the `dolphins` change for the SIGHTING starter, `RouteSighting`, the clock conditions and the placement rule. This change adds the route file, the chain row, the carrier roll in `IslandRoutes.start_for`, the boat's words, and nothing else.

## Decisions (each with its reason)

1. **Hours from the spec, not new ones.** escape-routes "Weather gating" already says signal-boat succeeds only in the first hour after dusk or the last before dawn. Data: an ANY_OF of two TIME_IN_PHASE conditions on the night (0–30 s and 270–300 s). The lamp shows in exactly those hours (the sighting reads the same conditions).
2. **The signal is a fire within 3 tiles** (`LIT_FIRE_NEARBY`, already interpreted). The fire-anywhere fogata can be lit by one player anywhere, so the route needs no teammate and no new item.
3. **No mirror.** The mirror's own text says it signals by day, and the spec puts the boat at night. A day boat for the mirror would need another time window and a second sighting rule; cheaper to leave it out and keep the mirror's `SIGNAL_DAY` for a later day route (tasks.md 4.2). Decided: no day boat here; a later day route can use the mirror.
4. **The boat may not stop: `success_chance` 0.6, read by the host.** Read for any route below 1 (the field existed and nothing read it). One answer per in-game hour, from a seed of the run seed, the route id and the hour (`IslandRoutes.carrier_stops`), so holding interact again cannot re-roll it, and the same run answers the same way. A refusal spends nothing; with two windows a night the expected wait is short. 0.6 because "may not stop" should be felt, but a solo player should not spend more than a night or two on it.
5. **The patrol's risk is real, not a die.** The fire is a real lit fire (smoke on `WorldEvents`, the patrol's smoke watch at night) and the route is `seen_at_launch`, so a hail in a lit cone is a spot that does not start (`LaunchSight`, `PatrolRoute.launch_seen`). `patrol_alert_chance` stays 0, so there is no hidden dice roll on top of a sighting the player can see coming.
6. **A sturdy borrowed boat.** Integrity 200 (the route doc's "repaired boat 200"), not beached on arrival, shark ×0.5 and squall damage ×0.5, no dump trigger (a decked boat does not throw people in a squall). Duration 60–75 s. The deck still draws as the raft's (art follow-up).
7. **Everyone in reach.** Capacity ALL within 6 tiles of the boat's spot: "Everyone" in §7.
8. **Found in its hour within 20 tiles.** A lamp at night is seen from farther than fins at dawn.
9. **Rolled on the reef, never guaranteed**, weight 1 beside binoculars-and-swim and the dolphins; the raft stays guaranteed.

## Reference games

`reference/` was cloned for this change. Ideas and structure only; nothing copied.

- **Brogue CE**, `RogueMain.c` `startLevel`: who comes along is decided by distance to the exit at the moment you leave. Borrowed for the capacity-all boarding radius.
- **DCSS**, `crawl-ref/source/dat/dlua/lm_timed.lua`, `TimedMarker`: an exit open only for a while. Borrowed: the boat passes in a window; changed: it passes twice a night, every night.
- **Shattered Pixel Dungeon**, `levels/features/LevelTransition.java`: an exit as a placed object. Borrowed: the boat's spot as the level's placed exit. Rejected: SPD exits always work; ours may refuse (the carrier's chance).
- **Don't Starve Together**, wiki pages *Campfire* and *Day-Night Cycle*: light at night is safety and also what is seen in the dark. Borrowed: the fire you need is the fire that gives you away. Rejected: anything from DST's boats and their numbers.

## Risks

- A seed whose roll refuses both of a night's hours leaves a solo player another 12 minutes; the raft is still there.
- The crossing deck draws the raft for a boat until it has art.
