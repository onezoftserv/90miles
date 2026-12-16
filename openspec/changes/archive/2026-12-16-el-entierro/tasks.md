## 1. Data

- [x] 1.1 Add `scripts/world/entierro_tuning.gd` (no defaults) and `resources/entierro_tuning.tres` (piece `the_funeral`; washed-up band 6 to 14 tiles from the landing; grave within 6 tiles of a body ashore; grave ground beach, dune, scrub, hammock, casuarina; 12 spadefuls, one by hand, four with a digging tool; 2.5 s and 1.5 energy a spadeful; 5 tiles to stand by; +15 and −15; gulls after 180 s of the clock; first sight 8 tiles).
- [x] 1.2 Add `resources/set_pieces/the_funeral.tres` ("El entierro": text in Spanish and English, no filters, `once_per_run` false, `chance` 1, placement SHORELINE).
- [x] 1.3 Add the `grave` row to `resources/tool_verbs.tres` (capability DIG, its own hold of 2.5 s, the hand's, one use) and the prompt `dig_grave` and the lines `entierro_seen`, `entierro_buried`, `entierro_gulls`, `entierro_left` to `resources/hud_text.tres`.

## 2. The grave

- [x] 2.1 `scenes/structures/sepultura.tscn` and `sepultura.gd` (`Sepultura`, kind `grave`): made from the spawn payload (the companion's id, whether it draws the figure), synced `depth`, `gulls` and `closed`; its interactable (prompt `dig_grave`, target the companion's name, hold 2.5 s, tool kind `grave`), offered to a living player who can act, on land and not captive, while it is open.
- [x] 2.2 Its drawing: the figure lying greyed (when it draws one), the pit beside it once dug, three gulls circling while they have come, the mound once closed.
- [x] 2.3 `CoopSession`: the kind in `_spawn_entity` and `spawn_grave(npc_id, at, figure)` (host).

## 3. The keeper

- [x] 3.1 `scripts/world/entierro.gd` (`Entierro`): `furnish(session, built, journey_index)` on every island and every peer (a session child named `Entierro`); `SetPieceSites.allows`.
- [x] 3.2 Host: each step, for every dead companion with no funeral flag, its body's place: lost at sea, the shore cell (`shore_cell`, static); dead ashore with its body on this island, the grave cell (`grave_cell`, static); the flag, and the grave spawned.
- [x] 3.3 Host: a completed hold at an open grave digs (one by hand, four with the tool), takes the energy and closes it at 12: Ánimo to those within 5 tiles, the cross (`AnimoPlaces.raise_cross` with an epitaph), the body ashore taken away (`CompanionKeeper.lay_to_rest`), the `_enterrado` flag, the burial line on every peer.
- [x] 3.4 Host: the gulls' clock (180 s of island clock from the body's coming, never at night) and their −15 on the island with their line; `IslandRoutes.route_started` taking the last living players off with a grave open and no gulls: −15 to every living player of the run and the departure line.
- [x] 3.5 Every peer: the first sight of a washed-up body within 8 tiles, once, on its own screen; the lines by RPC with the name in its locale.
- [x] 3.6 `scenes/levels/sandbar_island.gd` furnishes it on every island; `CompanionKeeper.lay_to_rest(id)`.

## 4. Tests

- [x] 4.1 `test_el_entierro.gd`: the data loads; `shore_cell` and `grave_cell` on built islands (band, water beside, ground, nothing in the way, none on rock); the flag once per companion; the GUT hook; the dig by hand and with the tool (depth, energy, the tool's use), the work kept, two diggers; the close (Ánimo within 5 tiles only, the ceiling, the cross, the flag, the line); the gulls at 180 s, not at night, once; the departure; a capture costs nothing.
- [x] 4.2 `test_el_entierro_solo.gd`: 1 player, offline, through the shell: Marisol lost at sea washes up on the next island and is buried by hand; a death ashore (the body lying, its grave beside it, the body gone after); sailing away from an open grave; a capture that moves the party costs nothing.
- [x] 4.3 `test_el_entierro_net.gd`: host and client: a client's dig on both peers; the burial and its line on both; a joiner gets the grave with its work and gulls.

## 5. Docs and checks

- [x] 5.1 `docs/ISLANDS.md` (row 13: built as), `docs/CONTENT_MANIFEST.md` (`the_funeral`), `TASKS.md`.
- [x] 5.2 Import twice, smoke, the touched tests, then the whole GUT suite and the four Python tool suites.
- [x] 5.3 Bands: shipped journey, base against the change on the same seeds (careful 1 to 20, four players 1 to 10); record them in D10.
