One pull request, any time after `tres-luces`.

## 1. The places

- [ ] 1.1 The four `landfall_*.tres` (states `name`, `scene`, `one`, `two`, `hint`, `short`) with every line of `lines.md`, and their ids at the end of `Landfall.IDS`. Their lights on the coast: a row more each in the coast's sheet, in the order of `Landfall.IDS`, all in `costa_luces_ocho.png`, as `docs/v2/art/donde-caimos-piscina.md` says, and their circles in `coast_pools` (each place's page): the pool four, evenly spaced (10 pixels); the line seven small ones, close together (every 4), in an arch; the movie two side by side, white and larger (10 pixels); the birthday three and three (5 pixels, a gap of 11).
- [ ] 1.2 `recuerdos_screen`: the line of the places by their short names, wrapped, with the seven trips whole under it (four rows of names make 254 of the column's 256 pixels in English: measure it, and only if it does not fit give `endings_log` the fitting that `log_label` has), in both languages, on Windows and at a finger's size on a phone (where the buttons above are taller).
- [ ] 1.3 The libreta's second landing line.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The pictures

- [ ] 2.1 The four sheets, their `.tres` and their rows in `structure_sheets.json` exactly as `docs/v2/art/donde-caimos-{piscina,cola,pelicula,quince}.md` give them: nothing about them is left to draw. Whoever leans, swims, lies, throws, counts or dances is painted in them and named by the prop's `host`. The lawn (the golf course's sheet) and the sidewalk (the coffee window's) are the regions `donde-caimos` 4.2 leaves apart, and the birthday's radio is the wedding's. Each page's "What the code has to give" is made by `donde-caimos` 4.1 and `tres-luces`; check that it is there. The credits as each page says: the `License.txt` of the two folders, and the pool's sheet also in `game/assets/CREDITS.md`.
- [ ] 2.2 The two looks, `el_de_las_toallas` and `la_de_la_lista`, with their six parts and their entries in `companions.json`, as the pages of the pool and of the line give them, the new ids in the lists of `tools/art/test_companions.py` and `test_look_parts.gd`, and their credits. Nobody wears a named person's head (`test_cada_cual_con_lo_suyo.gd`).
- [ ] 2.3 The four pictures, looked at at 2x with 1, 4 and 9 people, beside the first four: no two are confused at the size of a thumbnail.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests and documents

- [ ] 3.1 The tests of `donde-caimos` and `tres-luces` grow with the list and not with copies: the share of each (11 to 14 of 100 ahead), every place whole, every text under its limit and with none of the words that address the player or count who arrived, every deal of three in two rows, each by its hint or by its short name, no two of the eight with the same number and spacing of lights, a flag that names no known place (none, and the ending reads without one), everybody whole and clear of the caption.
- [ ] 3.2 `test_otros_cuatro_solo.gd`, exactly 1 player, offline, through the shell: a landing at each of the four with its pages, the second scene of the pool the second time, the line outside the store followed by each of the libreta's landing lines, "Finales" with the eight known.
- [ ] 3.3 Over the net, a host in Spanish and a client in English who land at the movie shoot: the same pages and the same picture.
- [ ] 3.4 Captures looked at one by one: the four places in both languages, at 1, 4 and 9 people, with large letters, on a phone; the last crossing with the two voices; "Finales".
- [ ] 3.5 `docs/GAME_DESIGN.md` (endings), `docs/v2/new-content.md` (built), `tasks/otros-cuatro-sitios.md`.
- [ ] 3.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
