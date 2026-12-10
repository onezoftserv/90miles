# Tasks

Built on 2026-12-10 in the wave-3 shared checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `CocoDropTuning` and `game/resources/coco_drops.tres`. Verified by `test_cocos_al_viento.gd` (`test_the_numbers_are_data`).

## 2. The keeper

- [x] 2.1 `CocoDrops`: gusts from the sky, the countdown, `shake`, landing, the knock, the pick-up; added in `SandbarIsland.furnish`. Verified by `test_cocos_al_viento.gd` (the keeper exists and lays nothing when made; still air; the gusts follow the sky; a shadow, then the coconut; the knock from island 3 and its floor; a bare palm, a far player, a palm climbed while it fell; the squall's share).
- [x] 2.2 The shadow and the fall drawn on every peer; the landing cue. Drawing is exercised by the tests' steps; the look itself is unchecked by a test.
- [x] 2.3 Host and client: the client gets the shadow, lays nothing, takes nothing from its palm, and cannot shake. Verified by `test_cocos_al_viento_net.gd`.

## 3. Checks

- [x] 3.1 Exactly 1 player, offline, on the real sandbar: `test_solo_a_shadow_warns_then_a_coconut_lies_there_and_nobody_is_knocked_on_island_1`.
- [x] 3.2 The existing palm, sandbar and weather tests.
- [ ] 3.3 The run bot's pinned seed (see the build report for the result on the shared checkout).
- [ ] 3.4 The full suite on the merged branch (run by the session that merges the parallel slices).

## 4. After playing (owner)

- [ ] 4.1 Is 1.8 s enough to read and step aside in co-op lag? Is 6 Salud felt?
- [ ] 4.2 Clone `reference/` and check how SPD, Brogue CE and DCSS mark a cell before a hazard lands; record it in design.md.
- [ ] 4.3 Decide: a coconut sound of its own, a line from the player who is hit, palms that sway in the gusts.
