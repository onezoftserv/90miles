Two pull requests (design D25): sections 1 to 6 with the frame, the man who knows and the groom; sections 7 to 9 with the pig. In between, a run deals only the first two, and the third takes his share when his file arrives.

# Somebody by the arrow

## 1. Who waits

- [ ] 1.1 `PasajeroData` (`scripts/npc/pasajero_data.gd`) and `resources/pasajeros/`: id, NPC, job (`CALLS`, `OARS`, `PIG`), its numbers, what each grade gives (item and count, or Ánimo and radius), the prints he is not dealt with. `PasajeroDeck.dealt(run_seed)` (who, the stop and the offer, or nobody), pure, with dice of their own (`IslandSeeds.rng_for`), asking `RumboDeck` and `RaftDeck`; `pin`, `hold_off` and `unpin_all`, the second called in `tests/hooks/pre_run.gd`; a line in `_dealt_for` (`tests/manual/coop_full_run.gd`).
- [ ] 1.2 One `NpcData` each, `pasajero_sabe`, `pasajero_novio` (and later `pasajero_puerco`): no `companion` block, a rule for islands 2 to 4 with `stand_by_post`, `remembers_across_runs` false. `PasajeroKeeper` (`NpcRole`, node `Npcs/Pasajeros`): `is_gone` answers yes unless the party is on the journey (`IslandTravel.on_journey()`: the secret cay keeps the index of the island it was reached from), the deck deals him to this island and the run has no `pasajero:<id>`. His cell is the first free one of the table "At the arrow" of `docs/v2/art/hay-puesto.md`, from El amarillo's side, then the nearest; the sprite's px of the same table do not move the cell he is talked to from. Test: on 16 islands of each kind, the place by the table, and the board, the paper and El amarillo uncovered.
- [ ] 1.3 The pose and his two words on a turn, from `IslandTravel.heading_changed`: the pose on every peer whatever `by_peer` is, the words only when it is above 0 or when a vote on this island has just closed and moved the arrow (3 s after the minutes), never for a joiner, nor after a loss. The call at 6 tiles, on the host, by the way Ramón's is made. What he does sitting, standing and between the two, and how far over him his words hang, is on the page (28 px, by the field that `y-la-balsa` 3.7 gives speakers and targets, for his prompt too; his words over his prompt even above `CallWindows.TOP_BAND_Y`; and the post's own prompt under it, 18 px, on islands where El amarillo stands).
- [ ] 1.4 `LoQueTrae` is told of him (an ON_GENERATE rule that is not rolled reads as "always there"): his key on the island where he waits. The book's own key for whoever was landed with (`pasajero_llevado:<id>`), and `RecuerdosKeeper` marking it on landing for each living rider.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Aboard

- [ ] 2.1 `IslandRoutes._send_off`: after the companions have boarded, `departure_pasajero[route]` is written or erased at every launch (heading, vessel, seats left, fewer than four companions, not after the needle), and he is withdrawn from the island on every peer by the RPC and `withdraw` that `CarrierTalkKeeper.sailed` uses, without its `_gone`: after a capture he has to stand there again. The shell hands it to `Crossing.launch`. `VecinoPass` asks for it and finds no room.
- [ ] 2.2 `CrossingPasajero` (`scripts/crossing/crossing_pasajero.gd`), made as `CrossingRopes` is: `setup`, `step`, `to_array`, `read` (refuses anything malformed), `rebind`; one key in `play_state` and `apply_play`. `scenes/crossing/crossing_pasajero_look.gd`, a node before `Companions` at the same z, seats him and draws him swimming after the companions when the vessel breaks: the seat by the number of companions and by the vessel, and the order over and under, from "Aboard" of `docs/v2/art/hay-puesto.md`.
- [ ] 2.3 His words: `SeaTalkKeeper` asks him before the companions, in their rhythm; the words of his job go by `call_shown` with the same silences after a death. A node in `sea_speakers`.
- [ ] 2.4 His name in the launch prompt among those who stay (`InteractPrompt.companion_lines`), when the vessel has no seat for him. With the pig aboard (section 7), `_deck_spot` starts the riders on both sides of him, in their order at (-14, -4), (14, 1), (29, -7) and (-29, -7) px from the middle (`docs/v2/art/hay-puesto-puerco.md`): 7 to 13 px from a paddle and nearer to it than to any other point, Felo's thing among them, no rider's face behind another rider, and the faces of the two end seats clear.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. Two jobs

