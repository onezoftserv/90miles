# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `items/wreck_drum.tres`, `wreck_battery.tres`, `wreck_motor.tres` with hand-drawn icons (`tools/art/fixes/items/`, `tools/art/item_icons.json`); `recipes/raft_tanque.tres`; `heavy_loads.tres` with `HeavyTable` and `HeavyRow`; the prompt verb `carry_heavy`.

## 2. Carrying

- [x] 2.1 `HeavyLoads`, `HeavyLoad`, `HeavyHandle`; `PlayerBody.heavy_hands` and `heavy_factor`; `UsePlan.actor_reason`. Verified by `test_lo_pesao.gd` (solo: the slow share with run held, the trail, no item use, letting go; two at walking speed with the find between them; water and going down).
- [x] 2.2 Delivery and return: `BuildSite.take_unit`, `RaftJob.take_unit`, `Raft.end_job`; the float drum fitted alone; cargo to the next island; `loads_near` and `consume` for favours. Verified by `test_lo_pesao.gd`.
- [x] 2.3 Host and client: a find laid before the client came, heavy hands on the client's own player, used up, laid later; a client's own change reaches no one. Verified by `test_lo_pesao_net.gd`.

## 3. Where they lie

- [x] 3.1 `HeavyLoads.pick` and `furnish` from `SandbarIsland.furnish`. Verified by `test_lo_pesao.gd` over 20 and 40 generated reefs (the same twice, on its ground, away from the landing, clear of the cache; some reefs without; none on the sandbar).

## 4. After playing (owner)

- [ ] 4.1 Are 0.45, 0.35 and 0.3 slow enough to want a mate and fast enough alone?
- [ ] 4.2 A use of their own for the battery and the motor if the favour is not enough; the figurehead puzzle the study names as the showcase.
- [ ] 4.3 A rolling look and a sound; whether cargo should be lost with a broken raft.
