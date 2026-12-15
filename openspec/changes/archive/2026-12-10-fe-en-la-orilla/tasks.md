# Tasks

## 1. Data

- [x] 1.1 `FeTuning` and `fe_tuning.tres` (window, who sees, lanes, pace, the line, the view's numbers).

## 2. The rule

- [x] 2.1 `FalseShore`: last crossing only, the window, the side, who sees the false lights, off course and the clock's pace. Verified by `test_fe_en_la_orilla.gd`.
- [x] 2.2 `Crossing`: `fe`, the pace in `advance` and in a client's extrapolation. Verified by `test_fe_en_la_orilla.gd` (the clock slows off course and not otherwise; 1 player holding the course ends on time; swimmers lose nothing) and the existing crossing suites unchanged.

## 3. The view

- [x] 3.1 `FalseShoreView`: the true shore for every rider, the false lights for a believer only, the caret, the line. Verified by `test_fe_en_la_orilla.gd` (two riders, two horizons; flicker).

## 4. Not done

- [ ] 4.1 A host-and-client run of the last crossing by hand (the rule is the same code on both; there is no net test of its own because nothing is sent). An automated host-and-client test now exists (`test_fe_en_la_orilla_net.gd`, 2026-12-15); the run by hand is still open.
- [ ] 4.2 The full suite on the merged branch (run by the session that merges the parallel slices).

## 5. After playing (owner)

- [ ] 5.1 Is the temptation real with no pull on the raft? If not, a gentle drift toward the false side while a believer paddles is the next step.
- [ ] 5.2 The voice pass on the line.