- [ ] 3.1 The man who knows: at `beat.time_s - 8`, `CrossingCourse.hits` on the host; the call, or the guess for one that would pass on the left; those within `CrossingCourse.TOGETHER_S` of each other as one, and no guess for them; none while the row calls a rock or would within 3 s; nothing for what is due before second 8. Count the share of guesses again, with and without prints. What he said last goes in the play state with its second.
- [ ] 3.2 The groom: `CrossingSteer.step` takes one more hand on the side where more paddle, and `CrossingTuning.paddle_novio_tiles_per_s` (2.75) for him with two or more. `test_crossing_paddle.gd` passes untouched. His figure paddles on the side the raft is moving to, on his feet in the corner that `docs/v2/art/hay-puesto.md` gives for the raft and for a boat: `run_side` there and across, `row_side`, and back to his seat 2 s after the last stroke. It is drawing only: he counts from the first stroke, wherever his figure is.
- [ ] 3.3 Import, smoke and GUT pass.

## 4. The next beach

- [ ] 4.1 `CrossingResult.pasajero` (`<id>:<bien, regular or mal>`, and for the man who knows `:adivino` when he guessed), the rocks and debris counted by `CrossingPasajero` itself, written in `Crossing._finish` when it was not caught (caught with him aboard, the flag `pasajero_preso:<id>` is set instead, saved with the run and cleared as he is landed), in `to_dict`, optional in `from_dict`, and in `RunSnapshot.RESULT`; the run's flag set there, before the landing is saved.
- [ ] 4.2 `PasajeroKeeper` on the island's opening, on the host: the result that names him (never `landed_results[0]`: a towed raft puts one first), `place` on the free cell nearest the first living rider, with `cells_taken()`, `finds_take()` and `ways_take()`; at 2.5 s the line and the things (`spawn_pickup`), or the Ánimo. The bride with the groom (`BalseroMate`, on one cell, with her `rie_down` when she answers and now and then). Who stands or sits where, and where the things lie from the player's point, by "The next beach" of `docs/v2/art/hay-puesto.md`. His one line, and none other, when somebody was lost. He and the bride are withdrawn on every peer as the party leaves that island, by a crossing or by a capture, or `NpcKeeper.place` would show them again.
- [ ] 4.3 `resources/items/cajita.tres`; its icon as it is, `docs/v2/art/sheets/cajita.png` to `tools/art/fixes/items/` with the page's row in `tools/art/item_icons.json`, in the same commit as the item, whose `icon` names it; the two counts of `tools/art/test_items.py` up by 1; the `License.txt` of the two folders.
- [ ] 4.4 The libreta's line, written without a card; the last page's, by an ending role on the run's flags, as `el_ahogado.tres` has it, for the last one landed.
- [ ] 4.5 El amarillo's word about him, in the place of his word on the print.
- [ ] 4.6 Import, smoke and GUT pass.

## 5. What is read and what is seen

