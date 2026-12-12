# Design: la-esperanza

## Context

- The fishing boat (`fishing-boat`, archived 2026-12-12) is a SIGHTING route. Its lamp shows off the beach in the first hour of the night (20:00, 420–450 s after dawn) and the last before dawn (05:00, 690–720 s). A hail needs a lit fire within 3 tiles of the hailer. The host answers once per in-game hour with a draw seeded by the run seed, the route and the hour (`success_chance` 0.6, `IslandRoutes.carrier_stops`). A boat that stops takes everyone within 6 tiles, and the boat is not beached on arrival.
- Only the reef chain offers the boat. Its row (`reef_traps.tres`) has no `chance`, so a reef that picks the row always has the boat.
- The sandbar is drawn (`sandbar.tres`) and offers `route_ids` = raft and binoculars-and-swim. Since `los-parajes`, a run with a seed other than 0 dresses the sandbar from the run seed. That dressed layout carries an island hash (`IslandSource.hash_of`), which every peer compares; a client that differs builds the host's island from its text.
- el-nido already rolls a row's `chance` with dice of its own (`PoiPlacer.carrier_here`: the SHA-256 of a seed and the route id), so the route picks never move.
- A run starts at dawn, and night begins at 420 s. The careful solo bot leaves the sandbar at about 500–560 s (main 45b8f4dc, seed 39: 500 s). A player who waits for the dark to launch is on the beach in the boat's first hour anyway.

## Goals / Non-goals

- Goals: the sandbar's third route from docs/ISLANDS.md, data-driven, the same on every peer with nothing sent. The player who hails a boat that goes past is told.
- Non-goals:
  - Ramón's memory of the trip on the first reef (task 4.1).
  - The coast cay's "Ramón's cove" quest route (4.2).
  - A day boat for the mirror (fishing-boat 4.2 decided against it).
  - A chance on the reef row (the reef keeps the boat whenever the row is picked, as `fishing-boat` decided).

## Decisions

### D1. Drawn islands get rows, rolled from the island hash
`IslandLayoutData.route_rows` reuses `ChainRouteEntryData`, the chain's row type. Its `chance` field and its "Ramón 0.3" comment were made for this, so no new data type is needed.

`IslandRoutes.offered_ids(layout)` returns `route_ids`, then each row whose `PoiPlacer.carrier_here(row, seed)` passes, where `seed` is the first 15 hex digits of the island hash.

- **Why the hash and not the run seed from the world state.** A client builds the first island as drawn before it hears the seed, then builds the host's island again when the hashes differ (`IslandTravel.follow`). The hash is part of the island itself: any two peers holding the same island roll the same way, including a client that parsed the host's text, and including the moment of its first build.
- **The island as drawn has no hash and rolls nothing.** Run seed 0, the drawn layout and the many test copies that `duplicate()` the sandbar keep exactly their `route_ids`. Tests that list `fishing_boat` themselves see no change.
- **A row already in `route_ids` is skipped.** It is never offered twice.

### D2. Ramón carries it, by name
The row's `starter_npc_id` is `ramon`, which no code read before. `IslandRoutes.setup(..., rows)` turns it into `carriers[route_id]`. The only reader for now is the refusal a hailer hears when the boat goes past (D3). Ramón stays an NPC of the first reef (`ramon.tres`, the lobster traps), and his boat is the one that passes the sandbar at night. That fits his own line about minding his traps if the patrol boat asks.

### D3. The hailer hears that the boat went past, by name
`rutas-claras` (PR #205) already tells a refused hail: in `start_for`, where `carrier_passed` is emitted, the host refuses the hailer with `RouteRefusal.PASSED` ("El barco siguió de largo.") or `ASKED` for a second hail in the same hour. It sends the refusal to the hailer's peer alone, and that peer's HUD shows it on its own notice row with the refusal sound.

- **What this change adds.** `IslandRoutes.passed_reason` puts the island's carrier NPC in the refusal's id when its row names one. `RouteRefusal.line` then reads `route_passed_by` with his name: "Ramón siguió de largo. ¿No te vio, o no quiso?" A boat with no name, such as the reef's, keeps the plain line, and so does an id that names no NPC.
- **Why not a bubble of its own.** The first build had the hailer say it in a speech bubble, through its own host-to-peer RPC (`receive_passed`). Once rutas-claras landed, the same hail would have been answered twice, by the bubble and by the notice row. One answer in one place is clearer, and the refusal row is already private to the hailer.
- **The voice.** The line says "te" to match every other line on the row ("Sin candela al lado no te ven."). Ramón's whole line fits one row of the notice in both languages.
- **A second hail in the same hour** reads rutas-claras' "Ya siguió de largo. Prueba en otra hora.", which is true: the boat is gone.

### D4. Placement and art are the reefs'
The boat stands on the shore water nearest the raft site (`place_sightings`), drawn by `RouteSightingLook`'s boat with its lamp. On the sandbar that puts it on the inner curve, by the build site. No new art, prompt or crossing text.

## Reference games

- **Shattered Pixel Dungeon:** `Ghost.Quest.spawn` (actors/mobs/npcs/Ghost.java) puts the sad ghost on one sewer depth, by a die that grows likelier with each depth, at most once a run.
  - Borrowed: an NPC's quest or service is there on some runs and not others, decided when the level is made, so a run's map has something the last one lacked.
  - Rejected: the rising odds that make sure it appears by the last sewer depth. The boat is a bonus on top of the raft, never a guarantee. A run without it loses nothing a route needs.
- **DCSS:** a vault's `CHANCE:` line (docs/develop/levels/syntax.txt, dat/des/builder/decor.des) places a handmade map on a level with a percentage chance.
  - Borrowed: a drawn piece that is rolled per game, written as data beside the map it belongs to. The sandbar's row lives in `sandbar.tres` beside its `route_ids`.
- **Brogue CE:** `addMachines` (src/brogue/Architect.c) paces reward rooms against the depth so a game gets about one every few levels.
  - Rejected: pacing across islands. Each run's sandbar rolls once at 30% (docs/ISLANDS.md), independent of anything else.
- **DST:** characters say short lines of their own when an action does not work (wiki: Quotes; Wilson/Quotes/Don't Starve Together, read only for how the lines are structured).
  - Borrowed: the failure is told by the player character in their own voice, over their head, instead of a system message.
  - Our line is our own Cuban Spanish, and only the hailer sees it.

## Risks / Trade-offs

- Pressing beside both the raft and the boat's lamp picks the nearest (`InteractionPicker`). The prompt names the boat, and a hail without a fire does nothing, as on the reefs.
- A fire by the raft draws the patrol (the route says so). Lighting one for the boat is a real gamble on the sandbar's 3-minute patrol.
- The island hash changes whenever the dressing changes (a new paraje). Which runs have the boat then changes too. No test pins a particular seed's roll: the tests search for one, or use stand-in hashes.
