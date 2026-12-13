# Design: el-acta

## Context

A whole-party capture plays `la_captura` (`CaptureScene`), whose outcome entry runs effects: the plea's release (`TRAVEL_NEXT_ISLAND`) or a return (`TRAVEL_PREVIOUS_ISLAND`, fire sources taken). Both reach `IslandTravel._relocate`, which loads the island again from the run seed for everyone. The new island's `CreatureSpawner` spawns its patrol as on any island: the boat's clock starts at 0, so its 20 s horizon warning starts at once and its lap follows. `islas-grandes`' landing grace (`landing_squad_grace_s`, 60 s of `island_age_s`) never runs on island 1 (`island_age_s` is INF there), and `IslandHistory.previous` of island 1 is island 1.

## Decisions

1. **The stand-off is the absence of the boats.** The spawner holds the island's PATROL rules ("<id>:<index>") in port for `PatrolData.capture_standoff_s` instead of spawning them; the boats that exist on an island where a second capture sets the party down leave (`PatrolRoute.to_port` frees the squad; the spawner frees the boat). No boat means no lap, no searchlight, no squad and no launch seen (`LaunchSight` finds no boat), on every peer, with no new synced state: the host's spawner frees and spawns, and the clients follow. When the time is up the rule spawns as on any island, so the boat starts its clock at 0 and is announced by its horizon warning. A rule held from the island's start rolls its chance and count then; a patrol's dice are its own stream (run seed and island), so drawing later gives the same boats. Boats that left come back as many as they were, unrolled, and as many of them sweep as swept (los-cuatro's sweepers).
2. **300 s, data.** About one night (the night phase is 300 s): long enough to rebuild a raft from what the party carries and leave, short enough that a party that settles in meets the boat again. `capture_standoff_s` is per patrol; 0 turns it off.
3. **The visit's acta is a run flag the host keeps.** `IslandTravel._relocate` (only a capture's restart or release calls it) sets `ya_hay_acta`; `travel` (a crossing's landing) and `crossing_ended` (the party left by sea, the cutter's catch included) clear it. `la_captura` reads it with an ordinary FLAG_SET condition, so the rule is data: the staying outcome (priority 2) sits under the plea's release (now 3) and over the car's return (1) and the plain return (0).
4. **An outcome that travels nowhere sets the party down.** `CaptureScene._finish` checks the outcome's effects (`CaptureScene.travels`); with no travel it frees the captives, then sends `release_here` (every peer lands every living player on the island's landing cells through `IslandArrival`, the host sends the patrol to port), and only then `end_scene`, so no `IslandTravel.check` ever sees everyone held and nobody playing (which on the last island would read as the landing at mile 90). A missing outcome entry now does the same instead of leaving the party held.
5. **The island stays as it is.** No reload: the raft site keeps its deposits and progress, fires keep burning, pick-ups stay. That is the point: a second capture costs the fire sources and the scene's time, never the work.
6. **The port line goes in every outcome**, before its formal act, so the player hears why the sea is empty afterwards.

## Reference games

- **Don't Starve Together, [Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST) (hound waves)** — borrowed: a timed threat goes quiet for a known stretch after it strikes, and is announced again before it returns. Here the stand-off, then the boat's own horizon warning.
- **DST, [Krampus/DST](https://dontstarve.wiki.gg/wiki/Krampus/DST)** — rejected, as `docs/REFERENCE_DST.md` already does: a hidden counter that escalates the punishment. Nothing here counts captures across the run.
- **DCSS, `abyss.cc` `banished()`** — borrowed: a setback has a floor. Banished again while already at the Abyss's last level, the player is moved within it (`abyss_teleport`) instead of deeper. Here a second capture on one visit sets the party down where it is instead of a further island back.
- **Shattered Pixel Dungeon, `Guard.java` `chain()` and `chainsUsed`** — borrowed: a prison guard's pull happens once per guard and is remembered (saved in its bundle); after it the guard only fights. Here Rodríguez's return happens once per visit, remembered by the visit's acta.
- **Brogue CE, `Movement.c` `freeCaptive()`** — noted, not changed: freeing a captive is a deliberate act by a free ally, which the game already has (a 1 s hold). The run bot still never frees a captive, so its four-player capture counts stay pessimistic.
- **Rejected: a third capture ends the run (`devuelto`, "pa' Mariel").** It turns a pacing problem into a loss and would end four-player runs on the sandbar.
- **Rejected: the second capture releases at the next island.** After a return, each further capture would move the party one island on with no crossing, a chain forward that skips crossings and their bosses.

## Risks

- A party that is caught, rebuilds within the stand-off and leaves by day meets no boat at all on that island. That is the intent; the capture already cost the raft, the fire sources and an island back.
- A second capture on one visit costs little. The visit's acta lasts only until the party leaves; the next island's patrol is at full strength.
