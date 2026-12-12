# Tasks

Built 2026-12-12. Closes el-cajon's task 2.2 (decisions in design.md).

## 1. The stove goes to sea

- [x] 1.1 `RaftStove.to_sea` and `from_sea`, plus `Caldero.fresh_list`, `restore` and `lay`; `RaftStove.spill` removed, and a launch spills nothing. Verified by `test_el_cajon.gd` (`test_a_launch_takes_the_pot_to_sea`).
- [x] 1.2 `IslandRoutes.departure_stove` (`Raft.stove_to_sea`), `Crossing.launch(..., stove_state)` from `GameShell`, `CrossingStove.seed`. Verified by `test_fogon_a_bordo.gd` (through the shell).
- [x] 1.3 `CrossingStove`: burn down, squall douse, broken raft, play state `"stove"`, rebind, line. Verified by `test_fogon_a_bordo.gd`.

## 2. Eating at sea

- [x] 2.1 `StovePoint` (prompt `fogon_eat`, priority 1, yields to a leak in reach; draws the fogón's frames and the pot). Eating cooks the first portion and gives the dish's food and 4 morale. Verified by `test_fogon_a_bordo.gd` (1 player).
- [x] 2.2 A client's stove from the plan's fittings; a client's hold eats on the host. Verified by `test_fogon_a_bordo_net.gd`.

## 3. Landing

- [x] 3.1 `CrossingResult.stove` (host only), `IslandTravel._beached_stove`, `SandbarIsland.restove_raft`, `Raft.restove`. Verified by `test_fogon_a_bordo.gd` (sandbar to coast cay, eaten and not eaten).

## 4. Docs and checks

- [x] 4.1 `docs/GAME_DESIGN.md` §8 (the exception, the press order), `TASKS.md`, el-cajon's task 2.2 and its fogón sentence.
- [x] 4.2 Import clean twice, smoke run clean, `openspec validate fogon-a-bordo --strict`.
- [x] 4.3 Ran alone, one file at a time, every test file that mentions the crossing, the pot, the stove, the cajón or the raft.
- [ ] 4.4 The full suite and the run bot on the branch.

## 5. After playing

- [ ] 5.1 Whether 4 morale per portion and the stern-port spot feel right.
