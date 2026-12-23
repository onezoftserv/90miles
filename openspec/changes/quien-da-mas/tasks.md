One pull request.

## 1. Who ordered it

- [ ] 1.1 `TarecoBuyerDeck.dealt(run_seed)` (`scripts/npc/tareco_buyer_deck.gd`), pure, empty where `FeloDeck.dealt` is, so no second hook holds it off in the tests; `pin` for them. It asks `Journey.offers` for the two islands of 3, 4 and 5, `ChainVariantData` for the look of each, `NpcPlacement.rule_for` for who stands there, and `RaftDeck.dealt` for the island to leave out. `LoQueTrae` already answers who stands on each road without building an island: use it, do not copy it.
- [ ] 1.2 `felo_keeper.gd`: the line between the business and the offer; five lines in `felo_talk.tres`.
- [ ] 1.3 `RumboWords._tell_fork`: the page, after the fork's line, its small print and the tin's; `hud_text.tres`, one line with three `%s`, the island through `mid_sentence(RumboPost.heading_name(...))`.
- [ ] 1.4 `coop_full_run.gd` (`_dealt_for`): who ordered it, compared between machines.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Whoever would take it

- [ ] 2.1 `TarecoBuyerData` (`scripts/npc/tareco_buyer_data.gd`): `npc_id`, `reach_tiles` (0: wherever it lies, as Ramón), `gives` and `ordered_gives` (`Array[EffectData]`, so goods, food for whoever is near and the tourist's `gps_rumbo` are all data), the states of its lines. Seven rows in `resources/tareco_buyers/`; Ramón's comes out of the code of `felo-y-el-tareco`.
- [ ] 2.2 `TarecoBuyers`: `last_word` for each row by where the thing is (far and never told, near and free, neither), and by who ordered it; off where `RaftDeck` deals somebody, for robbed balseros, when `LeccionRole` has the end of the talk, and once the run has a `tareco:vendido:*`. The last word goes before `LeccionRole.reword`'s own ending is looked at: a test for a lesson by night with the thing beside her.
- [ ] 2.3 The pick on the host: still there and free, `HeavyLoads.consume` says true, then the effects through `EffectApplier` at the buyer's feet, the mark, `TradeKeeper.favour_done` for the three who trade (alone: not `settle_favour`, which marks their own favour as done), the libreta's line. Never through `NpcKeeper._pay`.
- [ ] 2.4 `HeavyLoad`: its press goes under a person's while it lies within a buyer's reach, on every peer (`Interactable.priority`).
- [ ] 2.5 The dry way: one search on the island's grid as it is built, for those of the five who stand there, on the host; the answer travels with the offer, which only the host makes.
- [ ] 2.6 The texts of `lines.md`, sections 3 and 4: in the talks of the six and of the three; `ConditionData` kind for "Felo's thing lies on this island" (`POWER_NEARBY` asks for one item by its id and a radius; this asks `HeavyLoads` for any `TarecoRow`), documented in `content-data`'s list of kinds.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. What is remembered

- [ ] 3.1 `tareco:vendido:<npc>`, seven names in `kept_flags` of `run_save_tuning.tres`, cleared where `tareco:atado` is.
- [ ] 3.2 Seven ending roles in the people's own `.tres` (slot `credits`, no `endings`, so all six; the pattern is `otros_balseros.tres`), their flags in `ending_flags` where a person has that list.
- [ ] 3.3 The libreta's six lines in `felo_libreta.tres`.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Tests, measure and documents

- [ ] 4.1 `test_quien_encargo.gd`: 20,000 numbers (shares, nobody, the same twice, nobody at 0 and without Felo, never on the raft's island); on 60 built islands, whoever is named stands there; the companions' lot does not move it.
- [ ] 4.2 `test_quien_da_mas_solo.gd`, exactly 1 player, offline, through the shell: Felo's line, the page, a talk with the thing far, drag, let go, the press, the offer, each of the six buyers' payment ordered and not (the balseros' once), a full bag, "Ni loco", closed, an earlier sale; no dry way; the island of the raft's clerk; robbed balseros; Caridad with her lesson and with her choice; put down after the sale and gone on with; the last page landed and caught; back to island 1.
- [ ] 4.3 `test_quien_da_mas_net.gd`: a client drags and sells and the host sees it gone; two at once; a client is fed by the host's sale; a joiner reads the page; two carry it.
- [ ] 4.4 The readers of texts and people: `test_otra_vez_tu`, `test_la_habladera`, `test_se_corrio_la_bola` (a new topic), `test_de_tu_a_tu` (Caridad's are usted), `test_el_ingles_parejo`, `test_el_espanol_parejo`, `test_hud_text`, `test_las_estampas_card` (it measures the longest of the last page by itself).
- [ ] 4.5 The bot: `--comprador=<stop>:<npc>:<seconds>`: with `--tareco`, as it lands on that island the thing goes, it stands still for the walk's seconds and gets the goods. 40 numbers, careful and alone, and with four: each of the six things kept, sold to Ramón on 3, and sold to whoever ordered it on 4 and on 5. The table goes in the pull request and to the Duet chat with design D16.
- [ ] 4.6 Captures looked at one by one: the page, each offer with its choices, in both languages and in large letters; a rider's view of the thing beside each buyer.
- [ ] 4.7 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/v2/new-content.md` (built), `tasks/quien-da-mas.md`.
- [ ] 4.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
