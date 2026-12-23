One pull request, any time after `tres-luces`.

## 1. The places

- [ ] 1.1 The four `landfall_*.tres` (states `name`, `scene`, `one`, `two`, `hint`, `short`) with every line of `lines.md`, and their ids at the end of `Landfall.IDS`.
- [ ] 1.2 `recuerdos_screen`: the line of the places by their short names, wrapped, and `LOG_SHOWN` less the rows it takes, in both languages and both sizes of letters.
- [ ] 1.3 The libreta's second landing line.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The pictures

- [ ] 2.1 Four sheets, painters in `tools/art/structures.py` with their rows in `structure_sheets.json`: the clean pool with its edge and the trolley; the shutter, the tent and the sleeping bag; the lights on stands, the camera and the raft that never sailed; the lanterns and the canal wall. The lawn, the sidewalk and the wedding's things are the ones there are.
- [ ] 2.2 The looks: the man with the towels, the teacher and two ladies in caps, three of the line, the director, the man with the bucket, the girl in pink, her father and the aunt. Nobody wears a named person's head (`test_cada_cual_con_lo_suyo.gd`).
- [ ] 2.3 The four pictures, looked at at 2x with 1, 4 and 9 people, beside the first four: no two are confused at the size of a thumbnail.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests and documents

- [ ] 3.1 The tests of `donde-caimos` and `tres-luces` grow with the list and not with copies: the share of each (11 to 14 of 100 ahead), every place whole, every text under its limit and with none of the words that address the player or count who arrived, every deal of three hints in two rows, everybody whole and clear of the caption.
- [ ] 3.2 `test_otros_cuatro_solo.gd`, exactly 1 player, offline, through the shell: a landing at each of the four with its pages, the second scene of the pool the second time, the line outside the store followed by each of the libreta's landing lines, "Finales" with the eight known.
- [ ] 3.3 Over the net, a host in Spanish and a client in English who land at the movie shoot: the same pages and the same picture. An older copy that does not know the place reads the ending with none (`coop-networking`, "The same place on every peer").
- [ ] 3.4 Captures looked at one by one: the four places in both languages, at 1, 4 and 9 people, with large letters, on a phone; the last crossing with the two voices; "Finales".
- [ ] 3.5 `docs/GAME_DESIGN.md` (endings), `docs/v2/new-content.md` (built), `tasks/otros-cuatro-sitios.md`.
- [ ] 3.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
