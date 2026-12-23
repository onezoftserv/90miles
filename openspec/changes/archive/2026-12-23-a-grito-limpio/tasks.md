## 1. Words

- [x] 1.1 70 lines in Spanish and English: further ways of 29 shouts, two more quarrels.
- [x] 1.2 Read by a second reader (true whenever the shout is made, Cuban voice, English): 44 reworded.

## 2. Who picks them

- [x] 2.1 `NpcTalk.ways` and `Gritos.line`: a way at the first line, kept to the last; lines that take turns by line.
- [x] 2.2 `NpcKeeper.call_out`, `CompanionKeeper.call_out` and `call_routes`, `BalserosKeeper.bicker` ask it.

## 3. Checks

- [x] 3.1 `test_a_grito_limpio.gd`, with exactly 1 player, offline: every shout has its ways, in both languages, three rows at most; another way in each run and then the one read longest ago; the two warnings together; one quarrel after another; hunger in other words; the plain words with no profile.
- [x] 3.2 The tests of the people ashore and the companions; the full suite in CI.
