# Design: el-estrecho

## Shape

- `EstrechoTuning` (`scripts/crossing/estrecho_tuning.gd`, `resources/estrecho_tuning.tres`): the last stretch, the Strait's current, the minimum shark passes, the squall's share, the opening line.
- `EstrechoPass` (`scripts/crossing/estrecho_pass.gd`, pure and static): `applied(plan, final, tuning, estrecho, cutter)`, `strait_route(route, estrecho)`. The host calls it in `Crossing.launch` after `CutterPass`. `CutterPass.placed` takes an optional wanted start, so the last pass goes into the last stretch.
- `Crossing._enter_strait()`: once the plan is known and `fe.is_final(self)` (the session's island keeper, as the false lights already ask), `route` becomes a copy with the Strait's current. It runs on the host at setup, on a client when the plan arrives, and on a joiner at restore. Every peer works it out; nothing new is sent.
- `CrossingHud.current_line`: the Strait's opening line first. `CrossingCutter` drops its coast warning on the final crossing.
- `IslandTravel.caught_on_final()` and `end_devuelto()`. `CaptureScene.in_final_crossing` is set to the former. `CaptureScene.run_devuelto` (host) calls a new RPC on the same node, `CaptureScene.end_devuelto`, which emits `devuelto_reached` on every peer. `IslandTravel` then holds everyone and emits `left_the_chain`, so the shell shows the summary.
- `EndingScene` (`scripts/run/ending_scene.gd`, pure): `pick(landed, devuelto, survivors)` and `pages(ending, catalog, locale)`. `GameShell._check_run_over` fills `RunSummary.ending_id` and `RunSummary.ending_pages`. `SummaryScreen` plays them on the landing card first (and alone for *Devuelto*).
- Three `DialogueData` files, `kind = ENDING`, one state `scene`, read in order.

## Decisions

- **D1. Decided: the Strait is the rolled final crossing plus a 30 s last stretch before the reef line, not a new scripted plan,** because the roll already paces the final crossing (the ramp, the longest length, the false lights' window, swells, the bottle). Rewriting it would throw that away. The stretch holds the cutter's last pass (8 + 10 + 5 + 6 = 29 s), so it adds the cutter without crowding the rolled beats. The Florida reef stays last.
- **D2. Decided: the plan always holds a squall and two shark passes,** because the brief asks for "the hardest beats", and these are the two the sky and the band otherwise leave to chance. The squall goes where the open water has room for its 60 s warning and its 15 s blow (around the middle). If the warning cannot fit, the plan keeps what it rolled. Sharks replace the flotsam (else debris, else another lane hazard) beats nearest the middle, which keeps the pacing's gaps. A sparse roll with none of those gets new passes at the free times nearest the middle. When a late squall the sky brought pushes the cutter's last pass back into the rolled plan, its window clears those beats, so the fins are made again outside it: two fins are a promise, and the cutter must not eat them (found by a flaky solo test, 2026-12-12).
- **D3. Decided: on the final crossing the Gulf Stream pushes every vessel (1 tile/s east, a raft's own current if it has more),** because the final crossing *is* the Gulf Stream, and the built drift already has the answers: riders aboard cut it to 25%, a navigator cancels it, and the overshoot costs energy on landing (there is no further island to overshoot to). One rider aboard on a 150 s crossing drifts about 37 tiles, under the 40-tile line, so a careful rider does not overshoot.
- **D4. Decided: the route copy is made on every peer from what it already knows,** because `FalseShore.is_final` already asks the session's island keeper. A beat or a field on the wire would be a second source of truth.
- **D5. Decided: Devuelto ends the run where `end_off_the_chain` does, with its own flag,** because a held party, `left_the_chain` and the summary are exactly what the design's "the run ends" needs. `caught_on_final` reads the last crossing result on the last island, so an island capture there still plays La captura.
- **D6. Decided: Devuelto counts as a capture toward the Pluma de galleguito,** because that keepsake's unlock is already "get caught by the coast guard" (`Perfil.CAPTURED_COUNT`). Counting it keeps the design's "Devuelto unlocks the Pluma" without a new unlock kind.
- **D7. Decided: only Devuelto, Solo and Los que llegamos are written,** because companions and Yunior do not exist yet. Todos and El Niño could never be picked, and writing them now would be lines nobody can reach. `EndingScene.pick` follows the design's priority order and leaves room for them.
- **D8. Decided: the scene opens the existing landing card rather than a new staged panel,** because the card is already the handwritten, paced, skippable end of a run (reading time per line, a press writes the next, no summary button until it ends). The title of the ending is its first page. It is local to each peer and never pauses play, as the libreta is. For Devuelto, which is no landing, the card shows the scene alone over a lost run's summary.
- **D9. Decided: no piling line in the scenes,** because the landing pool already holds "la otra cola: la de los papeles" (the design's piling line) and would say it twice.
- **D10. Decided: the run bot learns nothing new,** because every Strait beat is one it already answers (squall, swell, fin, lane, and now the cutter).

## Reference games

`reference/` is cloned. Ideas only; no code, data or text copied.

- **Shattered Pixel Dungeon** (`scenes/SurfaceScene.java`): the win is a short, quiet scene of the hero on the surface, and the allies who came along are drawn beside them. Borrowed: the ending shows who arrived, and it is calm after the hardest stretch. Rejected: an animated sky scene. We use the libreta card.
- **Brogue CE** (`src/brogue/RogueMain.c`, `victory()`): the escape screen lists what you carried out before the high score. Borrowed: the ending is followed by the run's own record (the libreta read back, then the summary).
- **DCSS** (`crawl-ref/source/ouch.cc`, `ouch()` writing the end of a game; `hiscores.cc`): every game ends in a recorded outcome, and leaving with or without the Orb is a different end. Borrowed: one ending per outcome, picked by rules in order.
- **Don't Starve Together** (wiki pages *Hound* and *Celestial Champion*): hound waves are warned (growls), then arrive, and the final fight strings its phases one after another. Borrowed: a warned sequence of known threats as the final test, rather than a new monster. Rejected: an arena boss fight.
