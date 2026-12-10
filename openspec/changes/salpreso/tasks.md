# Tasks

Built on 2026-12-10 in the shared wave-2 checkout, without owner answers (calls in proposal.md).

## 1. Data

- [x] 1.1 `ItemData.spoil_s`, `dries_into`, `dry_time_s`; `spoil_s` on 12 foods, drying on raw fish, lobster and crab. Verified by `test_data_classes.gd`, `test_content_validator.gd`, `test_salpreso.gd`.
- [x] 1.2 `FoodTuning` and `food_tuning.tres`; `items/salt.tres` (icon `salt.png`, drawn by hand); `recipes/tendedero.tres`; `RecipeData.ground_in_hand_ids`.
- [x] 1.3 `hud_text.tres`: "pasao", "podrío", "Tender al sol:", "Recoger del tendedero:".

## 2. Spoilage

- [x] 2.1 `InventorySlot.spoil_left_s`, `Inventory.add/spoil/hand_unit/take_from_slot/to_net/from_net`, `PlayerBody._tick_meters`. Verified by `test_salpreso.gd`, `test_inventory.gd` unchanged.
- [x] 2.2 `Spoilage`, `ItemUser.use`, the item line and the icon tint. Verified by `test_salpreso.gd`, `test_item_user.gd`, `test_inventory_strip.gd`.
- [x] 2.3 Host to client. Verified by `test_food_net.gd`.

## 3. Keeping it

- [x] 3.1 `FoodSpots` salt crusts, called from `SandbarIsland.furnish`; salting by the salt's use. Verified by `test_salpreso.gd` on a generated reef.
- [x] 3.2 `Tendedero`, `FoodPoint`, the in-hand ground recipe in `Crafter.ground_recipe`. Verified by `test_salpreso.gd` (built on a reef with no bench), `test_fire_anywhere_solo.gd`; `test_crafting_solo.gd` re-pinned.
- [x] 3.3 The run bot, seed 1 attentive solo: wins with no change to the bot (`test_run_bot.gd` 5/5).

## 4. Documents

- [x] 4.1 `docs/ITEMS.md` "Food that keeps".
- [ ] 4.2 The full suite on the merged branch (the lead runs it).

## 5. After playing (owner)

- [ ] 5.1 Are 900 s for raw catch and 40 % for pasado felt at all in a run? Should the sun speed it up?
- [ ] 5.2 Read the three roguelikes' food code in `reference/` and record it in design.md.
- [ ] 5.3 Close the gap of salting rotten fish; spoil food in chests and on the ground if stashes become a larder.
