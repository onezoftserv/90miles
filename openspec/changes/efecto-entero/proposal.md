# Proposal: efecto-entero

## Why

`item-effects-runtime` (content-batch-3, 2026-11-14) listed effect fields the items were written with and nothing ran. Most have since been built by other changes (statuses with their drains in `cae-mal` and `bleeding-and-sabila`, cooking in `a-la-brasa`, pick-up effects in `world_item.gd`, rot in `de-que-fue`, identification in `fruta-roja`). Three are still dead data:

- The manchineel's `DRAIN_MULTIPLIER` (thirst ×2 for 60 s) is skipped with a warning, so the "little apple of death" costs only its poison.
- The beach mushroom's two outcomes share `roll_group` 1 ("heads or tails", its description says), but both run every time: 40% visions and an always-on +10 hunger.
- Wild tobacco needs a lit fire near, and without one the strip says only "Ahora no se puede."

## What changes

- `DRAIN_MULTIPLIER` runs: the subject's thirst or hunger drains `multiplier` times as fast for `duration_s`. A second one keeps the stronger multiplier and the longer time. The effect line says "Sed ×2".
- A use's roll groups are rolled once each (`EffectApplier.rolled`): one dice picks at most one outcome by weight; group 0 effects are untouched.
- A use refused for a missing lit fire says "Hace falta un fuego al lado." / "You need a fire close by."

## Capabilities

### Modified
- `crafting-inventory`: three new requirements.

## Impact

`survival_meters.gd`, `effect_applier.gd`, `item_user.gd`, `effect_line.gd`, `inventory_strip.gd`, `hud_text.gd` and `hud_text.tres`; new `test_efecto_entero.gd`; `test_effect_line.gd` now expects the "Sed ×2" part. No network message changes: meters are host-simulated and synced as before.
