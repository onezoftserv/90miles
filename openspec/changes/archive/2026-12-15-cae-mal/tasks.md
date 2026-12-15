# Tasks: cae-mal

- [x] 1 `EffectApplier._apply_status`: POISON, SUNBURN and BLEEDING start a timed drain; the effect's conditions hold first, then its chance
- [x] 2 `SurvivalMeters.start_draining_status`, `status_drain_per_s`, `_drain_statuses` (never below the floor; a cure ends it)
- [x] 3 Data: guao's touch is SUNBURN, HEALTH −10 over 20 s; "burn" in English; `effect_maybe`
- [x] 4 Meters panel rows "Envenenao" and "Quemao"; the card says "A veces veneno"
- [x] 5 Tests: `test_cae_mal.gd` (8, solo); food, effect line, card, status, meters, bleeding, sábila and content suites re-run
- [x] 6 Run bot, careful solo (attentive, sight 11, seeds 1-20) on the stack without and with cae-mal: 16 and 15 wins (seed 18 died of hunger 40 s before landing); host and three clients: the four-player co-op check (`tools/net/coop_full_run.sh`, seed 1) passes on the whole stack of review fixes
