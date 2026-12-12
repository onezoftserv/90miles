# Design: deriva-a-la-vista

## Shape

- **Drift mode.** `CrossingDrift.mode_of(crossing)` holds the reasoning that `rate` had: no current, wrong wind in a set sail, nobody aboard (pushed), a navigator aboard (held), else steered. `rate_of(mode, route)` turns a mode into tiles per second the same way on every peer. The host's `step` sets `mode` (and `held_at_s` when it turns to held), and `Crossing.advance` marks the state dirty when the mode changed. `play_state` adds `"drift_mode"`; `apply_play` reads it (`read_mode`, ints in range only) before the offset. A client's `_process` calls `drift.extrapolate` beside `steer.extrapolate`.
- **The look.** `CrossingArt.drift_shift_px` is the offset in px wrapped at 64 (the scroll's wrap). `CrossingSea` sits at `x = -shift`; `CrossingArt.crests` passes `steer.position + drift.offset_tiles` as the lateral position, so the crest lattice slides west by the whole offset. Both are reads of synced state.
- **The HUD.** `CrossingHud.shows_drift` (the route has an overshoot line) grows `strip_rect` by 4 px and moves `line_rect` down by 4. `drift_rect` is a 2 px bar box under the track, their outlines touching, inside the window's 3 px frame. Fill share is `drift.share`, colour orange or alert red at `warn_share`. `current_line` asks `drift.line_for` last, after the lookout's line: the held tell for `line_s` after `held_at_s`, else the warning while `warning()` holds (still pushed, share at or past `warn_share`).
- **Wreck.** `SightingArt.route_frames[route_id]` and `animation_for_route(route, stage)`: FREE `sunk`, FEED `bailed`, RIDE `mended`, GONE nothing. `RouteSightingLook` asks by route. `StructureArtData.route_decks[route_id]` is checked first in `CrossingDeck._frames_for`.

## Decisions

1. Decided: **the water slides, not the vessel**, because the deck, the riders, the hazards' lanes and every point are laid out from the deck's centre, and moving it would change collisions and reach. Sliding the sea and crests west by the offset reads as the vessel carried east and stays drawing only.
2. Decided: **the hazards do not slide with the drift**, because their lanes are gameplay (a rock or debris hits by its lane against the lateral position). The current carries the vessel and the floating hazards together, so it is also the right physics for debris; rocks are rare enough that the mismatch does not read.
3. Decided: **the mode is synced, not the rate**, because a small int is safe to validate and lets the client compute the rate from its own route and tuning; a float rate would need clamps and could disagree with the tuning.
4. Decided: **mark the state dirty on a mode change** instead of a new RPC, because the reliable state already carries the play state, and a change of mode is rare (a rider boards or falls in, a navigator's items change, the sail meets a squall).
5. Decided: **clients run the drift forward**, because the play state comes once a second and a 2 tiles/s current would make the sea jump 32 px. The host's offset replaces the client's on every message, as for the steering.
6. Decided: **a gauge under the track, not a mark on it**, because the track is the crossing's progress (south to north) and the drift is sideways; a second bar that fills left to right, east being right, keeps both readable. The strip grows only on routes that drift, so the coast HUD and its tests are unchanged.
7. Decided: **warn at 0.6 of the line, and the gauge turns alert red there**, because a steered tarp-sail raft drifts 0.25 tiles/s and needs 64 s to reach the line from 0.6 if nothing changes, and an unmanned Stream raft reaches it in 8 s: either way enough time to climb back aboard, furl or get the navigator up. The number lives in `drift_tuning.tres`.
8. Decided: **the warning only while still pushed**, because a held or no-longer-drifting vessel past 0.6 is not going anywhere, and a line that stays up for nothing hides the squall's and the fin's.
9. Decided: **the drift line is the lowest priority**, because it can stay up for a long time; the squall, fin, leak, swell and lookout lines come first and the warning comes back after them.
10. Decided: **the navigator's tell fires whenever the mode turns to held**, including at the start of a crossing a navigator boards, because it tells the party their compass and charts or their Maestro are doing something.
11. Decided: **the words**: "¡Nos vamos pa'l este!" (21 chars) and "¡Rumbo aguantao, asere!" (23), riders shouting, so Cuban speech (pa'l, aguantao); English keeps "asere". Both fit the 29-char row.
12. Decided: **the wreck's three looks follow the care stages that exist** (FREE, FEED, RIDE), because the stage is already synced to every peer; no look per nail or per resin, which would need more frames and no new information.
13. Decided: **kitbash from our own fishing boat and boat deck**, because the wreck is that same launch and the art direction asks for one master palette; the hand sources go through `tools/art/creatures.py` and `structures.py` like the others, rimmed in black for a creature sheet.
14. Decided: **the launch at sea gets its own mended deck**, because it was cheap: the boat deck already draws wreck-repair's crossing (vessel BOAT), and a patched copy tells the party they are on the boat they mended. Keyed by route id, so no script names wreck-repair.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Shattered Pixel Dungeon**, `actors/buffs/Hunger.java`, `Hunger.act`: a warning is logged once as the meter crosses the HUNGRY threshold, and the state then shows on the buff icon. Borrowed: a threshold that turns on the warning and a gauge that always shows the state. Rejected: a one-shot log line; our line stays while the danger holds, because a crossing is short and the line row is the only telegraph.
- **Shattered Pixel Dungeon**, `scenes/GameScene.java` (`water`, a `SkinnedBlock` scrolled by `offsetTo`): the water is a texture moved under the level. Borrowed: show motion by moving the water's texture, not the actors.
- **Brogue CE**, `src/brogue/Items.c`, `updateEnvironment` items on `T_MOVES_ITEMS` drifting to a neighbouring cell, and `src/brogue/Movement.c`, the "drifting" / "struggling" verbs in the cell description: deep water's push is shown by what it does and named in plain words. Borrowed: say the push in words a player shouts. Rejected: moving actors by the push, for the same reason as decision 1.
- **DCSS**, `dgn-shoals.cc`, `_shoals_run_tide`: the tide is a server-side value stepped by a velocity and drawn as terrain changes. Borrowed: one synced value plus its velocity (our mode) is enough for every peer to draw it.
- **Don't Starve Together**, wiki pages *Boat* and *Anchor* (a boat keeps drifting the way it was pushed until something stops it) and, from Klei's Shipwrecked, *Waves* (the sea's heading is seen on the water). Borrowed: the push is seen on the water around the boat. Rejected: an anchor item; our navigator rule already stops the drift. Wiki page *Boat Patch*: borrowed only the idea of a hull that shows its patches.

## Risks

- The warning line competes with the other lines; it is last, so a long squall warning can hide it for a few seconds.
- A client whose mode message is late extrapolates at the old rate for up to a message; the host's offset corrects it.
