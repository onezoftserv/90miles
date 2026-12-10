# Tasks

Built on 2026-12-10 without waiting for owner answers; the calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `CalderoTable`, `CalderoIngredient`, `CalderoDish`; `resources/caldero.tres` (18 ingredient rows, 4 dish rows, the bad dish, the midday heat). Verified by `test_caldero.gd`.
- [x] 1.2 Items `caldero`, `sancocho`, `sancocho_salao`, `sancocho_sazonao`, `compota`, `mazacote` with icons (`tools/art/fixes/items/`, `item_icons.json`; `test_items.py` re-pinned 91 to 98 with the bundle's). `canned_food` leaves the pot.
- [x] 1.3 `hud_text.tres`: the verbs "Montar en la candela:", "Echar al caldero:", "Cocinar:", "Recoger" and the label "el caldero".

## 2. The pot

- [x] 2.1 `Caldero` on every `Fire` (set, add, cook, take back, spill), synced with the fire. Verified by `test_caldero.gd` (14 tests, 1 player offline, one on a generated reef) and `test_caldero_jaba_net.gd` (host, client and a late joiner).
- [x] 2.2 `Fire`: makes its pot, spills it when a fogatica dies. Existing fire tests unchanged (`test_fire.gd`, `test_fire_anywhere_solo.gd`, `test_fire_anywhere_net.gd`, `test_structure_sync.gd`, `test_structure_sync_net.gd`).

## 3. A fire at midday

- [x] 3.1 `FireHeat.warm` from `Fire.advance`. Verified by `test_caldero.gd` and `test_run_bot.gd` (seed 1 still wins).

## 4. Not done

- [ ] 4.1 A dedicated seasoning item (*ají*) and its place on the islands.
- [ ] 4.2 The pot as a find of its own (a trader's stock, a wreck galley row).
- [ ] 4.3 A cooking sound and a steam wisp over a full pot.
- [ ] 4.4 Read the three roguelikes' sources once `reference/` is cloned.
