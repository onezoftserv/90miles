## 1. Words

- [x] 1.1 86 lines in Spanish and English: 18 hails, two more ways of eleven lines of a crossing, two more openings of the Straits (with and without the fisherman), two more ways of six things the player says; and, after a second count, 28 more for what comes several times a run (the rock, the Gulf Stream, a swell, the bow, the paddle, the crabs).
- [x] 1.2 Read by a second reader (true where it shows, the same instruction, Cuban voice, no joke twice): 26 reworded, and 15 of the 28 that came later.

## 2. Who picks them

- [x] 2.1 The crossing's lines ask `LineWays`; the second rock, swell or course of a crossing has a way of its own.
- [x] 2.2 `EstrechoTuning.opening_more` and `fisherman_opening_more`: whole openings.
- [x] 2.3 The smoke, the crabs and the gull ask `OtrosOjos`.

## 3. Checks

- [x] 3.1 `test_con_mas_cuento_solo.gd`, with exactly 1 player, offline: every way in both languages and none twice; the Straits' pages from one way; the warning, the paddle and the squall from crossing to crossing; the second rock and the second swell; the plain words with no memory.
- [x] 3.2 `test_letra_entera.gd` lays out the new lists; `test_con_otros_ojos.gd` counts the new topics; the full suite in CI.
