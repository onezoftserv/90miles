## 1. Reading a found text

- [x] 1.1 `CoopSession.text_read(player, text_id)` (host); `ItemUser`: a READ use of a `TextData` is a read: `check` is OK while the text has pages (NOTHING_TO_DO with none), `use` emits `text_read` and spends nothing
- [x] 1.2 `Lectura` (`game/scripts/crafting/lectura.gd`): attached by the shell beside `FoundPages`; host picks pages (`pages_for`: ALL_IN_ORDER, NEXT_UNREAD with start-over, RANDOM_ONE by weight with run-seeded dice), the first read's Ánimo and read effects once a peer and text, `receive_pages` to the reader (checked); every peer opens the pages one at a time in its sign-note card on an unseen paper that follows the reader; pause, going down, leaving or a screen ends it
- [x] 1.3 `TextData` and `ItemData` docs: a text is read through its READ use
- [x] 1.4 Import twice, the smoke run and GUT on the touched tests pass

## 2. The texts and where they lie

- [x] 2.1 `items/diario_periodo_especial.tres` (DIARY, NEXT_UNREAD, 4 handwritten pages) and `items/sobre_tres_generaciones.tres` (LETTER, ALL_IN_ORDER, 5 pages), each with a READ use (2 s, spends nothing)
- [x] 2.2 Icons drawn by hand in `tools/art/fixes/items/`, `item_icons.json`, built to `game/assets/art/items/`, licence blocks in both `License.txt`
- [x] 2.3 `FoundPage.chance` and `FoundPages.comes_up`; rows in `found_pages.tres`: the diary beside `hamaca_dura`; the envelope beside `keepers_house` and `hamaca_dura` at 0.4 (one island a run, not scaled)
- [x] 2.4 `pois/hamaca_dura.tres` description: the rotten hammock is what is left of someone's camp
- [x] 2.5 Import twice, the smoke run and GUT on the touched tests pass

## 3. Tests

- [x] 3.1 `test_el_diario_y_el_sobre.gd`: the two texts' data, every page fits the sign-note card, the rows, the roll (stable, about 40%), pick modes, `ItemUser.check`
- [x] 3.2 `test_el_diario_y_el_sobre_solo.gd` (1 player, offline, through the shell): the diary beside the hammock; reading it opens a page a read with +10 Ánimo once; the envelope's five pages in order; pause ends the reading
- [x] 3.3 `test_el_diario_y_el_sobre_net.gd`: a client's read reaches only the client, the morale lands on the host's body once, a client's own `receive_pages` to the host is refused
- [x] 3.4 Re-pins the change causes (icon counts)
- [x] 3.5 Import twice, the smoke run and the full GUT suite pass

## 4. Docs and checks

- [x] 4.1 `docs/ISLANDS.md` (mangrove "Built as" paragraph, the keeper's house), `docs/ITEMS.md`, `docs/CHARACTERS.md`, `docs/LORE.md`'s table, `TASKS.md`
- [x] 4.2 The four Python tool suites and `openspec validate` pass
- [x] 4.3 Bands, paired (main against this change, same seeds): shipped careful and four, mangrove heading careful and four; design D10
- [x] 4.4 Import twice, the smoke run and the full GUT suite pass on the final tree
