Two pull requests (design D20): sections 1 to 4 with the clerk, sections 5 to 7 with the seller. Until the second is in, the deck holds one card and is dealt in one run of four.

# The clerk

## 1. The deal

- [ ] 1.1 `RaftDeck.dealt(run_seed)` in `scripts/world/raft_deck.gd`: whether, the stop, the card and one roll a fitting (with the second card, the order of the questions and of their answers), by SHA-256 dice (`IslandSeeds.rng_for`); nobody at 0; `pin` and `hold_off`, called in `tests/hooks/pre_run.gd` beside the set pieces'. `tests/manual/coop_full_run.gd` puts the deal, read past any pin, in what it compares between machines (`_dealt_for`), and holds the deck off for the run it plays.
- [ ] 1.2 `RaftHolderTuning` and `resources/raft_holder_tuning.tres` with every number of design D19, the stops (3, 4), the ids of the cards and the fittings he may keep.
- [ ] 1.3 `LoQueTrae` (key `balsa:<card>`, certain, further on), marked by the shout through `RecuerdosKeeper.met` and never by walking the island, and numbers passed over in `QuienSigue` (`quiet_trips` 2 for a neighbour, `raft_quiet_trips` 4 by the book's own list, `max_draws` 400). Count again how many are drawn, and how often each card comes in 40 trips, and write it in design D2 and D3 if it moved.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The raft held

- [ ] 2.1 `RaftHolder` in `scripts/world/raft_holder.gd`: `furnish` on every peer from `sandbar_island.gd` by the number, the stop and `off_graph` alone; `step` on the host by the run's clock; two calls, the whole state and a line with its number; to a joiner the state only, on `join_state_sent`; bounds on every message. It waits for the beached raft, because `furnish` runs before `beach_raft`. It starts 20 s after landing, at the first `Raft.open_job_for`, or at the first press to launch. At the shout the host asks for the run flag `balsa:vino` and sets it, as `Chalupa.leave_alone` does with its own; it is not in `kept_flags`.
- [ ] 2.2 `IslandRoutes`: the refusal beside the hurricane's (step 4 of `start_for`), two reasons in `RouteRefusal`, their lines in `hud_text.tres`; `force_out` is not on islands 3 and 4 and stays as it is. `RaftTow` learns to ask whether the raft is held (design D21): then `astern` and `IslandTravel._tow_raft` find none and `line_key` answers `raft_stays`. When who has the raft changes, or whether he asks somebody, the launch point is disabled for one step on every peer, so `InteractionHold` drops the press in progress.
- [ ] 2.3 `InteractPrompt.raft_lines`: while he stands at the raft it says only the raft's own facts and the hold's lines (`launch_lines`, `tired_lines`, `tiger_lines` and `companion_lines` are skipped); `Objective.Step.HELD` (after MEND, which wins under 50, before WAIT_DARK); `weather_watch.gd` reads the same state. The rows fit in both languages.
- [ ] 2.4 The umbrella: its cells by `GridTerrain.shade_by_structure`, off when he goes. `RestKeeper`: the wait while held, at any hour, with its three texts; neither nightfall nor a clear sea ends it; the raft let go gets everybody up but whoever lies in the family's bed. `CreatureSpawner` does not add to `stay_s` while the raft is held.
- [ ] 2.5 `dejada`: written by the host in `IslandTravel.travel()` before the peers are told, only when the whole party travels, and never by a release. His hours let nothing go with no living player on the island.
- [ ] 2.6 The doors' marks in `kept_flags`, all but `dejada`; the fitting he kept, in `RunSave`, `run_save_keeper.gd` and `party_save_keeper.gd` beside `raft_tied`.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. The clerk

- [ ] 3.1 `ventanilla.tscn` and the umbrella, placed by `NpcPlacement.free_cells` less the four lists that `BalserosKeeper._pitch` uses, the heading post, the crates and the box; 5 tiles between windows, then 3, then the other card.
- [ ] 3.2 `Retenida`: the walk by `BalseroMate` with `CreatureNav`'s path, the caps, the stamps, the wrong window, nobody there, several at once.
- [ ] 3.3 `Raft.take_fitting(id)`: the box and the stove emptied on the sand first, then `refit`; a raft with nothing he can keep, `storm_damage(35, 30)`.
- [ ] 3.4 The chain: two rows `raft_chain` in `tool_verbs.tres`, for pliers and machete, whose `wear` is more than any tool lasts (60); the launch point's prompt while held; the noise as `DominoKeeper.step` makes it.
- [ ] 3.5 `el_funcionario.tres` (name, voice, ending roles as `el_ahogado.tres`'s, `remembers_across_runs` false), `resources/dialogue/balsa.tres`, his part of `lines.md` in both languages, said by `CoopSession.show_call`; `HablaVoice.of` learns the walker's voice.
- [ ] 3.6 `LibretaKeeper.note` at each door; for `dejada`, on the island right after, by the peers that rode (`travel.landed_results`). Ramón's two lines in `ramon_talk.tres` among his `noticias`.
- [ ] 3.7 The clerk's four looks, the windows, the umbrella with its shade, the chain and its seal: the sheets, looks, recipe and tool rows of `docs/v2/art/y-la-balsa.md` as they are, with `retenida_frames.tres`, which names the sheets, the shade's size in `shadow.tscn`, the lists of the tests the page names, and the `License.txt` of each folder. What the code has to give for them (the page's list): `CallWindows.top_of` asks the speaker (-30; -46 at a window; -50 under his umbrella); a window's prompt 30 px under its place in `InteractPrompt`, without moving off a body; `SeeThrough.over` with `foot_px` 0 on the windows and on the cloth; the look with its cap and the open window in one frame, and back; the folded windows as `BalseroMate.walk`'s icon. A capture on each kind of island, by day and by night, in both sizes of letters, looked at one by one.
- [ ] 3.8 Import, smoke and GUT pass.

## 4. Tests, measure and documents of the first

- [ ] 4.1 `test_y_la_balsa.gd`: 20,000 numbers (the share; half on each stop; the same twice; nobody at 0); numbers passed over; the words of every `%s`; the rows within the limits at the top of `lines.md`; every fixed thing of 40 islands 3 and 4 keeps a place from where the press is its own.
- [ ] 4.2 `test_y_la_balsa_solo.gd`, exactly 1 player, offline, through the shell: the stamps, the chain, his hours and the skiff; the shout by the clock, by a mend and by a launch; a wait with nobody near; asleep through it, by day, across nightfall and by a fire; the stay that does not grow; no raft, nobody; after a capture, nobody; a bare raft; a full locker kept as evidence; the skiff taken with 40 s to go, with no raft astern, and taken after the chain was cut, with it; a raft that landed in tow and is asked for; the prompt on a reef with no other way off; the libreta, the last page and Ramón.
- [ ] 4.3 `test_y_la_balsa_net.gd`: a client gets a stamp; two at two windows; a cut in progress when a friend gets the third stamp, and nobody sails; a joiner half way through; part of the party leaves in a skiff.
- [ ] 4.4 `test_y_la_balsa_guardada.gd`: a run put down before he stood at the raft, with one stamp, with the sail kept, with the chain cut; the same for a party.
- [ ] 4.5 The readers of texts (`test_letra_entera`, `test_el_ingles*`, `test_el_espanol_parejo`, `test_de_tu_a_tu`, `test_reirse_de_to`), `test_hud_text`, `test_la_habladera` and `test_la_pausa_larga` with the new texts, voices and variables.
- [ ] 4.6 The run bot steps the keeper, waits under the umbrella, and takes `--balsa=no` and `--balsa=retenida:<hora|cunos|cadena>` (design D18); it reports the card and the door.
- [ ] 4.7 40 numbers, careful and alone, for each door against the same 40 with the deck held off, on island 3 and on island 4; careful with four and the novice, for the wait. The table goes in the pull request and to the Duet chat, with the numbers of design D19.
- [ ] 4.8 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `tasks/y-la-balsa.md`.
- [ ] 4.9 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The seller

## 5. What the raft ran into

- [ ] 5.1 A cause for `Crossing.hit_vessel` (a rock and a waterspout, a shark, the sperm whale; the sail's rip passes none) and `Crossing.hole_vessel` (`palo`); `hits` and `last_hit` in the host's `CrossingResult`, as `stove` is, out of `to_dict`, and in `RunSnapshot.RESULT`. A shared vessel only. `hit_every_vessel` and `CrossingSwell` stay as they are.

## 6. The seller

- [ ] 6.1 His card in the deck, the share at one run in two, what he will not take (`seawater_cup`).
- [ ] 6.2 `EnVenta`: the price in trade value, what is owed, giving in parts, the two questions judged on the host as `LeccionRole` does, 20 s, one player at a time, `soltada` with `storm_damage(25, 30)`; right and wrong answers as flags in `kept_flags`.
- [ ] 6.3 `VentaPanel` on `HudHoldPanel`, open after a pick; coconuts said to the half; the rows follow the hand; it is used with a gamepad and on a phone.
- [ ] 6.4 `el_vendedor.tres`, his part of `lines.md`, the customer, Ramón's line, the libreta and the last page; the seller, the customer and their two gestures as `docs/v2/art/y-la-balsa.md` has them, captures looked at one by one. `NpcLookData` gets `gestures: Array[StringName]`, empty by default, which `walking()` keeps besides `idle_*` and `walk_*` (or a change of v2 built before this one gave it already), with a test that `BalseroMate.stand(&"vende_down")` really changes the animation: today it does nothing and says nothing. The seller's picture stands 3 px nearer the raft than his cell while he sells; with no free cell there, `idle_down`.
- [ ] 6.5 Import, smoke and GUT pass.

## 7. Tests, measure and documents of the second

- [ ] 7.1 `test_y_la_balsa.gd`: each card within 1 point of half; the words of every amount from half a coconut to twelve; the panel within its limits.
- [ ] 7.2 `test_y_la_balsa_solo.gd`: each of his doors that one player can use; paying in three goes; mending costs nothing; the question by each cause and on a clean crossing; right with the parking given; too slow; the panel left open and closed.
- [ ] 7.3 `test_y_la_balsa_net.gd`: a client pays and answers; two at once; one asks and one unties; a joiner while he asks; a client who drops while he is asked; the client's result says nothing of the hits.
- [ ] 7.4 `test_y_la_balsa_guardada.gd`: the raft paid, given in part, one wrong answer, one right one.
- [ ] 7.5 The bot's `--balsa=venta:<hora|pago>` and its rows; the readers of texts; the numbers to the Duet chat.
- [ ] 7.6 The four documents again, `docs/v2/new-content.md` (built), `tasks/y-la-balsa-venta.md`.
- [ ] 7.7 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
