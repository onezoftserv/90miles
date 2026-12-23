## 1. At sea

- [ ] 1.1 `resources/vecinos/bote.tres` and `correo.tres`; `VecinoTuning` gains the flag either answer also sets, and a second voice (its words, its delay, where its bubble stands).
- [ ] 1.2 The deck with ten: no run that had one of the eight changes to another of the eight (a test holds the eight's deal of 2,000 numbers against `vecinos-de-mar`'s).
- [ ] 1.3 Their lines in `resources/dialogue/vecinos.tres`; their ending lines in `resources/npcs/vecinos.tres`.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. On the next beach

- [ ] 2.1 `NpcSpawnRuleData.while_flag` and its check in `NpcKeeper._place_all`, which also refuses an `off_graph` island for a rule that has one; `LoQueTrae` leaves such a rule out.
- [ ] 2.2 `la_del_bote` and `el_del_bote`: data (his rule with `apart_tiles = 2`), looks (3.2), talks laid out as design D5 says, the choice, the libreta pools, the prompt and what an examine says.
- [ ] 2.3 A can that does not fit lies at the talker's feet; the choice is offered once a run.
- [ ] 2.4 `FoundPages.lay`: a page with no point of interest lies by the landing, on drawn islands too and never on the secret cay (design D7).
- [ ] 2.5 `respuesta_mar` and `respuesta_mar_2`, their pages by answer, and the flag the first one's read sets.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. The looks

- [ ] 3.1 At sea, as `docs/v2/art/vecinos-que-vuelven.md` has it: its sheet, rows, places, frames and seconds are taken as they are. Copy `docs/v2/art/sheets/vecinos_dos.png` to `tools/art/fixes/mood/`, with its row of `mood_fx.json`, its name in the two `License.txt` and in `tools/art/test_mood.py`'s list; in `game/assets/CREDITS.md`, add `art/sea/vecinos_dos.png` to the row of the player's character parts. `crossing.tscn` names it, by the lines of `docs/v2/art/data/crossing_vecinos_dos.txt`. What the code has to give: `crossing_vecino_look.gd` picks the row by the page's table (going round until 2.5 s and after 9.5 with no answer, `turn_s` 1.2 in data; the row of the answer as soon as there is one; never turning while they speak), flipped in the east, with no wake; a second speaker node, both at the page's offsets of the row that shows; `SpeechBubble`, on top of `vecinos-de-mar` 4.2: over an older bubble it uses `wide_px` as soon as it takes more than one row, and once `_clear_older` has moved it up it asks `_step_aside` again with the HUD's windows; for the rider who reads the bottle, `keep_off` is the bottle's cell. Tests: the row at -2.8, 2.5, 9.4, 9.5 and 15.9 s with and without an answer; the two plates apart and clear of the HUD for every pair of lines, in both languages, both sizes of letters and on both sides.
- [ ] 3.2 Ashore: the parts, looks, gestures and tool rows of the same page as they are: the entries of `docs/v2/art/painters/people_vuelven.json` in `tools/art/companions.json`, the new ids in the lists of `tools/art/test_companions.py` and `test_look_parts.gd`, the credits of the parts, `data/la_del_bote.tres` and `el_del_bote.tres` in `game/scenes/npc/looks/`, `gestures_vuelven.txt` at the end of `tools/art/gestures.txt`. What the code has to give: `NpcLookData.gestures`, if no change before this one has added it, with a test that the animation really changes; `NpcBody` plays the look's `waits_in` when it is one of its gestures, both people by one clock, mirrored for the one further west, and stands them in `idle_side` face to face once the run has `vecino:bote:paz`; a height of its own for their prompts (28 px).
- [ ] 3.3 The two letters: `docs/v2/art/sheets/respuesta_mar.png` and `respuesta_mar_2.png` to `tools/art/fixes/items/`, with the page's two rows in `tools/art/item_icons.json`, in the same commit as the two items of 2.5, whose `icon` names them, and the two counts of `tools/art/test_items.py` up by 2; the `License.txt` of the two folders.
- [ ] 3.4 A capture of each, by day and by night, looked at one by one beside the page's boards: both speaking in the west and in the east with each size of letters, each answer, the goodbye, the bottle before and after; the two on the sand of islands 2 and 3, before and after the choice, and the two letters by the landing.

## 4. Tests

- [ ] 4.1 `test_vecinos_que_vuelven_solo.gd`: exactly 1 player, offline, through the shell: each answer to each, the next island, the talk and both choices with a full bag and an empty one, both letters; quitting on the letter's island and on the one after, and going on; nobody answered; sent back before landing and after reading; the first letter read with both pieces of the secret cay's way in the bag and the needle followed (nothing by the cay's landing, the second letter on the island after it).
- [ ] 4.2 `test_vecinos_que_vuelven_net.gd`: a client answers and the host talks; a joiner on island 2 sees the two, in a run that met the rowboat, and the letter, in another run that met the bottle.
- [ ] 4.3 The text guards of `vecinos-de-mar` 5.4 read these too.
- [ ] 4.4 Import, smoke and GUT pass.

## 5. Documents and checks

- [ ] 5.1 `docs/ISLANDS.md` (set piece 6 is built, without AI), `docs/CHARACTERS.md` "Minor NPCs", `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md` (built), `tasks/vecinos-que-vuelven.md`.
- [ ] 5.2 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
