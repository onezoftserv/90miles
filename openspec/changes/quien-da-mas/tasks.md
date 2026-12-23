One pull request.

## 1. Who ordered it

- [ ] 1.1 `TarecoBuyerDeck.dealt(run_seed)` (`scripts/npc/tareco_buyer_deck.gd`), pure, empty where `FeloDeck.dealt` is, so no second hook holds it off in the tests; `pin` for them. For each island of `Journey.offers(index, run_seed)` on 3, 4 and 5 it asks `LoQueTrae.of_island` (`quien-es-el-ultimo` 1.1), which already knows who stands there without building it, takes the `person:<npc>` keys of the five, and leaves out the stop of `RaftDeck.dealt`.
- [ ] 1.2 `felo_keeper.gd`: the two lines between the business and the offer; six lines in `felo_talk.tres` (one for each of the five, and the one about who pays best).
- [ ] 1.3 `RumboWords._tell_fork`: the page, after the fork's line, its small print and the tin's; `hud_text.tres`, one line with three `%s`, the island through `mid_sentence(RumboPost.heading_name(...))`.
- [ ] 1.4 `coop_full_run.gd` (`_dealt_for`): who ordered it, compared between machines.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Whoever would take it

- [ ] 2.1 `TarecoBuyerData` (`scripts/npc/tareco_buyer_data.gd`): `npc_id`, `reach_tiles` (0: wherever it lies, as Ramón), `gives` and `ordered_gives` (`Array[EffectData]`), the states of its lines; `problems()` for the content check. Seven rows in `resources/tareco_buyers/`; Ramón's comes out of the code of `felo-y-el-tareco`, his blessing as METER_ADD on NEARBY_PLAYERS with a radius that covers any island (200), Mirta's meal the same with 8.
- [ ] 2.2 `TarecoBuyers`: `last_word` for each row by where the thing is (near and free; almost there; far, free and never told; none of them) and by who ordered it; off for robbed balseros, for whoever said "Ni loco" and it has not moved since, and once the run has a `tareco:vendido:*`. Who was told by whom goes in `RunSnapshot.KEPT`, by player as `SignTalk` keeps its own, and the refusals in `LEFT` (`test_la_pausa_larga` fails for a variable in neither).
- [ ] 2.3 The pick on the host: still there and free, `HeavyLoads.consume` says true, then the goods, laid as `NpcKeeper._pay` lays them (`inventory.add`, and what is left by `session.spawn_pickup` at the buyer's position: `EffectApplier` has no place to lay them but the player's feet), every other effect through `EffectApplier.apply(effect, giver, giver)`, the mark, and `TradeKeeper.favour_done` for the three who trade (alone: not `settle_favour`, which marks their own favour as done). Never through `NpcKeeper._pay` itself. The libreta's line is not the host's: the giver's own peer writes it as it hears that buyer's `yes`, as `NpcKeeper._after_talk` does, with the name of `FeloDeck.dealt(run_seed)`, because the thing is gone by then.
- [ ] 2.4 `HeavyHandle.usable_by(by)` answers no, for Felo's thing, while `by` is not carrying it, has within `InteractionPicker.REACH_PX` the talk point of somebody with an offer for them, and the thing lies within that person's reach. The priority stays at 0. Each peer keeps its own player's refusals for this, cleared as the thing is lifted and let go.
- [ ] 2.5 The dry way: one search on the island's grid as it is built, for those of the five who stand there, on the host; the answer travels with the offer, which only the host makes. The tide is not asked: with the band dry the same mangroves stay cut off (7 of 88).
- [ ] 2.6 The texts of `lines.md`, sections 3 and 4, in the talks of the six and of the three; `ConditionData` kind `TARECO_HERE`, appended after the last kind of the enum and never inserted (the `.tres` save the number).
- [ ] 2.7 The two rules that give way: `LeccionRole.reword` steps aside for an offer as `_favour_talk` makes it step aside for a favour; `CreatureSpawner._physics_process` does not add to `stay_s` while every living player on the island carries the thing.
- [ ] 2.8 Import, smoke and GUT pass.

## 3. What is remembered

- [ ] 3.1 `tareco:vendido:<npc>`, seven names in `kept_flags` of `run_save_tuning.tres`, cleared where `tareco:atado` is.
- [ ] 3.2 Seven ending roles in the people's own `.tres` (slot `credits`, no `endings`, so all six; the pattern is `otros_balseros.tres`), their flags in `ending_flags` where a person has that list.
- [ ] 3.3 The libreta's six lines in `felo_libreta.tres`.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests, measure and documents

- [ ] 4.1 `test_quien_encargo.gd`: 20,000 numbers (shares, nobody, the same twice, nobody at 0 and without Felo, never on the raft's island); on 60 built islands, whoever is named stands there; the companions' lot does not move it.
- [ ] 4.2 `test_quien_da_mas_solo.gd`, exactly 1 player, offline, through the shell: Felo's two lines, the page, a talk with the thing far, almost there, drag, let go, the press (also beside a palm and with a companion near), the offer, each of the six buyers' payment ordered and not (the balseros' once), a full bag, "Ni loco" and what comes after it, closed, an earlier sale; no dry way; the island of the raft's clerk while he holds it; robbed balseros, and `los_del_motor`, who say nothing; Caridad by night with the lesson due and with her choice; the stay during a drag; put down after the first `pide` and after the sale, and gone on with; the last page landed and caught; back to island 1.
- [ ] 4.3 `test_quien_da_mas_net.gd`: a client drags and sells, the host sees it gone, and the client's libreta has the line and the host's has not; two at once; the choice while a friend has just lifted it; a talk while a friend drags it, far and near; a client is fed by the host's sale; a joiner reads the page; two carry it.
- [ ] 4.4 The readers of texts and people: `test_otra_vez_tu`, `test_la_habladera`, `test_se_corrio_la_bola` (a new topic, and that El Chino and Tomás tell it standing only to somebody they knew), `test_de_tu_a_tu` (Caridad's are usted), `test_el_ingles_parejo`, `test_el_espanol_parejo`, `test_hud_text`, `test_las_estampas_card` (it measures the longest of the last page by itself).
- [ ] 4.5 The bot: `--comprador=<stop>:<npc>:<seconds>`: with `--tareco`, as it lands on that island it stands still for the walk's seconds (there, back, the drag, which does not count as stay, and back), the thing goes, and it gets the goods. 40 numbers, careful and alone, and with four: each of the six things kept, sold to the balseros on 2, sold to Ramón on 3, and sold to whoever ordered it on 3, on 4 and on 5. The table goes in the pull request and to the Duet chat with design D17.
- [ ] 4.6 Captures looked at one by one: the page, each offer with its choices, in both languages and in large letters; a rider's view of the thing beside each buyer.
- [ ] 4.7 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/v2/new-content.md` (built), `tasks/quien-da-mas.md`.
- [ ] 4.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
