# Tasks: los-erizos

## 1. The creature

- [x] 1.1 `StaticHazard` (design.md D2): SET and BRISTLE, a prick per player per bristle, swimmers spared.
- [x] 1.2 `CreatureWorld.wears_negator` reads ITEM_WORN → NEGATE from worn slots (D3).
- [x] 1.3 `creatures/erizos.tres`: reef shallows 2 to 3 (+1 from stage 4), 3 health, 5 damage, 3 s bristle, the sandals' counter, sight line, description, hint (D4).

## 2. The sandals

- [x] 2.1 `recipes/chancletas.tres` (tire + rope, blade) and Ramón's `goma` (D5); sandals and tire come off `test_item_sources.gd`'s waits-on list.

## 3. Art

- [x] 3.1 `tools/art/fixes/creatures/erizos.png` and its sheet in `creature_sheets.json`, built with `creatures.py`; `erizos_frames.tres`; CreatureArt entry; `License.txt` (D6). `python3 -I -m pytest -q tools/art/test_creatures.py` passes.

## 4. Tests

- [x] 4.1 `test_los_erizos.gd`: the data; a step pricks once per bristle and it never moves; a swimmer and a step aside are safe; worn sandals stop it, carried ones do not; the recipe and Ramón's tire.
- [x] 4.2 `test_los_erizos_solo.gd`: exactly 1 player, offline, through the shell: sandals made at the sandbar's bench, urchins in island 3's shallows, barefoot pricked, with the sandals on not.
- [x] 4.3 Re-pinned `test_craft_list.gd`; the full suite locally.
