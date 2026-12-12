# Proposal: el-estrecho

## Why

`docs/GAME_DESIGN.md` names the Florida Straits as the final chain's boss. The adversarial review (2026-12-10) found the run's last crossing was just a longer roll of the same beats. It also found that the run ends with no ending scene: the endings table (*Todos*, *Los que llegamos*, *Solo*, *Devuelto*, *El Niño*) is designed, `DialogueData.Kind.ENDING` exists, and none is written. The capture router has emitted `run_devuelto` since `guardacostas-capture`, and nothing listens. This change closes act 3 and the run: the final crossing becomes *El Estrecho*, a set piece built from the hardest beats in order, and the run ends on a short handwritten scene.

## What Changes

- **The Strait's plan** (`EstrechoPass`, host, in `Crossing.launch` after the cutter): on the final crossing, the rolled plan
  - gets a last stretch (`extra_s`, 30 s) put in before the reef line, so the reef line, the Florida reef, still comes last;
  - gets a squall if the sky brought none: warned by the sky's own lead, its blow cleared of beats, placed in the open water;
  - holds at least two shark passes: the plan's flotsam (else debris, else another hazard) nearest the middle become passes, or new passes at free times, never inside the cutter's window;
  - and meets **the cutter's last pass** (`el-guardacostas`'s pass) in the last stretch, before the reef. If the squall's span fills that stretch, the cutter stays in port and says so.
- **The Gulf Stream for every vessel**: on the final crossing a vessel with no current of its own rides the Strait's (`current_tiles_per_s`, 1 tile/s east). This is the built drift (`CrossingDrift`): riders aboard cut it to a quarter, a navigator cancels it, and the overshoot line costs the landing's energy.
- **Warned**: the HUD opens the final crossing with the Strait's line, which says what is coming. Every beat keeps its own warning.
- **Devuelto**: a party the cutter rams on the final crossing is not taken to La captura. The router already says *Devuelto*. `IslandTravel` now feeds it (`caught_on_final`) and listens (`CaptureScene.run_devuelto` → `end_devuelto` on every peer): the run ends as a loss, the captured are held, and it counts as a capture toward the *Pluma de galleguito*.
- **The ending scene** (`EndingScene`, pure): the run's ending is picked as the design orders it, from what exists today: *Devuelto*, then *Solo* (one survivor), then *Los que llegamos*. *El Niño* and *Todos* wait for companions. Its handwritten lines (`dialogue/ending_solo.tres`, `ending_los_que_llegamos.tres`, `ending_devuelto.tres`, kind `ENDING`) open the landing card before the libreta is read back. For *Devuelto* they are the whole card, over a lost run's summary.
- **The run bot** meets it with what it already answers (tie down for the squall and the cutter, shoo the fins, paddle the lanes); `test_run_bot` stays pinned or moves with a dated comment.

## Solo

Every beat of the Strait is one rider's job. Tie down for the squall and for the cutter's beam (or paddle to the dark side), shoo each fin (one hold), paddle through the reef gap, and stay aboard so the current is cut to a quarter. A lone balsero who lands sees *Solo*; one rammed by the last cutter sees *Devuelto*. `test_el_estrecho_solo.gd` plays the final crossing with exactly one offline player: answering every beat wins the run and plays *Solo*, and ignoring the cutter ends it in *Devuelto*.

## Out of scope

- *Todos* and *El Niño* (no companions or Yunior yet) and the flag-gated epilogue lines (galleguito, almendrón). They come with companions and the endings' slots.
- Credits and a different voice reading them; a pier or beach drawn behind the card.
