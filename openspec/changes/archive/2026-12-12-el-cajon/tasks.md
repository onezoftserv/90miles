# Tasks

Built 2026-12-11 from the review's step 1 (calls in proposal.md).

## 1. El cajón

- [x] 1.1 `VESSEL_LOCKER_SLOTS`, `VESSEL_STOVE` stats and `VesselFittings.set_value`; fitting cap 10. Verified by `test_el_cajon.gd` (data, every fitting fits).
- [x] 1.2 `raft_cajon.tres` and `RaftLocker` on the raft, beside the work point. Verified by `test_el_cajon.gd` (1 player, offline, through the real raft).
- [x] 1.3 Host intents `request_cajon_put` and `request_cajon_take` in `CoopSession`; contents to every peer. Verified by `test_el_cajon_net.gd` (host and client).
- [x] 1.4 `CajonPanel` on the HUD window kit, opened by `InteractPrompt.cajon_pressed`. Verified by `test_el_cajon.gd` (solo HUD) and `test_el_cajon_net.gd` (client HUD).
- [x] 1.5 Cargo crosses with the raft (`IslandTravel.stow_cargo`, `_take_cargo`, `SandbarIsland.restock_raft`), turning at sea and lost with the raft. Verified by `test_el_cajon.gd` (through the shell, sandbar to coast cay).

## 2. El fogón de lata

- [x] 2.1 `raft_fogon.tres` and `RaftStove`: lit with a stick and tinder, the pot cooks on it, it burns out, and a launch spills the pot. Verified by `test_el_cajon.gd` and `test_el_cajon_net.gd`.
- [x] 2.2 Cooking at sea during a crossing: built by `fogon-a-bordo` (2026-12-12), which also replaces the launch spill below. Verified by `test_fogon_a_bordo.gd` and `test_fogon_a_bordo_net.gd`.

## 3. Checks

- [x] 3.1 Re-run alone every test file that loads the raft, fittings, island travel, the HUD prompt or the HUD text.
- [x] 3.2 Import clean, smoke run clean, `openspec validate el-cajon --strict`.
- [ ] 3.3 The full suite and the run bot on the branch.

## 4. After playing

- [ ] 4.1 Art for the cajón and the fogón (now drawn boxes in the master palette), and their icons on the raft's deck.
- [ ] 4.2 Whether 6 stacks and 240 s feel right.
