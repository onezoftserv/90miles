# Tasks

Built 2026-12-12 after `papo`. The calls are recorded in design.md, with no owner answers.

## 1. Dayana as content

- [x] 1.1 `CompanionData.aura_id` (pure content field). `resources/npcs/dayana.tres` (rule: `reef_traps`, islands 3 to 5, chance 0.6; HEAL_PER_NIGHT +30 within 6 tiles; the `tobillo` status cured by aloe and cloth), `dialogue/dayana_talk.tres`, `dialogue/dayana_libreta.tres` (Spanish first, English), `scenes/npc/looks/dayana.tres` (people parts, scrubs-teal ramp). Verified by `test_dayana.gd`.

## 2. The companion lot

- [x] 2.1 `CompanionLot`: the chance, one island of the range, at least one and at most 3, sha256 of the run seed. `NpcKeeper._place_all` stands a lot companion only on its planned island. Verified by `test_dayana.gd` and `test_dayana_solo.gd`.

## 3. The status, the cure, the skill

- [x] 3.1 `CompanionBody.statuses` (synced); `CompanionVitals.walk_factor`, `can_run`, `carried`, `skills_on`, `status_cured_by`, `stat_add`; the keeper's slowed walk; `may_ride` with the state. Verified by `test_dayana.gd`, `test_dayana_solo.gd` and `test_dayana_net.gd`.
- [x] 3.2 The cure through her talk point (`prompt_cure`, `cured`, `cure_missing`). Verified by `test_dayana_solo.gd` and `test_dayana_net.gd`.
- [x] 3.3 `CompanionSkill.heal_per_night_at` and `RestKeeper._heal` (siesta and sleep). Verified by `test_dayana_solo.gd` and `test_dayana_net.gd`.

## 4. The ending

- [x] 4.1 The `phone` slot in `ending_todos.tres`; her `phone` and `empty_chair` roles. Verified by `test_dayana.gd` and `test_dayana_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate dayana`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The test files mentioning papo, companion, npc, ending, summary, animo, stealth, patrol, fire, heal, rest or the run bot, one file at a time: 340 files, 3266 of 3267 passing on 2026-12-12. The one failure is `test_game_shell` reduce-flashes, known on clean main. `test_run_bot` 6/6, still pinned.

## 6. Follow-ups (not built)

- [ ] 6.1 Her heal for companions too (Papo parched and hurt).
- [ ] 6.2 Drawing a carried companion on the deck.
