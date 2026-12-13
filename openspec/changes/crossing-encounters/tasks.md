## 1. Data and art
- [x] 1.1 `EncounterTuning`, `encounter_naufrago.tres` and `encounter_tortuga_enredada.tres` (chance, stage step, min stage, cheer, sorrow, gifts, words); the crossing tuning's `encounters`
- [x] 1.2 `naufrago` and `tortuga_enredada` in the crossing tuning's flotsam table with weight 0
- [x] 1.3 Hand-drawn 16x16 `sea/naufrago.png` and `sea/tortuga_enredada.png` (master palette, black outline), licence blocks, mood recipe entries

## 2. Crossing
- [x] 2.1 `CrossingPlan._roll_extras` adds the encounters after the bottle; `EstrechoPass` never turns one into a shark pass
- [x] 2.2 `CrossingEncounter`: take (Ánimo, gift), step (lost), read, rebind, line
- [x] 2.3 `Crossing.take_flotsam`, `flotsam_name`, play state, rebind, host step; HUD line; hazards draw the sprite

## 3. Tests
- [x] 3.1 `test_crossing_encounters_solo.gd` (1 player, offline): data, plan odds, castaway pulled aboard and left behind, turtle freed, client mirror
- [x] 3.2 `test_crossing_art.gd` keeps the 9-rows rule for the encounters' sprites

## 4. The pod (el-cardumen)
- [x] 4.1 `encounter_cardumen.tres` (cheer 12, sorrow 0, no gift) and `sea/cardumen.png`
- [x] 4.2 Test: the pod cheers a lone rider and gives nothing to carry
