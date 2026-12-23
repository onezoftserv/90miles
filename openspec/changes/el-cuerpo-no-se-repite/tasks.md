## 1. Words

- [x] 1.1 67 lines for the steps and wounds said in every run.
- [x] 1.2 Read by two second readers: one for the voice, one for the sense and the advice.

## 2. Which words

- [x] 2.1 `VoiceTurns`: where each set starts, from the host's profile, in the run's state.
- [x] 2.2 `MeterVoices`: the start, a turn for every set, and the player's own lines kept.
- [x] 2.3 A run left for later goes on after what was read on its island.

- [x] 2.4 What two reviewers of the code found: a run given up or replaced, a late joiner's counts, a set the host never speaks from, a guest's gap, two windows on one profile.

## 3. Checks

- [x] 3.1 `test_el_cuerpo_no_se_repite_solo.gd`, with exactly 1 player, offline: three runs in a row, a run left and gone on with, a wound three times, a background with its own voice, a state that says nothing, a run given up, a new run over the kept one.
- [x] 3.2 `test_meter_voice_net.gd`: a host and a client show the line the host's places say, and a late joiner goes on from the same count. `test_dos_ventanas.gd`: the order of what was read.
- [x] 3.3 The tests of the meter voices, the wounds, the heat, the kept runs and the content; the full suite in CI.
