## 1. The bottle

- [x] 1.1 `items/bottle_note.tres`: a `TextData` (NOTE, NEXT_UNREAD, 4 handwritten papers: noventa, nos_pasamos, la_lista, la_corriente with clean bodies), a READ use (2 s, spends nothing)
- [x] 1.2 Icon drawn by hand in `tools/art/fixes/items/`, `item_icons.json`, built to `game/assets/art/items/`, licence blocks in both `License.txt`, `test_items.py` 133 → 134
- [x] 1.3 A row in `found_pages.tres`: the bottle beside `flotsam_line`, one island a run, from island 1, scaled by finds, chance 1
- [x] 1.4 Import twice and the smoke run pass

## 2. The wall

- [x] 2.1 The coast cay's post, sign "a": the real slogan becomes the gusano slogan with its charcoal reply (both languages)
- [x] 2.2 `test_sign_note.gd` and `test_sign_note_net.gd` read the new line

## 3. Tests

- [x] 3.1 `test_las_botellas.gd`: the bottle's data, every paper fits the sign-note card in both languages and soft, the curse swears and its clean bodies do not, no paper names a year, the row and `FoundPages.due`, NEXT_UNREAD order and start-over, the post's slogan, no wall or consignas slogan is a real one
- [x] 3.2 `test_las_botellas_solo.gd` (1 player, offline, through the shell): one bottle beside the flotsam line of the first reef island; picked up and read twice it opens the first two papers and gives +10 Ánimo once; no second bottle on the next island
- [x] 3.3 GUT on the touched tests, the art suite, import twice and the smoke run pass; the full GUT suite runs in CI

## 4. Docs

- [x] 4.1 `docs/LORE.md`'s table (rows 1.1 and 2), `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`
