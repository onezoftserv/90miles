## 1. Reading a number

- [ ] 1.1 `LoQueTrae.read(run_seed, catalog)` and `of_island(run_seed, index, island_id, catalog)`: keys `look:<island>/<variant or drawing>`, `scene:<set piece>`, `person:<npc>`, with the island's place and whether it is certain. It calls `Journey.offers`, `ChainVariants`, `IslandShapes`, each keeper's `stands`, `CompanionLot`, `NpcPlacement`, `BalserosKeeper.camps`, and `InspectorData.of(id).turns_up(run_seed, id)` for whoever has inspector data (Garrido). The village's scenes: `SetPieceSites.standing(variant.layout, ...)`. `el_apagon`: `Generator.standing_outage` on the generator of a point in the variant's `poi_ids`. `dominoes_night`: `DominoNight.stands` and `Journey.is_last(index)`. `balseros_camp` and `other_raft` are never `scene:` keys: they are the people `otros_balseros` and `los_del_motor`. No rule is written twice.
- [ ] 1.2 `AvionetaKeeper.stands`, taken out of `furnish`, and `SetPieceSites.of_ship(chain, variant, run_seed, index, catalog) -> Array[StringName]`: the pieces of `chain.hull` (`set_pieces` and `shore_pieces`) that `rolled` gives, none when the variant has a signature point of its own. What places them calls these.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The book and the choice

- [ ] 2.1 `Perfil`: section `reparto`: `trips`, `numbers` (run number to its trip, the newest 8) and `last` (thing to trip, 256), in `SECTIONS`, `FIELDS`, `_load` with its bounds and `_to_config`, which writes the section only when `trips` is over 0. The profile's `VERSION` is not raised.
- [ ] 2.2 `PerfilMerge`: `trips` joins `BESTS`; `numbers` and `last` keep the larger value of each key and are then cut to 8 and 256 (a rule of their own: the last branch of `merge_into` would keep whoever saved last, and no test would say so).
- [ ] 2.3 `RecuerdosKeeper.walked()`: opens the trip when the run's number is not in `numbers`, marks the island `travel.history` stands on with that run's trip, never lowering a later one, and saves. Called at the top of `bring`, before its early return; from `_on_island_loaded`; and on `session.world_state_received`, connected in `attach`, which runs after `IslandTravel.setup`, so the history has already moved. It does nothing while `travel.run_seed()` is 0, while this peer's body is missing or dead, on an `off_graph` layout, or when the state's `island` and `island_index` are not the ones `travel.history` stands on.
- [ ] 2.4 `QuienSigue.choose(first, perfil, tuning, catalog, read: Callable = LoQueTrae.read) -> Dictionary`, pure but for `read`, which it calls once a number: `{seed: int, turn: {key: String, ago: int}}`, `turn` empty when no line applies; and `quien_sigue_tuning.tres` (`candidates` 8, `long_trips` 10, `near_islands` 2, `near_points` 3, `far_points` 1, `most_points` 3, the five lines).
- [ ] 2.5 `GameShell._roll_seed() -> int` keeps its signature (tests replace `seed_source`, and one calls it with no run built) and asks `choose`. It loads the profile beside the settings itself; the line that reads the Experiencia level and `LibretaKeeper`'s own load stay as they are. `_build_run` no longer calls `seed_source` for a kept run. `_turn` is emptied at the start of `_build_run`, filled only by `_roll_seed`, and handed to `LibretaKeeper.turn` right after `LibretaKeeper.attach`.
- [ ] 2.6 `LibretaKeeper._show_promise` shows the promise, how to play, and then the turn when it has one. The page, its heading in `hud_text.tres`, both languages.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_lo_que_trae.gd`: without building, Garrido is read on about half of 200 numbers that offer the reef at island 3; the reading against built islands (sandbar, coast cay, storm key, wreck; twelve numbers), with the suite's holds taken off (`ChainVariants.unpin_all`, `SetPieceSites.unpin_all`, `NpcPlacement.unpin_all`) and put back. The left-out list. Number 0. Two chains more in the nightly run if they cost too much here.
- [ ] 3.2 `test_quien_sigue.gd`: each clause of the rule on made-up readings; 2,000 real numbers are read once and kept (about 3 ms each on a PC, three times that on a busy CI machine), and the test's own `read` answers for number n with the kept reading of place n mod 2,000. From them, 500 runs in a row and 2,000 single choices: less than 1% of the 500 open like the one before, for a made-up player who always walks islands 1 and 2, and the secret cay comes in the chosen numbers as often as in the rest, within 3 points; the global dice stand where one throw leaves them.
- [ ] 3.3 `test_quien_es_el_ultimo_solo.gd`: exactly 1 player, offline, through the shell: first run, "Otra vez", given up on island 2, a kept run, a kept run gone on with after another was played, the page with the wedding and its number, Marisol on the first sand, no page for something never seen.
- [ ] 3.4 `test_quien_es_el_ultimo_net.gd`: a host and a client with different books; the client's goes up by exactly one trip and holds no standard look the run did not deal; a joiner on island 4; a player who comes back to their body.
- [ ] 3.5 `test_dos_ventanas.gd` and `test_guardado_entero.gd` learn the section. `test_libreta_page.gd` and `test_el_mapa_solo.gd` ask today that a run in progress leave no profile file: they compare the profile's bytes before and after the page is opened. `RunSnapshot.LEFT` names each new variable of the two keepers, the libreta's `turn` among them (`test_la_pausa_larga.gd` asks).
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Measure, documents and checks

- [ ] 4.1 `RunBot.lets_choose` leaves the shell's own `seed_source` alone and reports `shell.travel.run_seed()` as the seed; `career.gd --let-it-choose` sets it. A career on one profile; its table of what each run held, against this design's D8.
- [ ] 4.2 The run bot, careful, alone and with four, 40 numbers each: islands 1 and 2 pinned to the crescent and to the twins, to the standard cay and to the village. The landings of each go in the pull request and to the Duet chat (design D9).
- [ ] 4.3 The time from the press to the sandbar, before and after, on a PC and on a real phone (`design.md`, Risks, says what to do past a tenth).
- [ ] 4.4 `docs/GAME_DESIGN.md` (between runs), `docs/v2/new-content.md` (built), `tasks/quien-es-el-ultimo.md`.
- [ ] 4.5 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
