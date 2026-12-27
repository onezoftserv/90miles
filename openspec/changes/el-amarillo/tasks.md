Two pull requests (design D19): sections 1 to 4 with the small print, the paper on the post and the sea; sections 5 to 7 with the man. Between the two the arrow already asks its question, and nobody explains it.

# The small print and the sea

## 1. The deal

- [ ] 1.1 `RumboDeck` (`scripts/run/rumbo_deck.gd`), pure: `deals(run_seed)`, `price_of(run_seed, stop, offer)`, by SHA-256 dice (`IslandSeeds.rng_for`), nothing at 0; `pin`, `hold_off` and `unpin_all`, the second called in `tests/hooks/pre_run.gd`. The share and the six files (`SeaPrice` in `resources/precios/`: id, the print in both languages, the islands it is not dealt on, what it does) are data. `tests/manual/coop_full_run.gd` puts the deal in what it compares between machines (`_dealt_for`).
- [ ] 1.2 `IslandTravel.price_of(route) -> StringName`: the print of the heading now, when the route's vessel is a raft, a boat or a car; empty with the needle, on the cay, with no fork. Read by method name from the crossing, as `closes_act` is.
- [ ] 1.3 `QuienSigue` passes over a number `RumboDeck.deals` in the first 3 trips the book has seen begin (`amarillo_quiet_trips`). Count how many numbers a first trip draws and write it down: on paper 1 of 16 serves, about 128 for eight, under the limit of 400.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The sea

