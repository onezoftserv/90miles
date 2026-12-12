# Tasks

Built 2026-12-12 after `yusnavy`. The calls are recorded in design.md, with no owner answers.

## 1. Tania as content

- [x] 1.1 `NpcSpawnRuleData.stand_by_hut`, `CompanionData.flees_squads` and `water_health_per_s` (pure content fields); `NpcKeeper` anchors a `stand_by_hut` rule on the hut. `resources/npcs/tania.tres` (island 2 by the post, chance 0.35; TEXT_FIND_RATE x2, PREDICT_PATROL_LOOP, flees squads), `dialogue/tania_talk.tres`, `dialogue/tania_libreta.tres`, `scenes/npc/looks/tania.tres`, the `fled`, `patrol_in` and `patrol_here` badge words. Dayana and El Chino at chance 0.5. Verified by `test_tania.gd` and `test_tania_solo.gd`.

## 2. Her skills

- [x] 2.1 `PatrolForecast`; `CompanionBadges.forecast_line`; her forecast talk lines. Verified by `test_tania.gd`, `test_tania_solo.gd` and `test_tania_net.gd`.
- [x] 2.2 `CompanionKeeper.party_factor`; `FoundPages.find_rate` and `islands_for`. Verified by `test_tania.gd` and `test_tania_solo.gd`.

## 3. Her need

- [x] 3.1 `CompanionState.fled` and `CompanionBody.fled` (synced); the keeper's `_flee_step`, `_water_near`, `_squad_landed`; talked back in `used`; `may_ride` refuses the fled; `CompanionNeed.FLED`. Verified by `test_tania.gd`, `test_tania_solo.gd` and `test_tania_net.gd`.

## 4. The ending

- [x] 4.1 Her `credits` role in *Todos*; the `last_wall` slot at the end of `ending_los_que_llegamos.tres` and `ending_solo.tres`. Verified by `test_tania.gd` and `test_tania_solo.gd`.

## 5. Checks

- [x] 5.1 `openspec validate tania`; import twice with no ERROR; smoke 0 problems.
- [x] 5.2 The companion, NPC, ending, summary, Ánimo, stealth, patrol, fire, heal and run bot files, one file at a time (results in the report). The lot bounds of `test_el_chino.gd`, `test_dayana.gd` and `test_yusnavy.gd` re-pinned with dated comments.

## 6. Follow-ups (not built)

- [ ] 6.1 More found texts in the table (the radio fragments, the letters), which her rate then doubles.
- [ ] 6.2 Walking back to the party by herself once the squad has gone a while.
- [ ] 6.3 A sea creature that really comes for a companion in the water.
