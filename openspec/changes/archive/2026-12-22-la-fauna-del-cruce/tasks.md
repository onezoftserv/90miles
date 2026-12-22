## 1. Data and art
- [x] 1.1 `CreatureData.Behavior`: `CLING_THIEF`, `DRIFT_FIELD`, `LIGHT_LEAP`, `ESCORT_STRIKE`, `SURFACE_DIVE` appended after `CATCH_THIEF` (ladrones-de-pesca, PR 248)
- [x] 1.2 `remora.tres`, `medusas.tres`, `agujon.tres`, `cornuda.tres`, `cachalote.tres` with CROSSING spawn rules that leave out COAST
- [x] 1.3 Hand sources drawn by script, `creature_sheets.json` entries, sheets, `<id>_frames.tres`, `.import` files, licence blocks, `creature_art.tres` entries
- [x] 1.4 A journal note each in `apuntes.tres`; state sounds from the existing bank

## 2. Brains and the roll
- [x] 2.1 `cling_thief.gd`, `drift_field.gd`, `light_leap.gd`, `escort_strike.gd`, `surface_dive.gd`
- [x] 2.2 `CrossingCreatures.band_for_island`; the shell passes the real band to `CrossingCreatures.attach`

## 3. Tests
- [x] 3.1 `test_fauna_del_cruce_solo.gd` (1 player, offline): the band map, the roll by band, the remora's theft and shoo, the bloom stinging in its lane and missing out of it, the needlefish only at night by a lit fire, the hammerhead striking only a swimmer who stays in, the whale's Ánimo and wake
- [x] 3.2 `test_creature_content.gd` pins the five new behavior values; `test_game_shell.gd` keeps nothing off the sandbar
- [x] 3.3 GUT run in CI (Godot is not installed where this was written) (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)

## 4. Docs
- [x] 4.1 `docs/BESTIARY.md` rows 20, 21, 22, 24 and 25 marked built, with what is not built yet
