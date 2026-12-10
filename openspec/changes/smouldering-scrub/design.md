# Design: smouldering-scrub

## Shape

- `SmoulderTuning` (`game/scripts/light/smoulder_tuning.gd`, `smoulder_tuning.tres`) holds every number.
- `SmoulderRules` (`smoulder_rules.gd`) is pure: `sky_allows` (midday, heat, not wet), `is_wet`, and `pick` (the cell: scrub, away from players, ranked by "near a burned fire" then "within view of a player", read in row order so one seed gives one cell).
- The host's `LightKeeper` (the session child `la-chismosa` adds) owns the clock, the dice and the one patch: it remembers the cells of lit fires it has seen, rolls on its own `rng` (seeded per island from the run seed), starts the patch, flares it at the window's end (and tells `WorldEvents.raise_smoke`), ends it on the stamp, the rain, the burn-out or travel.
- `SmoulderPatch` (`smoulder_patch.gd`) is the node: an `Interactable` (prompt `stamp_out`, the tuning's hold, priority 1) and the drawn column. On the host a flared patch is in the `lit_fires` group, which is all `WorldEvents.smoke_sources` and `PatrolTriggers.smoke_alerts` read. It reports the hold; the keeper ends it.
- Clients get the patch as one mark in the keeper's list (place, flared or not) and build their own copy for the prompt and the column; a client's copy is in no group and its stamp reaches no one (the hold runs on the host, as every interaction does).

## Decisions

1. **Smoke is a fire to the patrol and to nobody else on purpose.** Being in `lit_fires` also makes it company and crab-proof light, but only at midday, when neither rule is in play.
2. **The window before the stake.** The patch is harmless for 45 s so the event is a job, not a punishment; the patrol only ever sees the flared column.
3. **One at a time, one a day.** A second roll while one smokes is not even made.
4. **Deterministic dice.** The keeper's `rng` is seeded from the run seed and the island's number on arrival, so a seed replays.
5. **Not on the first island.** The coast cay teaches fire; smoke that punishes it comes one island later (`first_island_index`).

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources. DST is read through the project's study and its wiki pages, in our own words; no code, data, numbers or text is taken.

- **Don't Starve Together**, *Summer* and *Smoldering*: in the hot season things left in the open start to smoke and catch fire unless a player puts them out by hand in time. Borrowed: heat as the cause, a smoking stage with a window, a hand interaction that ends it. Rejected: the fire spreading and burning what the player built (ours burns nothing; the stake is the patrol), any health cost for stamping, and a structure that prevents it.
- *Wildfire* is the study's separate idea ("Se 'tá quemando el monte"); this change does not build it.
- **Brogue CE** (burning grass that spreads) and **DCSS** (clouds of smoke blocking sight) are where to read about fire on terrain when `reference/` is cloned; nothing is borrowed from them here.

## Risks

- A patch far from the sea is a job with no stake. If that reads as a bug, restrict `pick` to cells the day smoke rule reaches.
- A solo player mid-build may never look up. The column is tall; a sound would help (open task).
- Being in `lit_fires` could matter if a later rule reads that group by day (cooking at a fire would cook at a smoking bush).