- [ ] 2.1 `PricePass` (`scripts/crossing/price_pass.gd`), pure: `tuning_for(price)` (the crossing's tuning with `length_factor` and `length_cap`, which `length_at` applies last), `applied(plan, price, tuning, dice)`, and `kept(plan_after_the_cutter, plan, price)`, which answers whether the plan holds what the print says. One place that finds free time (out of the cutter's window, the squall's blow and the spacing), one filter for plain pieces and debris (no bottle, bale, encounter, mat, waterspout or reef line). The script of the measures (`v2-specs/rig-prices/price_rig.gd` in the project files) has each of the six working on the real crossing: read it first.
- [ ] 2.2 In `Crossing.launch`: the copy into `CrossingPlan.roll`; `radioed` or the price into `CutterPass`; `applied` right after it. The host's crossing keeps the price: `draw_shark` answers none with `bajo`, and calls off only the next pass to come. `CrossingResult.precio`, in `to_dict`, optional in `from_dict`, and in `RunSnapshot.RESULT`.
- [ ] 2.3 Import, smoke and GUT pass.

## 3. What is read

- [ ] 3.1 `RumboPost.prompt_target` with the print of the heading now. `RumboWords`: the page after the fork's; the turn with its print for 6 s and the pages not read yet after it (today a turn clears them); whoever leaves the island reads no more of them (today they are cleared after the look at who has left, so a rider keeps reading them at sea); the riders' "Rumbo: …" as the crossing opens; and `bind` starts the arrival's count if a fork is already ahead, because a joiner's island loads before their HUD. The two rows of a turn lose their period when a print follows. Lines in `hud_text.tres`.
- [ ] 3.2 The paper on the post, with the sheet, `rumbo_papel_frames.tres` with its two looks and the row for `tools/art/structure_sheets.json` of `docs/v2/art/el-amarillo.md` as they are, the `License.txt` of each folder, and the tests of that file: drawn by `RumboPost` over either of its frames when the fork has small print, with a clock of 0.7 s that asks for the redraw (`PropLook` draws only the first frame of a look).
- [ ] 3.3 The libreta's six lines on landing, from `travel.landed_results`, by who rode; none from a result that ended in a capture.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests, measure and documents of the first

- [ ] 4.1 `test_la_letra_chiquita.gd`: 20,000 numbers (the shares of the spec, never two alike, number 0); each price on 400 plans leaving 2, 3 and 4 with 1 and 4 riders, in calm, with a squall warned, in fog and at the norte's levels 1 to 3, through the launch's passes up to its own: `kept` holds in every one, no two beats closer than the pacing's 3 s but the pairs and the last resort that are meant; by `crucero`, `vecina` and `novedad` everything else as it was rolled, by `veril` and `bajo` the roll of the new length.
- [ ] 4.2 `test_la_letra_chiquita_solo.gd`, exactly 1 player, offline, through the shell: land, read, turn, launch, land and read the libreta, once for each price; by swimming; by the pod; on the turtle; by the needle; caught out of island 3 and back on island 2; gone 4 s after landing.
- [ ] 4.3 `test_la_letra_chiquita_net.gd`: two languages, a client's turn before the pages have ended, a joiner who reads the page, two rafts.
- [ ] 4.4 The tests of the arrow, of the seas and of the cutter pass untouched, with the prints held off; the blood's learn that a second pass stays; the list of prompts and rows that must fit learns the longest name with the longest print, at both sizes.
- [ ] 4.5 The bot's `--rumbo=<print>` and its row in the table; 40 numbers, careful and alone, each print against none for a whole run (280 runs). The table goes in the pull request and to the Duet chat with design D7 and D9.
- [ ] 4.6 Captures looked at one by one: the page, the prompt, the turn and the row as the raft leaves, both languages, both sizes, the paper by day, by night and in fog.
- [ ] 4.7 `docs/GAME_DESIGN.md`, `docs/v2/new-content.md`, `tasks/el-amarillo.md`.
- [ ] 4.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The man

## 5. Where he stands

- [ ] 5.1 `NpcSpawnRuleData.stand_by_post`: the cells left and right of the post first, before all a side whose next cell out is free and dry too; then the nearest, the one below the post last; never one with something to pick up or dig; placed after the island's other people. `resources/npcs/el_amarillo.tres` (islands 2 to 4, no limit a run, remembers, `habla_corneta` at 1.19), asked of the deck in the place of a `rolled` chance, not on the stop of `RaftDeck.dealt(run_seed)`, and only on the journey. In `LoQueTrae` he is one thing certain on island 2, and his only key.
- [ ] 5.2 His look, with the parts, the look file, the gesture, the lantern and the tool rows of `docs/v2/art/el-amarillo.md` as they are, `farol_frames.tres` and the credits with them, and the exact lists of `tools/art/test_companions.py`, `test_look_parts.gd` and `tools/art/test_gestures.py` (`stop` plays once: `ONCE`). What the code has to give: `NpcLookData.gestures`, if no change before this one has added it, with a test that `stand()` really changes the animation; an animated sprite in `NpcBody` with an offset and a flip of its own, the gesture's clock and the way he looks; a height of its own for his prompt (28 px); and the lantern's node, with its two looks, its light and `glints()` in the group `night_glints`, never a `LightSpot`.
- [ ] 5.3 Import, smoke and GUT pass.

## 6. What he says

- [ ] 6.1 `AmarilloKeeper` (`NpcRole`): the lines of a talk in the order of the spec, the needle's and the held arrow's cases with them; for each player, by their body as `NpcTalk` keeps who it has met, the last island they talked on and what was already said of a loss and of a capture (`IslandTravel.party_moving`, a whole party's), in `RunSnapshot` and in what `meet_again` gives back to friends; the crossing by which each came, from `travel.landed_results`; the run's flag that somebody talked with him.
- [ ] 6.2 `NpcRole.worded(id, line) -> DialogueLineData`, asked by `NpcKeeper._hear` on the peer that hears: a copy with the island and its print in the place of `%s`, never the shared line itself, with the same id.
- [ ] 6.3 `el_amarillo_talk.tres` and `el_amarillo_libreta.tres` from `lines.md`; his two lines of the last page and Ramón's one, on the flag; the lists of people and of what each has to say in the tests of the voices (one more; `FEW` in `test_se_corrio_la_bola.gd`: four topics; the loss's line in `test_reirse_de_to.gd`).
- [ ] 6.4 Import, smoke and GUT pass.

## 7. Tests and documents of the second

- [ ] 7.1 `test_el_amarillo_solo.gd`, exactly 1 player, offline: where he stands with the sea, a rock or a hedge at one side of the post and at both; a patrol and a raid that do the same with his lantern and without it; the first talk, a second one after turning, islands 3 and 4 with each way of having come, back on island 2 after a capture, with a companion lost, with the needle and with the needle held, the last page, Ramón; the island with the clerk; the press of the post, the raft and him on the arrivals of 24 numbers.
- [ ] 7.2 Over the net: two pasts and two languages; a joiner; both talk at once; a rejoin that is not greeted twice.
- [ ] 7.3 The readers of texts, voices, people, looks and snapshots with the new ones.
- [ ] 7.4 Captures: him beside the arrow on every island of stops 2 to 4, by day, in fog and by night from the raft, beside the boards of `docs/v2/art/el-amarillo.md`.
- [ ] 7.5 `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md` (the row of where the lore shows up), `docs/v2/new-content.md` (built), `tasks/el-amarillo-2.md`.
- [ ] 7.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
