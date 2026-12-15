# Tasks

Built on 2026-12-10 in the wave-3 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data and loops

- [x] 1.1 `MonteTuning` and `game/resources/monte_tuning.tres` (loop ids, reach, terrain lists, surf, inland and lagoon numbers), `problems()`. Verified by `test_monte_ambience.gd`.
- [x] 1.2 `surf`, `monte`, `laguna` in `tools/audio/sounds.json`, rendered to `game/assets/audio/loops/` with loop-mode `.import` files, `License.txt` and `CREDITS.md` entries and three loop entries in `sound_bank.tres`. Re-pinned on purpose with dated comments: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.

## 2. Playing it

- [x] 2.1 `AudioBuses.loop_pan_bus`, `AudioBuses.loop_panner`, `AudioManager.set_loop_pan`, `loop_pan`, `loop_pan_set`. Verified by `test_monte_ambience.gd` (the surf's player is on its own bus, which sends to Ambiente and whose panner has the side; a side asked before the loop plays; an id that is not a loop) and the existing `test_audio_manager.gd`.
- [x] 2.2 `ShoreEar`. Verified by `test_monte_ambience.gd` (the sea's distance and lean east and west, none inland, sea all round, growth, still water).
- [x] 2.3 `MonteAmbience`, attached by `GameShell` beside `RunSounds`. Verified with exactly 1 player by `test_monte_ambience.gd` (the surf grows toward the sea and comes from its side; the night keeps it; growth brings the inland bed, lower at night; still water brings the lagoon and not the surf; a dead player and a run left hear none; nothing of the player is written; on the real first island the surf is heard from every land tile and from both sides).
- [x] 2.4 It never changes the simulation. Verified by `test_work_sound_sim_invariance.gd`.

## 3. Not built

- [ ] 3.1 Panning for the lagoon and the inland bed.
- [ ] 3.2 A front/back cue (a filter on the surf when the sea is behind).

## 4. Left open

- [x] 4.1 A host-and-client test: each peer reads only its own terrain and player. Done: `test_el_monte_suena_net.gd` over ENet (2026-12-15).
- [ ] 4.2 Read how SPD, Brogue CE and DCSS use ambience once `reference/` is cloned, and record it in design.md.
- [ ] 4.3 Listen on real speakers, at night, with the screen dark: can the shore be found. Levels (-9, -17, -15 dB in the bank) and the steady sea under the surf were set by number.
