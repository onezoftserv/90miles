# Tasks

Built 2026-12-12 after `dayana`. The calls are recorded in design.md, with no owner answers.

## 1. El Chino as content

- [x] 1.1 `NpcSpawnRuleData.stand_terrains`, `CompanionData.fire_fear_tiles` and `fire_fear_aura_id` (pure content fields). `NpcPlacement.cell_for` takes the terrains. `resources/npcs/el_chino.tres` (island 2 in the scrub, chance 0.6; PATROL_SPOT_TIME +1.5 within 6 tiles; fire fear within 6 tiles), `dialogue/el_chino_talk.tres`, `dialogue/el_chino_libreta.tres`, `scenes/npc/looks/el_chino.tres`, the `candela_de_noche` row in `animo_auras.tres`, the `fire` badge word. Verified by `test_el_chino.gd` and `test_el_chino_solo.gd`.

## 2. His skill

- [x] 2.1 `CompanionSkill.modifiers_near`; `PatrolWatch.step` and `PlayerBody.spot_fraction` feed it to `SpotMeter.stealth_bonus_s`. Verified by `test_el_chino.gd`, `test_el_chino_solo.gd` and `test_el_chino_net.gd`.

## 3. His need

- [x] 3.1 `CompanionVitals.frightened`; the keeper's host step sets `afraid`; `CompanionState.afraid` and `CompanionBody.afraid` (synced); the fear aura first in `aura_of`; `CompanionNeed.FIRE`; the `fire_afraid` talk lines. Verified by `test_el_chino.gd`, `test_el_chino_solo.gd` and `test_el_chino_net.gd`.

## 4. The ending

- [x] 4.1 The `credits` slot at the end of `ending_todos.tres`; his `credits` and `empty_chair` roles. Verified by `test_el_chino.gd` and `test_el_chino_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate el-chino`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The same set plus the El Chino and spot meter files, one file at a time: 343 files, 3278 of 3279 passing on 2026-12-12. The one failure is `test_game_shell` reduce-flashes, known on clean main. `test_run_bot` 6/6, still pinned.

## 6. Follow-ups (not built)

- [ ] 6.1 A mangrove chain, and moving him there.
- [ ] 6.2 Walking away from the fire's light instead of sulking beside it.
- [ ] 6.3 Patrols that see companions (his hiding would then cover himself too).
