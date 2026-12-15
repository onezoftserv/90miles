# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `TrailTuning`, `resources/trail_tuning.tres`. Verified by `test_el_rastro.gd`.
- [x] 1.2 `creatures/hutia.tres`, `items/hutia_raw.tres` (cooks into `hutia_cooked`); `CreatureData.interact_tool_kind`; the `catch` row of `tool_verbs.tres`; prompt verbs `catch_creature`, `catch_creature_tool`. Verified by `test_el_rastro.gd`, `test_content_validator.gd`, `test_tool_verbs.gd`, `test_hud_text.gd`.

## 2. The trail

- [x] 2.1 `TrailKeeper.make_plan`: the roll, the kind, start, end and marks; the same on every peer. Verified on every island of the game by `test_el_rastro.gd`.
- [x] 2.2 `TrailKeeper`: marks found one after another by day, the end, night, the squall, the state sent to clients and joiners. Verified by `test_el_rastro.gd` (1 offline player; a client's `apply_state`).
- [x] 2.3 The ends: the hutía at the last mark, the ambush and its going home, the cache. Verified by `test_el_rastro.gd`.
- [x] 2.4 `TrailMark`: three kinds of print. Drawn only.
- [x] 2.5 `CreatureSpawner.setup` adds the keeper on every peer. Existing `test_creature_spawner.gd`, `test_island_creatures.gd`, `test_creature_net.gd` green.

## 3. The hutía

- [x] 3.1 `PassiveFlee`: notice, flee, leash, cornered, cower, catch. Verified by `test_el_rastro.gd`.
- [x] 3.2 Drawn from a shape by `CreatureMood`.

## 4. Not done

- [x] 4.1 A host-and-client test of `receive_state` over a real connection (the client side is tested through `apply_state`). Done: `test_el_rastro_net.gd` over ENet (2026-12-15).
- [ ] 4.2 Boot prints to a guards' camp and slide marks to a crocodile (neither exists).
- [ ] 4.3 Art for the hutía, the marks and the raw hutía's icon.
- [ ] 4.4 `docs/BESTIARY.md`, `docs/ITEMS.md` and `TASKS.md` lines (left to the merging session).
