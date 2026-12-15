# Tasks: palmas-al-viento

`el-alisio` follow-up 5.2, built 2026-12-13. The calls are in design.md, with no owner answers.

## 1. The lean

- [x] 1.1 `scripts/art/palm_wind.gd` (pure): the share of the lean the sky gives now (D1, D4), the side from the weather's push (D2), the skew with its sway and cell phase (D5), and the crown offset of a point under a skew (D6).
- [x] 1.2 `ArtTuning`: `palm_lean_rad`, `palm_lean_ease_s`, `palm_sway_rad`, `palm_sway_period_s`, set in `art_tuning.tres` (D8).
- [x] 1.3 `StructureLook`: a palm's palm, coconut and nest sprites skewed by `PalmWind` every step; `nest_point` follows the crown; no other kind skews.
- [x] 1.4 `CreatureLook`: a perched creature's feet on the leaning crown of the palm under it (D6).

## 2. The breeze

- [x] 2.1 `SoundBank`: `breeze_weathers` [`brisa`] and `wind_breeze` 0.35, in `sound_bank.tres`.
- [x] 2.2 `RunAmbience.levels(..., breeze)` and `RunAmbience.is_breeze`; `RunSounds._step_ambience` passes it (D7).

## 3. Tests

- [x] 3.1 `test_palmas_al_viento.gd`: the share, the side, the sway and its bounds, the phase, the period against the day, reduced flashes, the shipped brisa; a palm look's three sprites and nest point in the brisa and in calm, a workbench never skewed, a perched gull on the leaning nest; the ambience levels.
- [x] 3.2 `test_palmas_al_viento_solo.gd` (exactly 1 player, offline, through the shell): the brisa on an island leans every palm east and plays the wind at `wind_breeze`; calm stands them up and silences it.

## 4. Checks

- [x] 4.1 `openspec validate palmas-al-viento`; import with no ERROR.
- [x] 4.2 The art, structure, creature, weather and audio GUT files one at a time: 58 files, 617 of 617 passing on 2026-12-13 (the two new files 17 of 17).
- [x] 4.3 A contact sheet of the three palm looks leaning, from the game's own looks, in project files: `palm-wind/palmas_al_viento_contact_x3.png`, drawn by the real `StructureLook` on a virtual display (the project's gl_compatibility renderer): calm, then the brisa at four sway moments (skew 0.07 to 0.13), coconuts and nests on the crowns, checked by eye.
- [x] 4.4 `el-alisio` tasks 5.2 ticked; `TASKS.md` entry.
