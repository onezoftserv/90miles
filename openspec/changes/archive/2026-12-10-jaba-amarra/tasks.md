# Tasks

Built on 2026-12-10 without waiting for owner answers; the calls are in proposal.md "Calls made without the owner".

## 1. Inventory

- [x] 1.1 `InventorySlot.bundle`, `copy`; `Inventory.add_bundle`, `open_bundle`, `bundle_room`, `take_stack`; weight, spoilage, capture and hand-over see inside; the wire form. Verified by `test_jaba_amarra.gd` and the existing `test_inventory.gd`, `test_salpreso.gd`, `test_hand_over*.gd`, `test_food_net.gd` unchanged.

## 2. Data

- [x] 2.1 `JabaTuning` and `jaba_tuning.tres`; item `jaba_amarrada` with its icon; recipe `jaba_abierta`; `ItemUseData.UseAction.OPEN`.
- [x] 2.2 `hud_text.tres`: the use verb "Abrir", the prompts "Echar en la jaba:" and "Amarrar la jaba", the refusal "No te cabe na' de lo que hay en la jaba."

## 3. Making and opening

- [x] 3.1 `JabaAbierta` (put, tie, synced count, picked up while empty). Verified by `test_jaba_amarra.gd` (on a generated reef, 1 player offline) and `test_caldero_jaba_net.gd`.
- [x] 3.2 `ItemUser` opens through `Jaba`; the strip's refusal line; the card's contents row.
- [x] 3.3 Floats: `kept_overboard` on the item.

## 4. Not done

- [ ] 4.1 A sound for tying and opening, and a sprite for the open bundle (it is drawn with shapes).
- [ ] 4.2 The inspector's search and a bundle (owner's call: see design.md Risks).
- [ ] 4.3 A bundle adrift that can be chased (needs `lo-que-se-lleva-el-mar` to carry contents).
- [ ] 4.4 Read the three roguelikes' sources once `reference/` is cloned.
