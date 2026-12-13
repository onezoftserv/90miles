# Tasks: la-herida

## 1. The rule

- [x] 1.1 `PeleaTuning.creature_drain_per_s` (status -> health a second; `pelea_tuning.tres` BLEEDING 1.0).
- [x] 1.2 `Creature.cut(seconds, per_s)` (the longer time, the stronger rate), `bleed_left_s` / `bleed_per_s` on the host, synced `bleeding`; `advance` bleeds first; death by bleeding through `_die()`.
- [x] 1.3 `Pelea.wound(weapon, creature)` after a hit that did not kill.

## 2. What every peer sees

- [x] 2.1 `BleedDrops` drawing child of every creature (red drops while `bleeding`).

## 3. Tests and checks

- [x] 3.1 `test_la_herida.gd`: the data (bottle's cut, the tuning's rate); a cut and its drain; the longer time; bleeding under a net and asleep; no new turn; bleeding kills (loot, count); a knife leaves no cut; other effects do nothing; a boss bleeds.
- [x] 3.2 `test_la_herida_solo.gd`: exactly 1 player, offline, through the session on a real reef: the bottle cuts a moray, it drips and bleeds, a second hit and the bleeding kill it, its loot lands.
- [x] 3.3 `test_la_herida_net.gd`: a client's bottle cut, swung by the host for that client's player, bleeds the moray on the host; the client sees it drip while the cut runs and stop when it ends, from the synced bit alone.
- [x] 3.4 `openspec validate la-herida`; import twice with no ERROR; smoke 0 problems; related suites; run bot bands (careful, veteran, novice). Done 2026-12-13 on main 8283c731 with `la-pesquera`, `el-lazo` and `el-mapa`: valid, import clean, smoke 0, 25 files (168 tests) pass, `test_run_bot` 6 of 6. Bands not re-measured: the run bot never swings the broken bottle, so none of its runs changes.
- [x] 3.5 Docs: ITEMS.md (the broken bottle), BESTIARY.md (bleeding on creatures), TASKS.md (`player-weapons` closed).
