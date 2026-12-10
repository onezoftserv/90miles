# Tasks

Built on 2026-12-10 in the wave-2 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `ItemCardTuning` (`game/scripts/ui/item_card_tuning.gd`) and `game/resources/item_card_tuning.tres`: size, limits, spoilage field names, tag notes, tool phrases, words (es/en), `problems()`. Verified by `test_item_card.gd`.
- [x] 1.2 The `item_card` input action (V, left stick click) in `project.godot`. Verified by `test_item_card.gd` and the existing `test_input_map_hud.gd` (no input bound twice).

## 2. Rows

- [x] 2.1 `EffectLine.parts` (uncut parts, `plain`); `EffectLine.text` unchanged. Verified by the existing `test_effect_line.gd` and `test_cooling_food.gd`.
- [x] 2.2 `ItemCardText`: weight, uses left, uses and what they ask for, capabilities, tool verbs, fuel, spoilage (defensive), pickup effects, tag notes, recipes, stack, description; wrapping; trimming. Verified by `test_item_card.gd` (real items, every item of the game in both languages fits its rows).

## 3. On the HUD

- [x] 3.1 `ItemCard` and the strip's card parts (hold to show, hint, rebuild only on change, hidden under a screen or without the input). Verified by `test_item_card.gd` with exactly 1 player (fits 640×360, clear of the meters, clock, notice row, item line and slots; changes nothing).

## 4. Left open

- [ ] 4.1 Hand test on a real screen: is a hold comfortable on a gamepad's stick click, and are 10 rows readable mid-run.
- [ ] 4.2 Read how SPD, Brogue CE and DCSS lay out an item's description once `reference/` is cloned, and record it in design.md.
- [ ] 4.3 Rows for worn slots, passive modifiers and cooking when the simulation applies them.