- [ ] 5.1 `lines.md` as data, both languages; `NpcRole.worded` fills the island's name on the peer that reads.
- [ ] 5.2 The looks of the man who knows, of the groom and of the bride, with the parts, the look files, the gestures and the tool rows of `docs/v2/art/hay-puesto.md` as they are: the entries of `docs/v2/art/painters/people_pasajeros.json` in `tools/art/companions.json`, the new ids in the exact lists of `tools/art/test_companions.py` and `test_look_parts.gd`, the credits of the parts, `data/pasajero_sabe.tres`, `pasajero_novio.tres` and `balsera_novia.tres` in `game/scenes/npc/looks/`, `gestures_pasajeros.txt` at the end of `tools/art/gestures.txt` (the pig man's parts and gesture come with them, so section 8 only adds his look; a gesture is painted for every look in the game, so the four are 9 more cells on each one's sheet). What the code has to give: `NpcLookData.gestures`, if no change before this one has added it, with a test that the animation really changes; an animated sprite in `NpcBody` with an offset and a flip of its own (El amarillo's, if it is there); the bride's gesture and its clock, off when somebody is missing; and El amarillo's lantern, whose circle in the night grows to hold whoever waits and goes back as he leaves (its light, and that no rule reads it, stay).
- [ ] 5.3 Captures looked at one by one: by the arrow on every kind of island of stops 2 to 4, by day, by night and in fog; aboard with none, two and three companions and with each of Felo's things; at both text sizes; beside the boards of `docs/v2/art/hay-puesto.md`.
- [ ] 5.4 Import, smoke and GUT pass.

## 6. Tests, measure and documents of the first

- [ ] 6.1 `test_hay_puesto.gd`: 20,000 numbers (the shares of the spec with a third file made in the test; with the two that ship, 42 to 48 of 100 for the man who knows and the rest for the groom; never two alike, number 0, one more file added); 500 plans with and without him, beat by beat; 1,000 crossings of his calls; the raft's speeds with one, two, three and four hands, on one side and on both, in weed and in a blow.
- [ ] 6.2 `test_hay_puesto_solo.gd`, exactly 1 player, offline, through the shell, once for each passenger: land, talk, turn, launch, cross, be paid, read the libreta, reach the last page; the other heading; by swimming, on the turtle, in the almendrón, by the needle, by the secret cay, on Ramón's boat with two companions; the raft broken; caught at sea and caught on the beach; put down and gone on with before, during and after; carried in an earlier run.
- [ ] 6.3 `test_hay_puesto_net.gd`: a joiner ashore and at sea, a rider who drops and comes back, two rafts, two pasts and two languages, the one who rode with him dead.
- [ ] 6.4 The readers of texts, voices, people, looks and snapshots with the new ones; `test_cada_cosa_a_mano_solo.gd` with him by the arrow; `test_reirse_de_to.gd` with the four lines for when somebody is missing.
- [ ] 6.5 The bot's `--pasajero=<id>` and a column for it; 40 numbers, careful and novice, alone and with four, with the groom and with nobody. The table goes in the pull request and to the Duet chat with design D24.
- [ ] 6.6 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md`, `docs/v2/new-content.md`, `tasks/hay-puesto.md`.
- [ ] 6.7 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The pig

## 7. His moments

- [ ] 7.1 `PuercoPass.moments(plan, tuning)`, pure, after every other pass of `Crossing.launch`: the stretches of six quiet seconds as the spec says them, by the number of riders. How they were counted is in the project files (`v2-specs/facts/m3-passengers-at-sea.md`, "The seconds of a crossing"); one place says what the plan calls and for how long, whatever the row still shows, and the companions' `danger_called` stays as it is.
- [ ] 7.2 `PuercoPoint`, open only while he is nervous, priority 1, `usable_by` within 14 px, after an open leak (`CrossingStove.leak_in_reach` is the pattern) and against the stove the nearer (both priority 1); the point closed and the clock stopped while the plan calls a danger (the one place of 7.1), and the clock while a leak is open or somebody is in the water; the squeal; what each gives and takes. `InteractPrompt.vessel_key` knows `PuercoPoint`, or the prompt lies over the pig and a face.
- [ ] 7.3 The row's line, once a run, in the last place of `crossing_hud.gd`; the prompt in `hud_text.tres`.
- [ ] 7.4 Import, smoke and GUT pass.

## 8. The man, the pig and their noise

- [ ] 8.1 `pasajero_puerco.tres`, his words, his look (`docs/v2/art/data/pasajero_puerco.tres`, as it is). The pig in five poses, as `docs/v2/art/hay-puesto-puerco.md` has him: `docs/v2/art/sheets/puerco.png` to `tools/art/fixes/creatures/` with the page's row in `tools/art/creature_sheets.json`, its id in the list of `tools/art/test_creatures.py`, its line in `LOOSE` of `test_art_tracked.gd` and the `License.txt` of the two folders, and `data/puerco_frames.tres`, which names it; ashore, aboard and swimming, at that page's places. What the code has to give: ashore he is a child of his owner's look, drawn before him while he sits and after him while he stands, mirrored by the side of the post, with a shadow of his own; at sea a node after `Companions` at the same z, −18, whose animation is what the host says of him, turned round while somebody scratches him from the east.
- [ ] 8.2 The grunts and the squeal (`tools/audio`), their tier, their words for the sounds in writing, the credits.
- [ ] 8.3 Import, smoke and GUT pass.

## 9. Tests, measure and documents of the second

- [ ] 9.1 In the three files of section 6: 1,000 plans for each island and print, after the print's own pass (with 1 rider no moment on a danger, 30 s apart, three at most; with 4 none but on rocks and debris, 15 s apart, four at most); the shares of the spec with the three files that ship; solo, scratched twice, left alone twice, a rock meanwhile, a leak first, tied down, the raft broken; over the net, a client scratches, two at once, the one who scratches drops.
- [ ] 9.2 The bot's step, after shooing a fin: with the point open and a hand free it walks and holds. The same 40 numbers with the pig and with nobody, and once more with the step off, to know what he costs whoever ignores him. To the Duet chat.
- [ ] 9.3 Two people play it, alone and in a pair, and are asked one thing: whether they were glad to have him. If not, fewer moments before shorter ones.
- [ ] 9.4 The documents of 6.6 and `tasks/hay-puesto-2.md`.
- [ ] 9.5 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
