# Tasks

Third DST pass, built 2026-12-11 without owner answers (calls in proposal.md). Depends on `la-pelea`.

## 1. Boss

- [x] 1.1 `TigerHunt`, behavior `TIGER_HUNT`, `el_tigre.tres`, the chain's `boss_id`, `island_indices`. Verified by `test_el_tigre.gd`, `test_creature_content.gd` (re-pinned), `test_creature_spawner.gd`.
- [x] 1.2 The ram at launch. Verified by `test_el_tigre_solo.gd` (`ram_for` on island 5 and 3).
- [x] 1.3 `BossBar`, boss health synced. Verified by `test_el_tigre_solo.gd`.
- [x] 1.4 The full suite and the run bot on the branch. (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)

## 2. After playing

- [ ] 2.1 Its own art (one eye, the float on its tail), a ram sound, a bar sound cue on first sight.
- [ ] 2.2 The burning tarp and the dawn dolphins as counters.
- [ ] 2.3 A crossing-out stage where it follows the raft (DST's Malbatross), once crossings have room for a fight.
