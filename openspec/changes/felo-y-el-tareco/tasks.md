Three pull requests (design D20): sections 1 to 6 with Felo, the deck and the three things that need no hands; sections 7 and 8 with the three used by hand; sections 9 and 10 with Ramón. Until the second is in, the deck holds three businesses in the same share.

# Felo and his thing on the raft

## 1. The thing ashore

- [ ] 1.1 v1 already lays what rode off the raft's work point and berth, counts from any part of her and names what goes (`HeavyLoads.cargo_cells`, `cargo_for`; #578). Check that a drum given back by an ended job is off the work point too.
- [ ] 1.2 `TarecoRow` extends `HeavyRow` (`scripts/interaction/tareco_row.gd`): names, sign, drawing, what the cutter makes of it, the squall's hit. Rows `taza`, `telon`, `busto` in `heavy_loads.tres` with weight 0. `HeavyLoad.create` and `display_name` ask the row first. 1,000 reefs roll what they rolled.
- [ ] 1.3 `HeavyLoads.cargo_for(raft)`: Felo's thing first, then the nearest as today. `InteractPrompt.raft_lines`: beside v1's "Va en la balsa", "y sin soga" and "Se queda en la playa".
- [ ] 1.4 The marks (design D15): `tareco:atado` and `tareco:gastado` in `kept_flags` of `run_save_tuning.tres`, cleared by the host as Felo lays the thing and nowhere else; `tareco:<id>` set by the host as the crossing that lands the party ends with it ashore, before the result is sent. `CrossingResult.tareco`, written in `Crossing._finish` and, for a raft in tow whose find is Felo's thing, in `IslandTravel._tow_raft` (which then sets the same mark), in `to_dict`, optional in `from_dict`, and in `RunSnapshot.RESULT`.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Felo

- [ ] 2.1 `FeloDeck.dealt(run_seed)` in `scripts/npc/felo_deck.gd`, by SHA-256 dice (`IslandSeeds.rng_for`), nobody at 0, `pin` and `hold_off`, the last called in `tests/hooks/pre_run.gd`; the share in `resources/tareco_tuning.tres`. `tests/manual/coop_full_run.gd` puts the deal in what it compares between machines (`_dealt_for`).
- [ ] 2.2 `resources/npcs/felo.tres` (sandbar, `stand_by_palm`, `palm` 3, `max_island` 1, remembers, `habla_violin` 1.0, ending roles), asked of the deck in `NpcKeeper._place_all` in the place of a `rolled` chance.
- [ ] 2.3 `FeloKeeper` (`NpcRole`): the first talk (greeting, the three lines, the offer), the chat that knows whether the thing is still within 3 tiles of where it was laid; on `placed`, on every peer, the sign (`IslandSign.new()`); on the host, the thing by `HeavyLoads.lay` on a free cell of `NpcPlacement.free_cells`, on his row, 2 tiles from him and from everything, with a dry way to the raft. The sign stands on his other side, 2 tiles away and up to 2 higher, and no crown covers any of the three ("On the beach" of `docs/v2/art/felo-y-el-tareco.md`). Its variables in `RunSnapshot`.
- [ ] 2.4 `felo_talk.tres` and `felo_libreta.tres` from `lines.md`; the lists of people and of what each has to say in the tests of the voices (26 people; `FEW` 3 for him).
- [ ] 2.5 `LoQueTrae`: `felo:<id>`, certain, island 1, and it is his only key (`person:felo` is left out: a rule that is not rolled reads as always there). `QuienSigue` passes over him in the first trip the book has seen begin (`felo_quiet_trips` 1). Count how many numbers a first trip draws (design D2) and write it down.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. The deck

