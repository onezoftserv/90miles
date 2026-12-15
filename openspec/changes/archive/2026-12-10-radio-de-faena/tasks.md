# Tasks

Built on 2026-12-10 in the wave-3 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner". Depends on `work-wobble` (its `WorkFx.ticked`) and `danger-music` (its `DangerState`).

## 1. Data and the loop

- [x] 1.1 `WorkRadioTuning` and `game/resources/work_radio_tuning.tres`, `problems()` (the night is refused). Verified by `test_work_radio.gd`.
- [x] 1.2 `radio_faena` in `tools/audio/sounds.json`, rendered to `game/assets/audio/loops/` with a loop-mode `.import`, `License.txt` and `CREDITS.md` entries and a loop entry in `sound_bank.tres`. Re-pinned on purpose with dated comments: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.

## 2. Playing it

- [x] 2.1 `WorkRadio`, attached by `GameShell` beside `DangerMusic`, fed by `WorkFx.ticked`. Verified with exactly 1 player by `test_work_radio.gd` (no work, no radio; work by the bench by day; work away from camp; the linger; the listener's distance; dusk, night and dawn; the danger state; the patrol layer; a dead player; a fire as camp; end to end from a real take-down; silence when it leaves).
- [x] 2.2 It never changes the simulation. Verified by `test_work_sound_sim_invariance.gd`.

## 3. Not built

- [ ] 3.1 A found radio item that turns it on and off.
- [ ] 3.2 The bolero guitar on the raft.

## 4. Left open

- [x] 4.1 A host-and-client test: each peer reads only its own work tells and its own danger state. Done: `test_radio_de_faena_net.gd` over ENet (2026-12-15).
- [ ] 4.2 Read how SPD, Brogue CE and DCSS use music states once `reference/` is cloned, and record it in design.md.
- [ ] 4.3 Listen on real speakers: the loop and its level (-17 dB in the bank) were set by number, not by ear.
- [ ] 4.4 Should the radio be a noise the patrol hears (a stealth rule, its own change).
