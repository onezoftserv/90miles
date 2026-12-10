# Tasks

Built on 2026-12-10 in the shared wave checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 Calor effects in `coco.tres` (-20, -20 to a teammate, -10 cracked), `mango.tres` (-10), `guanabana.tres` (-12), `sea_grapes.tres` (-4). Verified by `test_cooling_food.gd`, `test_content_validator.gd`.

## 2. Use path

- [x] 2.1 `UseOutcome.cools` and `tried`: a cooling is weighed like a gain. Verified by `test_cooling_food.gd` (fruit at a full belly with heat to lose; refused with none; never below 0), `test_wasted_uses.gd`, `test_item_user_check.gd`.
- [x] 2.2 The effect line names it. Verified by `test_cooling_food.gd`; re-pinned with dated comments: `test_effect_line.gd`, `test_wasted_uses.gd`, `test_food_items.gd`.

## 3. Open

- [ ] 3.1 Rum and hot cooked food raising Calor.
- [ ] 3.2 `docs/ITEMS.md` food tables and `TASKS.md` (lines handed to the lead).
