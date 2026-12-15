# Tasks: suelta-a-tiempo

- [x] 1 Build presses (host and clients) last half of `Raft.LAUNCH_HOLD_S` (`BUILD_PRESS_S`)
- [x] 2 Check after each build: same island, no crossing started (`Crossing.next_serial`)
- [x] 3 `_ashore` counts a launched player as not ashore (`session.has_left`)
- [x] 4 Each island starts calm (`_calm_sky`)
- [x] 5 Riders lie flat while a cutter's pass is under way (`_lie_flat_through_the_cutter`)
- [x] 6 The four-player run plays seed 1 to the summary locally
