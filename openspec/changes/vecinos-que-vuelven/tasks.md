## 1. At sea

- [ ] 1.1 `resources/vecinos/bote.tres` and `correo.tres`; `VecinoTuning` gains the flag either answer also sets, and a second voice (its words, its delay, where its bubble stands).
- [ ] 1.2 The deck with ten: no run that had one of the eight changes to another of the eight (a test holds the eight's deal of 2,000 numbers against `vecinos-de-mar`'s).
- [ ] 1.3 Their lines in `resources/dialogue/vecinos.tres`; their ending lines in `resources/npcs/vecinos.tres`.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. On the next beach

- [ ] 2.1 `NpcSpawnRuleData.while_flag` and its check in `NpcKeeper._place_all`, which also refuses an `off_graph` island for a rule that has one; `LoQueTrae` leaves such a rule out.
- [ ] 2.2 `la_del_bote` and `el_del_bote`: data, looks, talks laid out as design D5 says, the choice, the libreta pools, the prompt and what an examine says.
- [ ] 2.3 A can that does not fit lies at the talker's feet; the choice is offered once a run.
- [ ] 2.4 `FoundPages.lay`: a page with no point of interest lies by the landing, on drawn islands too and never on the secret cay (design D7).
- [ ] 2.5 `respuesta_mar` and `respuesta_mar_2`, their pages by answer, and the flag the first one's read sets.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. The looks

- [ ] 3.1 The rowboat with the two, the bottle with its paper, the two people ashore; a capture of each, by day and by night, on the raft and on the sand of islands 2 and 3.

## 4. Tests

- [ ] 4.1 `test_vecinos_que_vuelven_solo.gd`: exactly 1 player, offline, through the shell: each answer to each, the next island, the talk and both choices with a full bag and an empty one, both letters; quitting on the letter's island and on the one after, and going on; nobody answered; sent back before landing and after reading; the first letter read with both pieces of the secret cay's way in the bag and the needle followed (nothing by the cay's landing, the second letter on the island after it).
- [ ] 4.2 `test_vecinos_que_vuelven_net.gd`: a client answers and the host talks; a joiner on island 2 sees the two, in a run that met the rowboat, and the letter, in another run that met the bottle.
- [ ] 4.3 The text guards of `vecinos-de-mar` 5.4 read these too.
- [ ] 4.4 Import, smoke and GUT pass.

## 5. Documents and checks

- [ ] 5.1 `docs/ISLANDS.md` (set piece 6 is built, without AI), `docs/CHARACTERS.md` "Minor NPCs", `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md` (built), `tasks/vecinos-que-vuelven.md`.
- [ ] 5.2 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
