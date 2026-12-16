# Design: el-almendron-flotante

## Decisions

- **A granted carrier, not a structure.** `el-almendron` decided against a second build-site structure for the car; the route's own tended carrier already floats, takes care steps, syncs them and carries everyone. So the beached car is that carrier, offered on the next island by `IslandRoutes.grant` (las-nasas: every client is told with the cell, and a joiner hears it in `send_progress`) and given its care by `share_care`. *Rejected:* `almendron_flotante` as a build site on the next island (a second raft-like site the island, the writer and the crossing would all have to learn).
- **What the car keeps.** It is freed and has every care step in but the last, the fuel: GAME_DESIGN's "a fuel jug per crossing". The rule is generic (`beached_on_arrival`: every step but the last), so another tended carrier could beach the same way, but only the almendrón turns it on.
- **One jug on the island.** The next island may hold no fuel at all, and GAME_DESIGN promises that one player can finish the car alone, so one unit of the last step's item (one fuel jug) is laid as a route find, on a stream of its own so it never takes the cell of the island's first find. The jug is still contested: the lamp, the generator and the chismosa want it too.
- **Where it floats.** On the shore water nearest the raft site (the solo spawn on an island with none), clear of the island's other carriers, as any granted carrier: the landing is where the car came in.
- **What beaches nothing.** A car that sank (`broken`, integrity 0: `almendron_hundido`), a car carried past the island by the current, a capture's landing (restart or release), an island that already offers its own almendrón (its own car stands), and the journey's last island (the grant refuses a route it does not offer).
- **Integrity.** A new crossing starts at the route's integrity (160), as every tended carrier's does; the car's wear at sea is not carried over. *Rejected:* carrying the integrity over (no carrier keeps one today, and it would need a crossing field of its own).

## Reference games

- Don't Starve Together (wiki page "Boat"): a boat stays where it was moored and is sailed again. Borrowed: the vessel that brought you is there to take you on.
- Raft (Redbeet Interactive, wiki page "Engine"): an engine that runs while fuel is fed to it. Borrowed only as the idea that the machine is built once and fuelled every trip.