- [ ] 3.1 `IslandRoutes.departure_tareco`, filled in `_send_off` with what `cargo_for` answers for that raft (empty for a route that does not start at the raft), passed to `Crossing.launch`. `CrossingTareco` (`scripts/crossing/crossing_tareco.gd`) in the way of `CrossingStove`: `setup`, `seed`, `step`, `refresh`, `to_array` and `read` with bounds, `rebind`, `line_for`; its `read` sets the thing up when the state names one, because no fitting tells a client that it is aboard. In `CrossingHud.current_line` its row is asked right after `danger_line`, before the swell's word and the cutter's.
- [ ] 3.2 `TarecoPoint` at (18, -14), 2 px behind the foot of the picture, so that the paddle is nearer to the fourth rider's place: one offer at a time in the order of the spec; the lasting hold as `BracePoint`'s, with the lashings' own priority in a swell. `InteractPrompt.vessel_key` learns it, so at sea its prompt goes under the rider. When the offer changes for a rider the point is off for one step on every peer, so `InteractionHold` drops the press in progress, and the host refuses a hold that ends on another offer than it began with.
- [ ] 3.3 Tying: 1.5 s, one rope out of the bag on the host, `tareco:atado`.
- [ ] 3.4 `CrossingSwell.land`: a loose thing nobody holds is lost; whoever holds it is braced and does not count for the raft, and reads their own line. `Crossing._squall`: loose is lost. It comes ashore only with its own raft beached: a break-up (refloated or not), a capture, `drift.overshot` and a crossing with nobody left lose it. The bubble (a squall's from its near call), under a node at the place the page gives for each thing; the rows of the losses.
- [ ] 3.5 Landing: it lies by the raft site off the work point, `brought`; a run put down and gone on with has it, tied or not.
- [ ] 3.6 Import, smoke and GUT pass.

## 4. The toilet, the backdrop and the bust

- [ ] 4.1 `CrossingCutter`: `shows` with the toilet aboard; at the moment of being spotted, first the backdrop (a new outcome, `tareco:gastado`, its line in the place of "Nadie nos vio", the Ánimo), then the bust (`salute_s` more light and the Ánimo, once a crossing, not in the American tuning). Both tunings get their lines: the two calls and the spotted line with the toilet, the loudhailer's for each.
- [ ] 4.2 Throwing the toilet over: offered only once the raft is spotted, 2 s, ends the chase as lost. The squall's hit with it aboard, a factor in `Crossing._squall` where the hit is already multiplied.
- [ ] 4.3 The drawings of `docs/v2/art/felo-y-el-tareco.md` as they are: `tareco.png` (13 cells), `tareco_soga.png` (6), `tareco_flota.png` (12) and `cartel_felo.png` (6) with their rows of `structure_sheets.json`, `loose` included (the files have more cells, for a later change: the rows take the first ones); `tareco_frames.tres`, which names the first three; the six signs in `sign_looks`, from `docs/v2/art/data/cartel_felo.txt`; Felo's head, clothes and look file with the recipe of `people_felo.json`, and the exact lists of `tools/art/test_companions.py`, `test_look_parts.gd` and `LOOSE` of `test_art_tracked.gd`; the `License.txt` of each folder. What the code has to give for them: `TarecoLook` (`scenes/art/tareco_look.gd`), on the beach and on the deck, each thing with its own rope, the backdrop rolled at sea and open while the cutter's line is up; the thing in the sea on every peer, after the splash, for 5.5 s, with its glint at night; the cutter going astern with the toilet before it leaves; the height of the prompt over him, his sign and each thing (`el-amarillo` asks for the same field: the first one built adds it); `picture_rect` for `SeeThrough`; no plant and no bush drawn under a thing nor behind it ("On the beach": `GrowthView.LAID_GROUP`, and the `Brush` cells of `TerrainView`).
- [ ] 4.4 Import, smoke and GUT pass.

## 5. What is remembered

- [ ] 5.1 The libreta: on landing, by those who rode, from `travel.landed_results`; the line of having left it with him, on island 2, for whoever talked to him.
- [ ] 5.2 The last page: Felo's three `ending_roles` under their flags, in the four endings that land (`[0, 1, 2, 4]`, as `el_ahogado.tres`).
- [ ] 5.3 Every text of `lines.md` for the first pull request, in both languages, with the limits at its top.

## 6. Tests, measure and documents of the first

- [ ] 6.1 `test_felo.gd`: 20,000 numbers (the share, each business, the same twice, nobody at 0); his cell, the sign's and the thing's on 24 dressings of each drawing of island 1, with the dry way at high tide; the presses of the four starting places.
- [ ] 6.2 `test_el_tareco_solo.gd`, exactly 1 player, offline, through the shell: talk, drag, drop at each end of the raft, launch with and without a rope, tie, a swell three ways, a squall, land, launch again, lose it, a break and a refloat, the libreta with and without having talked, the last page; a drum beside it; another way off; a capture on island 1 and on island 2; the family on the storm key.
- [ ] 6.3 `test_la_taza_y_la_lancha.gd`, 1 player, offline: each of the three on crossing 2 with the cutter, on the Strait and with the Americans; tied down, in the dark, in fog; the toilet thrown over in time and too late; the backdrop spent and kept through a run put down.
- [ ] 6.4 `test_el_tareco_net.gd`: a client drags and ties; one holds the raft and one the thing; a joiner at sea; a drop while holding; two rafts; the yacht read on both screens.
- [ ] 6.5 A kept run with it beside the raft, tied, and closed at sea after tying.
- [ ] 6.6 `test_lo_pesao.gd` (three finds that roll and Felo's that do not), `test_letra_entera.gd` and `test_el_guardacostas.gd` (their lists of the cutter's words), and the readers of texts, voices, people and snapshots with the new ones.
- [ ] 6.7 The bot's `--tareco=<id>[:suelto]` and what it does with a loose thing in a swell; its table with what was lost to the sea, spotted and caught; 40 numbers, careful and alone, with each against none, and with four. The table goes in the pull request and to the Duet chat with design D18.
- [ ] 6.8 Captures looked at one by one: each thing on both drawings of island 1, by day, by night and in fog; the deck with four, two companions and every fitting; both sizes of letters; each thing in the sea; by night, the backdrop open and the toilet thrown over, beside the page's boards.
- [ ] 6.9 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `tasks/felo-y-el-tareco.md`.
- [ ] 6.10 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# What you use by hand

## 7. Sit, pedal, lie down

- [ ] 7.1 Rows `sillon`, `bicicleta`, `colchon` with what they give (kind, a second, share and whose); each business still within 1 point of a sixth of half the runs.
- [ ] 7.2 The use as one mechanism with three rows of data: Ánimo, integrity up to what the raft set out with, energy (`gain_energy`); one rider; what ends it. The host puts the rider on the point and pins them as tying down does, and moving lets go; a client predicts it so.
- [ ] 7.3 A squall on the mattress, or one blowing at the launch: `tareco:gastado`, on the host.
- [ ] 7.4 The three looks of the page ("Whoever uses it"; their cells came with 4.3): only the rider's sprite moves, the thing's front part goes after it, in step with the legs on the bike, and the blanket over whoever lies; their shadow hidden, their name and words moved as much (`BodyLook.head_anchor_y`); the leaks' two drops drawn again over them, 6 px lower; `colchon_mojado` once it is wet. Their lines and ending roles.
- [ ] 7.5 Import, smoke and GUT pass.

## 8. Tests, measure and documents of the second

- [ ] 8.1 `test_sentao_en_el_tareco.gd`, 1 player, offline: each use to its share, a swell and a squall in the middle, a press kept down through the call, the mattress wet and carried on, a run put down after it.
- [ ] 8.2 Over the net: a client sits, and is put back where the host says; two at the same chair and both shares; a drop while sitting; a joiner.
- [ ] 8.3 The bot uses them (design D19, both settings); a column of energy in its table; 40 numbers, alone and with four, with each against none: Ánimo, integrity and energy at each landing. To the Duet chat.
- [ ] 8.4 Captures, the readers of texts, the four documents again, `tasks/felo-y-el-tareco-2.md`.
- [ ] 8.5 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# Ramón

## 9. His offer

- [ ] 9.1 `NpcRole.last_word(id, lines, player, talk)`, asked in `NpcKeeper._on_talked` after the lines are chosen, whoever chose them, and before `note_said`; none when the last line already opens choices, nor in the talk in which he joins the party.
- [ ] 9.2 Choices for a trader: `NpcChoices.talk_finished` no longer steps aside for a `TraderData`; `TradeKeeper.talk_finished`, which is called first, steps aside when `NpcChoices.offered()` has choices for the last line heard, and closing the choice panel without a pick calls it again. `NpcChoices.decide` no longer asks whether the player has met him: that his last talk ended on that line already says so, and by his boat he is met apart on purpose (`carrier_talk_keeper.gd`), so nobody is marked as met here.
- [ ] 9.3 `TarecoBuyers` (`NpcRole`), one row for Ramón: the offer while the thing lies there and nobody carries it, and on the host the pick: still there, `consume`, the goods, the Ánimo for the living on the island; the answer when it is not. `picked` learns which player, and `decide` asks the role for the answer's state, with the choice's own as the default.
- [ ] 9.4 His lines in `ramon_talk.tres`; the libreta's line, there and then, for whoever gave it.
- [ ] 9.5 Import, smoke and GUT pass.

## 10. Tests and documents of the third

- [ ] 10.1 `test_ramon_y_el_tareco.gd`, 1 player, offline: islands 2, 3 and 6; the first talk and a later one; yes, no, closed; a full bag; then the trade panel; a run put down after it. `test_la_caleta_solo.gd` stays as it is.
- [ ] 10.2 Over the net: two give it at once; a client is paid and the host sees it gone; one offers it while another drags it.
- [ ] 10.3 The readers of texts, the four documents again, `docs/v2/new-content.md` (built), `tasks/felo-y-el-tareco-3.md`.
- [ ] 10.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
