## 1. The line

- [x] 1.1 `ReactionLine` and the step a client has seen in every message; tests, with a message that lies.

## 2. The strikes

- [x] 2.1 `CreatureWorld.line_wait_s` in every brain that strikes, the soldiers' hand and the boat's haul; tests with a friend's line and with exactly one player offline.

- [x] 2.2 A full windup is drawn as the strike, on every peer; tests.

- [x] 2.3 Animals that travel while they warn (sharks, hammerhead, needlefish) hold only their harm, at their quarry; a quarry that left the game while an animal rose at them or struck; the lunge heard with the jaws; a lunge past the leash bites as before; the thieving birds' warning; tests, each with exactly one player's timing unchanged.
- [x] 2.4 An animal that lies in wait is drawn and heard to bite as it lets go, at its widest and once; a test over four lines.

## 3. Checks

- [x] 3.1 Two copies over six lines before and after, ten steps back each (`tools/net/bad_line.py --acts dodge`).
- [x] 3.2 Import, the related tests, smoke, `openspec validate lo-esquivaste`; the full suite in CI.
