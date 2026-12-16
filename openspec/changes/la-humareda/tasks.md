## 1. Data

- [x] 1.1 Add `resources/set_pieces/others_fire.tres` ("La humareda": text in Spanish and English, families [0, 1, 2, 3, 4], `min_island` 2, `chance` 0.2, once a run, `placement` POINT).
- [x] 1.2 Add `scripts/world/humareda_tuning.gd` (no defaults) and `resources/humareda_tuning.tres` (piece `others_fire`, flag `set_piece:others_fire:lit`, light 30 to 90 s, burn 420 s, sea 2 tiles, draw at 45 s, window past 12 tiles).
- [x] 1.3 Add the seven lines to `resources/hud_text.tres` (the smoke to the north, south, east and west; the guard busy; the guard watching the sea again; out before it was seen).

## 2. Set pieces read by family

- [x] 2.1 Add `SetPieceSites.fits_family(piece, family)`: the piece's families (an empty list, any), ids and bands not read.

## 3. The patrol keeps its dock point

- [x] 3.1 `PatrolRoute` keeps the point it docked for (`dock_point_px()`) beside its cause (`dock_cause()`), set in `_dock`.

## 4. The keeper

- [x] 4.1 `scripts/world/humareda.gd` (`Humareda`): `furnish(session, family, size, site, index)` on every peer when the piece fits the island's family and its roll holds (the run flag is read by the host at the moment, never here); a session child named `Humareda`.
- [x] 4.2 Host: the moment on its own dice (30 to 90 s), waiting while nobody is on the island and while a squall would put it out; nothing lit when the run flag says it was lit on an earlier island; the far point (`far_point`: fire-placeable, no roof, within 2 tiles of the open sea, farthest from the players and the raft site, reading order on a tie); the fire spawned lit with its 420 s burn; the run flag; the lit line on every peer with the compass point from each player's place.
- [x] 4.3 Host: the draw at 45 s (`InformerKeeper.hurry`) while it burns and no boat docked for it; the unseen line when it goes out before any dock.
- [x] 4.4 Host: the window (`busy`) while a boat's squad is out with cause `smoke` and its dock point on the fire; its two lines on every peer; `hides_launch(point)` on every peer.
- [x] 4.5 RPCs to clients (`receive_lit`, `receive_busy`, `receive_unseen`) and the joiner's state (`receive_state`) after `join_state_sent`, with no line.
- [x] 4.6 `scenes/levels/sandbar_island.gd` furnishes it after the creatures, never off the graph.

## 5. The launch watch

- [x] 5.1 `LaunchSight.seen_in` asks the session's `Humareda` node (by name, `hides_launch`) before any boat, so the launch, the prompt, the objective row and the stay clock read the window.

## 6. Tests

- [x] 6.1 `test_la_humareda.gd`: the data loads; the roll rate over 2,000 seeds and never at seed 0; the family reading (coast cay, sandbar and reef fit; lighthouse and storm key do not); once a run (the keeper stands, the host lights nothing); the far point on a built coast cay; the moment waits with nobody on the island and through a squall; the fire lit, its burn and the flag; the compass word; the draw; the unseen line; the window opens for a dock on the fire and not for another; `LaunchSight` hides a far launch and sees a near one; the window closes with the squad back; nothing of the island moves.
- [x] 6.2 `test_la_humareda_solo.gd`: 1 player, offline, through the shell on the coast cay: the fire lit with its line; put out unseen with its line and no dock; the launch in the window starts the raft route.
- [x] 6.3 `test_la_humareda_net.gd`: host and client: the client reads the lit line and has the point; the window reaches the client and its prompt agrees; a client's put-out; a joiner gets the state and no line.

## 7. Docs and checks

- [x] 7.1 `docs/ISLANDS.md` (row 4 and §"Set pieces": built as), `docs/CONTENT_MANIFEST.md` (`others_fire`), `TASKS.md`.
- [x] 7.2 Import twice, smoke, the touched tests, then the whole GUT suite and the four Python tool suites.
- [x] 7.3 Bands: shipped journey, main against the change on the same seeds (careful 1 to 20, four players 1 to 10), with the runs that met the fire listed; record them in D6.
- [x] 7.4 The run bot steps the keeper and burns its fire down with its own (its tree is paused, as for the drone and the contest), noting each change with `--events`; it never puts the fire out.
