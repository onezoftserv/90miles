# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `RecipeData.dismantle_s`, `dismantle_returns` (a reference field); `ItemUseData.UseAction.TAKE_APART` and its verb in `hud_text.tres`; the prompt verb `dismantle`.
- [x] 1.2 `items/rain_catcher_kit.tres` with its icon (`tools/art/fixes/items/`, `tools/art/item_icons.json`); `recipes/rain_catcher_kit.tres`; the rule on `recipes/rain_catcher.tres`.

## 2. Code

- [x] 2.1 `Dismantle` and `RainCatcher.can_dismantle`; `rain_catcher_kit.tscn`. Verified by `test_desbaratar_solo.gd` (3 s and not 2.9; letting go; water first; a full inventory; downed; the kit up in 1 s and catching rain; taken apart).
- [x] 2.2 Host and client: the client's prompt offers the take-down, a client takes nothing down itself, the host's take-down removes the client's copy and the kit reaches the client's inventory. Verified by `test_lo_pesao_net.gd` (shared with `lo-pesao`). The kit's set-up and taking apart are not tested with a second peer (they run on the existing ground-craft and item-use paths).

## 3. After playing (owner)

- [ ] 3.1 Is 3 s right, and should the kit be lighter or heavier than its parts?
- [ ] 3.2 Should the bench's fire or a future shelter come down too?
