# Tasks

Built on 2026-12-10 in the wave-2 checkout without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data and stems

- [x] 1.1 `DangerMusicTuning` and `game/resources/danger_music_tuning.tres` (stem ids, levels, the two state lists, reaches, hold times, patrol layer), `problems()`. Verified by `test_danger_music.gd` (loads clean; every key is a real state of a real behaviour; warnings are not listed).
- [x] 1.2 `music_danger` and `music_patrol` in `tools/audio/sounds.json`, rendered to `game/assets/audio/loops/`, with loop-mode `.import` files, `License.txt` and `CREDITS.md` rows, and two loop entries in `sound_bank.tres`. Re-pinned on purpose with dated comments: `test_sound_bank.gd` (ids, loops), `tools/audio/test_sfx.py` and `tools/audio/test_recordings.py` (ids). Verified by those, `test_sound_credits.gd` and the generator's own seam, level and byte checks.

## 2. Playing it

- [x] 2.1 `AudioManager.set_music_level`, `music_target`, `has_loop`, `music_level_set`. Verified by `test_danger_music.gd` (a stem the bank lacks is silent and warns nobody; a stem of the bank plays and fades out) and the existing `test_audio_manager.gd`.
- [x] 2.2 `DangerState`. Verified by `test_danger_music.gd` (enter delay, minimum, quiet wait, a threat that returns, minimum calm).
- [x] 2.3 `DangerMusic`, attached by `GameShell` beside `RunSounds` and `PatrolCues`. Verified with exactly 1 player by `test_danger_music_solo.gd` (a patrol alert, a chase near and far with the wider reach to let go, the raid wave, soldiers ashore, a dead player, a brainless creature, the patrol layer in steps, nothing written to the run, stems asked down with the HUD) and `test_danger_music_crossing.gd` (a warned fin, a shooed fin, no patrol layer at sea).

## 3. Not built

- [ ] 3.1 A calm bed (`calm_id` is empty) and real music: Milestone G.
- [ ] 3.2 A Música bus and a music volume setting: with Milestone G's settings.
- [ ] 3.3 The bigger track for the hurricane and the last crossing.

## 4. Left open

- [x] 4.1 A host-and-client test (`test_danger_music_net.gd`): each peer reads only synced state, as `test_sound_pass_net.gd` proves for `RunSounds`, but this change has no net test of its own. Done: `test_danger_music_net.gd` over ENet (2026-12-15).
- [ ] 4.2 Should a dead player hear the danger of the teammate they watch.
- [ ] 4.3 Read how SPD, Brogue CE and DCSS handle music or tension cues once `reference/` is cloned, and record it in design.md.
- [ ] 4.4 Listen on real speakers: the stems' levels (-14 and -16 dB in the bank) were set by number, not by ear.
