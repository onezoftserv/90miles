# Tasks

Built on 2026-12-10 in the shared wave checkout, without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `TeammatePointerTuning` and `game/resources/teammate_pointer_tuning.tres` (two tints, the name's colour, 3 blinks a second, 2 px name gap, 12 glyphs, 11 px steps, 6 tries).

## 2. The pointers

- [x] 2.1 `TeammatePointers`: targets, placing on the raft-site arrow's frame, getting clear, the downed emphasis and name, the hide rules. Verified by `test_teammate_pointers.gd` (a free place kept, a taken place stepped along its edge in 16 directions, no place means none, the name inside the frame and off the arrow in 32 directions).
- [x] 2.2 `run_hud.tscn` node and `run_hud.gd` wiring (`pointer_avoid_rects`, ticked after the raft-site arrow).
- [x] 2.3 Exactly 1 player, offline: nothing to point at, the raft-site arrow as before. Verified by `test_teammate_pointers.gd`.
- [x] 2.4 Host and client: an arrow for the teammate out of view on each peer; downed with the name; off every window and off the raft-site arrow at the same place; hidden under a list and a screen; none for the dead. Verified by `test_teammate_pointers_net.gd`.

## 3. Documents

- [ ] 3.1 `TASKS.md` line (reported to the lead; this wave does not edit it).
- [ ] 3.2 The full suite on the merged checkout (run by the lead).

## 4. After playing (owner)

- [ ] 4.1 Four players on a reef: is green against yellow enough, is the edge too busy, should a teammate at sea be pointed at?
- [ ] 4.2 With `reference/` cloned: whether Shattered Pixel Dungeon, Brogue CE or DCSS mark off-screen allies or an ally in danger; record it in design.md.
- [ ] 4.3 When companions have bodies in the world: add them to `targets()` for the solo case.
- [ ] 4.4 An own red arrow icon in the kit instead of the multiply tint.
