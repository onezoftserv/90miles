## 1. The box ashore

- [ ] 1.1 `resources/medidas/encargo.tres` with every text of `lines.md`, number 128, grade 1, no clashes, `on_saturdays`, rule `encargo`, `landed_flag` `encargo:llego` (both fields are of `las-medidas`).
- [ ] 1.2 The row `encargo` in `heavy_loads.tres` (class of `felo-y-el-tareco`, weight 0, 0.3, a follow gap of 1.5 tiles), its name and drawing; 1,000 reefs roll what they rolled.
- [ ] 1.3 `Encargo` (`scripts/run/encargo.gd`), a node of the session made only with the rule on, its name in `IslandTravel.SESSION_NODES`; `encargo_tuning.tres`. It lays the box on island 1 before the party stands on it, 12 to 18 dry steps from the raft site on the raft's own bar, and says what the lid says the first time each player takes hold. `Libreta` skips the promise about the flan.
- [ ] 1.4 `HeavyLoads.cargo_for`: Felo's thing, then the box, then the nearest. The launch prompt names it, and the prompt of every way off says it when it would stay, wherever it lies (`interact_prompt.gd`). The row has `de_felo = false`, and whoever asks for Felo's thing asks for that.
- [ ] 1.5 The cluck: a sound of ours (`tools/audio`, three takes), its writing, every 10 s in hand with `events.make_noise`, every 20 s while it waits, for players only; the source `encargo` in `noise_sound_ids` of `creature_sounds.tres`.
- [ ] 1.6 Import, smoke and GUT pass.

## 2. It gets there first

- [ ] 2.1 `IslandTravel`: who rode and what was left, asked in `travel()` right after `_tow_raft()` and in `_relocate()` (design D8); the ten of Ánimo for whoever left it on the sand, before the landing is written to the file; none for a tow that failed; `encargo:delante` at sea and on the secret cay; nothing of it by capture or by loss.
- [ ] 2.2 `Encargo.far_cell(built, raft_site, seed)`: 30 to 45 steps of dry way, off zones, nests, posts and people; the three steps down where there is none, and on the last island a cell of the last ring (`TideKeeper.rings_of`). A tool prints it over 400 islands of each family and drawing, and how many fell to each step.
- [ ] 2.3 The rope beside it on the last island. The row with its side, told as `Humareda.lit_line` is, the libreta's line once a run.
- [ ] 2.4 A run put down and gone on with; an island begun again; two rafts.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. At sea and at the end

- [ ] 3.1 `CrossingTareco` takes it with no use of its own; the line of its loss; the cluck once a crossing, and the hint on the third; `encargo:atado` for the length of a crossing, and the rope back in the bag ashore.
- [ ] 3.2 `Encargo.inside`, `tu_tia.tres` with the eighteen lines as an ending role, the flags of D9 set by the host before the result is sent; the totals of a landing without it; `EndingScene.pages` in both languages.
- [ ] 3.3 The box drawn as `docs/v2/art/el-encargo.md` says, whose last part has the calls: its three sheets, the feather and the eye by day and at night, the string and the hand on it, its rope and its slide on the deck, the drop of the leak beside it, the sea. Its picture and its stamp are drawn with `las-medidas`.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_el_encargo.gd`: 20,000 numbers; the far cell over every family and drawing, with the way walked; who rides out of a box, a chair and a battery in every order; the eighteen lines within 160 in both languages; its look over ten minutes of its clock, by day and by night: feather and eye never at once, nothing but the cluck while it is held, no rope ashore.
- [ ] 4.2 `test_el_encargo_solo.gd` (exactly 1 player, offline, through the shell): the first beach; drag, launch, tie, a swell with and without a rope, a squall; left on the sand and the ten of Ánimo; the raft broken; a capture on the beach and at sea; the floating car; a tow, and one that fails; the secret cay, ridden to and swum to; the last bar with a rope and with none, and the buoy; let go on the island in a daily, and off it; each of the three endings with its stamp or none; the family on the storm key; left for later twice after leaving it behind; the chair tied and the box left.
- [ ] 4.3 `test_el_encargo_net.gd`: two carry it; a joiner on the beach and at sea; two rafts; the row and the last page on three screens, one in English.
- [ ] 4.4 A run without the medida: no box, no node, no row, and no line of `tu_tia` on the last page.
- [ ] 4.5 `test_las_medidas_hablan.gd`, `test_mijo_y_mija.gd`, `test_reirse_de_to.gd` and the readers of texts and sounds with the new ones, the eighteen lines and the six hints among them.
- [ ] 4.6 Import, smoke and GUT pass.

## 5. Measure, documents and checks

- [ ] 5.1 The bot with `--medidas=encargo`, loose and tied, 40 numbers alone and with four, against none, and each pair with the medidas already built, 20 numbers alone; to the Duet chat.
- [ ] 5.2 Captures: the box on each family of island by day, by night and in fog, on the deck with four, and beside Felo's chair; hauled in four directions and by two; its eye from five tiles off at night.
- [ ] 5.3 `docs/GAME_DESIGN.md` §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `tasks/el-encargo.md`.
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
