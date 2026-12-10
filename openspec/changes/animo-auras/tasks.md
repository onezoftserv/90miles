# Tasks

Built on 2026-12-10 in the shared wave-2 checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `AnimoAura`, `AnimoAuraTable`, `game/resources/animo_auras.tres` (company, fire, virgen, balsa_rota, cruz, miedo). Verified by `test_animo_auras.gd`.
- [x] 1.2 `animo_aura_id` on `CreatureData`, `RecipeData`, `SetPieceData`; `fire.tres`, `small_fire.tres` name `fire`; `shore_soldier.tres` names `miedo`. Verified by `test_data_classes.gd`, `test_content_validator.gd`, `test_animo_auras.gd`.
- [x] 1.3 `set_pieces/virgen_del_cayo.tres`, `set_pieces/balsa_rota.tres`, Spanish first with English.

## 2. The rule

- [x] 2.1 `AnimoAuras.around` and `fill`; `MeterContext.aura_morale_per_s`, `aura_keeps_company`; `SurvivalRules.morale_rate`; `PlayerBody._meter_context`. Verified by `test_animo_auras.gd` and, unchanged, `test_survival_rules.gd`, `test_player_meters.gd`, `test_survival_solo.gd`, `test_coop_hands.gd`, `test_fire_anywhere_solo.gd` (its one failing test on 2026-12-10 is another change's morale cost, see the report).

## 3. Places

- [x] 3.1 `AnimoPlace`, `AnimoPlaces.pick_piece`, `setup`, `stand`; `SandbarIsland.furnish` adds the keeper. Verified by `test_animo_auras.gd` (the same cell twice, none on the sandbar or the secret cay, nothing sent with 1 player).

## 4. Checks

- [x] 4.1 `test_run_bot.gd` passes (5 tests). Import prints no error from these files.
