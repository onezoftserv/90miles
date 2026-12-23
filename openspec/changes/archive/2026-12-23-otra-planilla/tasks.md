## 1. Words

- [x] 1.1 84 lines in Spanish and English: `beat_la_captura.tres` and `beat_captura_us.tres`.
- [x] 1.2 Read by a second reader (true for one player and for several, formal where it is formal, fun and never cruel): 31 reworded, and five old lines that were wrong for a car or for several players.

## 2. Which way

- [x] 2.1 `CaptureScene._entry`: among equal entries, the one the host's player heard least lately.
- [x] 2.2 `RecuerdosKeeper` keeps the lines of a capture with the profile, and with a run left for later.
- [x] 2.3 The car's outcome only while the car is not sunk.

## 3. Checks

- [x] 3.1 `test_otra_planilla_solo.gd`, with exactly 1 player, offline: three captures in a run and two more runs through the real shell; eight on one island; one after a run was left and gone on with; the car sunk once; the same effects and next part in every way; every part a returning player meets has another way; every way speaks to one and to four.
- [x] 3.2 A host and a client in `test_capture_net.gd`: both read the way the host's player has not heard.
- [x] 3.3 The tests of the capture, the letter, Marisol, the dinghy and the cutters; the full suite in CI.
