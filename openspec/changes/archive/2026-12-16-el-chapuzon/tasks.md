## 1. Data

- [x] 1.1 `scripts/world/chapuzon_tuning.gd` (no defaults) and `resources/chapuzon_tuning.tres`: piece `patrol_stops`; flags `set_piece:patrol_stops:anclada` and `set_piece:patrol_stops:robada`; latest anchor 240 s of the day clock (14:00); crew radii 3.0, 2.5, 2.0 tiles (then 1.0); crew speed 0.6 tiles/s; crew sight 3.5 tiles; stern 2.5 tiles behind the centre; grab reach 1.5 tiles; hold 2 s.
- [x] 1.2 `resources/set_pieces/patrol_stops.tres` ("La lancha anclada": Spanish and English text, families [0..4], `min_island` 2, chance 0.25, `once_per_run` true, contents a flare and a life vest).
- [x] 1.3 HUD lines `chapuzon_anchor`, `chapuzon_seen`, `chapuzon_taken`, `chapuzon_full`, `chapuzon_over`, `chapuzon_missing` and the prompt `rob_boat` (verb and label) in `hud_text.tres`.

## 2. The boat at anchor

- [x] 2.1 `PatrolRoute.State.ANCHORED` (appended), in sight, not an alert; `anchor()`, `weigh_anchor()`, `anchored()`, `crew_alarm(body)`.
- [x] 2.2 The tick: anchored, it holds its place, its clock stands, no sweep, no water watch; smoke, noise, a seen launch and the alarm weigh the anchor first (`_respond`, `_raise`, `launch_seen`); a squall to port.
- [x] 2.3 The danger music reads it as the lap; the motor's swell is silent; every other reader of the state checked.

## 3. The keeper

- [x] 3.1 `scripts/world/chapuzon.gd` (`Chapuzon`): furnished by `SandbarIsland` after the creatures where the piece stands (family, island, dice), a session child at one path on every peer.
- [x] 3.2 Host: the moment (D2), the flag read and set then, the boat anchored, the circles fitted to the water (D4), the stern point, the anchor sent to every client and the line.
- [x] 3.3 Every peer: `swimmer_px(i, clock_s)` from the anchor and the shared island clock; drawing only while the boat's state is ANCHORED.
- [x] 3.4 Host: the crew's sight each step (D5): the alarm, the spot with cause `crew`, the shout.
- [x] 3.5 `ChapuzonGrab` at the stern: offered by `can_rob` (D6); the host's take, all or nothing, the flag, the robbed state to every peer, the lines; the refusal to the holder.
- [x] 3.6 Host: dusk weighs the anchor and tells the line (robbed or not); any other end draws nothing more.
- [x] 3.7 Joiners: the anchor (while it holds) and the robbed state with the join state; the host check reads the connection first.

## 4. The look

- [x] 4.1 `ChapuzonView`: the swimmers, soldier looks in the SWIM pose with the ripple ring, facing along their circles, only while anchored.

## 5. The run bot

- [x] 5.1 `tests/helpers/run_bot.gd` steps the keeper and notes the anchor.

## 6. Tests

- [x] 6.1 `test_el_chapuzon.gd`: the data; the stand rule (families, island 2, dice, seed 0, off the graph); the moment (lap, by day, before 14:00, no squad ashore, a player there, once a run); the boat at anchor (place, clock, no water watch, no sweep, smoke, noise, launch and squall wake it, resumes its lap); the circles on water and their fallback; the swimmers' places; the crew's sight (visible, hidden, diving, captive, range); the alarm and its spot; the theft (reach, surface only, all or nothing, the flag, once); dusk and its two lines.
- [x] 6.2 `test_el_chapuzon_solo.gd`: 1 player, offline, through the shell on the coast cay: the anchor and its line; dive to the stern and rob it unseen; seen at the surface and chased; dusk.
- [x] 6.3 `test_el_chapuzon_net.gd`: host and client: both place the crew alike; a client's theft on both peers; a joiner finds it anchored and robbed.

## 7. Docs and checks

- [x] 7.1 `docs/ISLANDS.md` (row 14: built as), `docs/CONTENT_MANIFEST.md` (`patrol_stops`), `TASKS.md`.
- [x] 7.2 Import twice, smoke, the touched tests, then the whole GUT suite and the four Python tool suites.
- [x] 7.3 Bands: shipped journey, base against the change on the same seeds (careful 1 to 20, four players 1 to 10); record them in D10.
