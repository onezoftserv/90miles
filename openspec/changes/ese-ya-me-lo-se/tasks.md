## 1. What the summary says

- [x] 1.1 The host sends the one-liners its player has read with the run's state, and every summary passes them over
- [x] 1.2 The death and arrival one-liners are picked by one function (`RunSummary.joke`), alone or with friends
- [x] 1.3 All that a summary said is kept as read by whoever read it
- [x] 1.4 16 more one-liners, in Spanish and English
- [x] 1.5 "Pa' que no te pase a ti" on a friend's tip, one the reader has not read
- [x] 1.6 "Tu gente llegó, y te vale de Pescador." for whoever died before the others landed
- [x] 1.7 The profile has room for more lines among the ones read

## 2. Checks

- [x] 2.1 `test_ese_ya_me_lo_se.gd` with exactly 1 offline player, and `test_ese_ya_me_lo_se_net.gd` with real games: four runs in a row with the same seed, somebody who comes late, somebody who drowned before the landing
- [x] 2.2 The evening of six runs read again, the summary's suites, the English and the smoke run
