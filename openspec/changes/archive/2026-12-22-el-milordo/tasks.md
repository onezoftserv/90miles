## 1. The sugar and the milordo

- [x] 1.1 `ItemUseData.UseAction.MIX`, appended, and its verb in `hud_text.tres` (*Batir* / *Stir*)
- [x] 1.2 `items/azucar.tres`: a material, stacks to 5, `spawn_weight` 0, one *Batir* use (5 s): a rain cup in the bag, take the cup, give a milordo
- [x] 1.3 `items/milordo.tres`: a drink, thirst +20, Ánimo +3 once a day, no tags, stacks to 4, `spawn_weight` 0
- [x] 1.4 The freighter hull's loot: 1 to 2 sugars in its `cocina` group
- [x] 1.5 Icons drawn by hand in `tools/art/fixes/items/`, `item_icons.json`, built to `game/assets/art/items/`, licence blocks in both `License.txt`, `test_items.py` 136 → 138
- [x] 1.6 Import twice and the smoke run pass

## 2. Tests

- [x] 2.1 `test_el_milordo.gd`: both items' data and numbers, the use's condition and effects (a rain cup, never a seawater cup), the milordo never revives and is no meal, the hull's loot row, the verb in both languages, Cuban speech, the validator
- [x] 2.2 `test_el_milordo_solo.gd` (1 player, offline, through the shell): the sugar lies by the hull and is picked up alone; with a seawater cup it has nothing to do; with a rain cup it makes a milordo with no bench; the milordo gives +20 thirst and +3 Ánimo, and a second the same day no more Ánimo
- [x] 2.3 `test_gear_items.gd`: the sugar is shipped, no longer batch 11's
- [x] 2.4 GUT on the touched tests, the art suite, import twice and the smoke run pass; the full GUT suite runs in CI

## 3. Docs

- [x] 3.1 `docs/LORE.md`'s table (row 3), `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `docs/ISLANDS.md`, `TASKS.md`
