# Tasks

Built on 2026-12-10 in the shared wave-2 checkout, on top of `animo-auras`.

## 1. Data and rule

- [x] 1.1 `DueloTuning`, `game/resources/duelo_tuning.tres`. `SurvivalMeters.morale_ceiling`, `luto_marks` (additive). `Luto`. Verified by `test_luto.gd` (the ceiling per death and its limit; the clamp; the island of the death is too soon).
- [x] 1.2 `duelo_lines.tres` pools `luto_rite`, `memorial_rite`, `rite_cross`; `hud_text.tres` verbs and labels `rite_cross`, `rite_flower`. Verified by `test_luto.gd` (both languages, no number, no shouting), `test_hud_text.gd`, `test_content_validator.gd`.
- [x] 1.3 `SetPieceData.memorial`; `balsa_rota.tres` is one.

## 2. A death and the rite

- [x] 2.1 `AnimoPlaces._on_died` (the -30 and the weight), `can_hold_rite`, `rite_form`, `_on_rite`, `apply_rite`; `RitePoint`. Verified by `test_luto.gd` (everyone alive carries it; 2 driftwood plant a cross; no wood casts a flower; whoever stands within 5 tiles is in it; a memorial is tended once).
- [x] 2.2 Solo: no luto, the shore offers nothing, the rite beside a wreck gives Ánimo and a libreta line through the shell. Verified by `test_luto.gd`, exactly 1 player, offline.
- [x] 2.3 Two peers: the weight, the rite and a joiner's state. Verified by `test_duelo_net.gd`.

## 3. HUD

- [x] 3.1 `AnimoVeil` label, `MetersHud.row_shown`. Verified by `test_luto.gd`, and unchanged `test_meters_hud.gd`, `test_meters_rows.gd`, `test_animo_tiers.gd`.

## 4. Not done

- [ ] 4.1 A sound for the rite (no cue fits; none was added).
- [ ] 4.2 A hint that the rite exists beyond the label, the libreta's mourning line and the flowers.
