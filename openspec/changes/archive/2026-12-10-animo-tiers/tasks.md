# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `AnimoTier`, `AnimoTuning` (`game/scripts/animo/`) and `game/resources/animo_tuning.tres`: three tiers, forced-vision and phantom numbers, the words. Verified by `test_animo_tiers.gd`.
- [x] 1.2 `rum.tres`: a `HALLUCINATING` dose that takes two swigs. Re-pinned: `test_food_items.gd` (rum's first use).

## 2. Meters (host)

- [x] 2.1 `SurvivalMeters.animo_tier`, `animo_tier_changed`, `animo_tier_data()`; `hallucinating` from the tier or the status. Re-pinned: `test_survival_rules.gd` "a fire ends the hallucinations" (two fires).
- [x] 2.2 The Hundío energy drain and its floor.
- [x] 2.3 `force_vision`, `take_vision_dose`, the sunstroke trigger, the cure. Verified by `test_animo_tiers.gd`.
- [x] 2.4 `EffectApplier`: `APPLY_STATUS` for `HALLUCINATING`, with its chance rolled; listed in `INTERPRETED` and `EffectLine.HANDLED`.

## 3. Drawing (every client)

- [x] 3.1 `Aparecidos`: the pure schedule. Verified by `test_aparecidos.gd` (pinned for run seed 1).
- [x] 3.2 `AparecidosView`: figure, water shape, false arrow, false chip, dispel, the teammate mark; made in `RunHud.bind`.
- [x] 3.3 `AnimoVeil` and its shader in `MetersHud`; the Ánimo row's label as the mark; the row shows while seeing things.

## 4. Tests

- [x] 4.1 `test_animo_solo.gd`: exactly 1 player, offline.
- [x] 4.2 `test_animo_net.gd`: host and client; only the affected player's view shows them, the other shows the mark.
- [x] 4.3 Smoke run clean.

## Not done

- [ ] Sound for a phantom or a tier change (no cue added).
- [ ] The mark on the teammates window (`TeammateBlock`); the dots over the body are the only co-op tell.
- [ ] Roll groups (the mushroom's hunger still always applies).
- [ ] A host-and-client run by hand in the real game; the veil's look has not been seen on screen, only its levels tested.
