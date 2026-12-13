# Tasks

Built 2026-12-12 after `el-chino`. The calls are recorded in design.md, with no owner answers.

## 1. Yusnavy as content

- [x] 1.1 `CompanionData.stone_range_tiles`, `stone_damage`, `stone_period_s`, `rope_cooldown_s`, `swim_injury_tiles`, `swim_injury_status_id` (pure content fields). `resources/npcs/yusnavy.tres` (reef cays 4 to 5 on the rocks, chance 0.35; THROWN_DAMAGE x3, stones within 6 tiles, ROPE_THROW within 10, the `brazo` status after a swim over 20 tiles), `dialogue/yusnavy_talk.tres`, `dialogue/yusnavy_libreta.tres`, `scenes/npc/looks/yusnavy.tres`, the `rest` badge word. Verified by `test_yusnavy.gd` and `test_yusnavy_solo.gd`.

## 2. His skill

- [x] 2.1 `CompanionThrow` (stone target and damage, rope target, swim length); the keeper's `_use_arm` (stones and the haul, each on its wait) and `call_out`. Verified by `test_yusnavy.gd`, `test_yusnavy_solo.gd` and `test_yusnavy_net.gd`.

## 3. His need

- [x] 3.1 The swim injury on landing; `CompanionVitals.resting` and `rest_cures`; the keeper's night ashore (`_night_turned`); `CompanionNeed.REST`; the `rest_needed` talk lines. Verified by `test_yusnavy.gd`, `test_yusnavy_solo.gd` and `test_yusnavy_net.gd`.

## 4. The lot and the run cap

- [x] 4.1 Yusnavy in the lot; `NpcKeeper` stands at most three companions a run, Papo counted. `test_el_chino.gd`'s lot test now allows three from the lot (dated comment). Verified by `test_yusnavy.gd`, `test_el_chino.gd` and `test_dayana.gd`.

## 5. The ending

- [x] 5.1 The `inning` slot in `ending_todos.tres` before the credits; his `inning` and `empty_chair` roles. Verified by `test_yusnavy.gd` and `test_yusnavy_solo.gd`.

## 6. Checks

- [x] 6.1 `openspec validate yusnavy`; import twice with no ERROR; smoke 0 problems.
- [x] 6.2 The companion, NPC, ending, summary, Ánimo, stealth, patrol, fire, heal and run bot files, one file at a time (results in the report).

## 7. Follow-ups (not built)

- [ ] 7.1 Thrown weapons for players (an item with `WeaponClass.THROWN`), with his THROWN_DAMAGE applied to the thrower beside him.
- [ ] 7.2 The *Pelota firmada* keepsake through the `NPC_REACHES_LAND` unlock.
- [ ] 7.3 A rocky key chain, and moving him there.
