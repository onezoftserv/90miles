# Tasks

## 1. The Stream's data and words

- [x] 1.1 `DriftTuning`: `stream_tiles_per_s` 1.0, `stream_bands` [MID, FAR] and `stream_push(band)` (the push for a band, 0 outside the list), values in `resources/drift_tuning.tres`; verify with `test_la_corriente.gd` (the standard values; COAST and FINAL 0, MID and FAR 1).
- [x] 1.2 `CrossingText`: `stream_opening` (Spanish, English) and `stream_line_s` 6.0 in `crossing_text.gd` and `resources/crossing_text.tres`; verify `test_letra_entera.gd` (every crossing line fits two rows of 40 glyphs, which now reads the new one) passes.

## 2. The route copy and the overshoot

- [x] 2.1 `CrossingDrift.with_current(route, push)`: a copy riding `push` for a vessel with less current of its own; swimmers' routes, routes with as much or more and a push of 0 come back as they are; `EstrechoPass.strait_route` gives the Strait's through it; verify unit tests (the raft copied, the content route untouched, the swim and the tarp sail and the Gulf Stream route kept) and `test_el_estrecho.gd`, `test_la_farera.gd` pass.
- [x] 2.2 `CrossingDrift.result_overshot` reads the route's overshoot line and the result's offset, not the route's own current (design D3); verify unit tests (the content raft route with an offset of 40 is carried past, 39 or 0 is not, a route with no line never is) and a shell landing after a raft result at the line beaches no raft, while `test_gulf_stream_route_solo.gd` and `test_tarp_sail_route_solo.gd` still pass.

## 3. The crossing enters the Stream

- [x] 3.1 `Crossing`: `in_stream`; `enter_strait` (comment: where a crossing enters its current) enters the Stream when the crossing is not the final one, the band its session's island keeper answers (`ConditionCheck.distance_band_of`) has a push and the vessel takes it (`with_current` gave a copy); verify unit tests with a stand-in keeper: MID and FAR give the raft 1 tile/s, 2.5 tiles in 10 s with its rider aboard, 10 tiles with the rider in the water, none with a Maestro; COAST, FINAL (the Strait instead) and no keeper give none; the Gulf Stream route keeps 2.0 and the swim its own, neither `in_stream`; a route drift factor of 0.5 halves it.
- [x] 3.2 `CrossingHud`: the Stream's line from the start for `stream_line_s`, where the Strait's opening shows, before the cutter and every beat's warning; the drift gauge shows (the route now has a line); verify unit tests (the line at 0 s and 5.9 s, gone by 6.1 s, never on a coast crossing or a route with its own current; `shows_drift` true).

## 4. Through the game

- [x] 4.1 `test_la_corriente_solo.gd`, 1 player offline through the game shell: on a mid chain island a launched raft rides the Stream (2.5 tiles in 10 s aboard, the line, the gauge); a raft from the sandbar does not; carried past the island (in the water 40 s, back aboard), the lone player lands on the island they chose 30 energy down with no raft beached; verify the file passes.
- [x] 4.2 `test_la_corriente_net.gd`, a host and a client aboard a raft leaving a mid chain island: both peers' crossings are `in_stream`, the client's offset follows the host's within its extrapolation, and both HUDs open with the line; verify the file passes.
- [x] 4.3 The neighbouring suites (crossing, drift and `deriva-a-la-vista`, Strait and lighthouse, Gulf Stream and tarp sail routes, `letra-entera`, the crossing HUD, `test_suite_integrity.gd`) pass; a test that meets the Stream by its fixture without being about it keeps its crossing off it by its fixture; verify by running them.

## 5. Docs, balance and checks

- [x] 5.1 `docs/GAME_DESIGN.md` §8 says the overshoot carries the party past the island (30 energy, the raft lost) instead of a harder chain; `TASKS.md` ticks "Drift: the Stream on mid and far crossings" with this change's name; verify by reading both.
- [x] 5.2 Bands on the shipped journey (careful 1–20, four players 1–10) in frozen worktrees against this change's base, written into design D6; verify the numbers sit in the targets or say why not.
- [x] 5.3 Import twice, smoke, the full GUT suite in its three shards, the four Python tool suites and `openspec validate la-corriente`; verify all pass.

## Workflow follow-up

- Archive `la-corriente` in the next docs pull request, after it merges.
