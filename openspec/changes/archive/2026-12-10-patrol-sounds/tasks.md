# Tasks

Built on 2026-12-10 as one of eight parallel slices, without waiting for owner answers (owner, 2026-12-08). The calls are in proposal.md "Calls made without the owner".

## 1. Data and sounds

- [x] 1.1 `PatrolCueTuning` (`game/scripts/stealth/patrol_cue_tuning.gd`) and `game/resources/patrol_cue_tuning.tres`: the landing steps (fractions, cue ids, levels, pitches, pan) and Pisadas (cue ids, stride, stroke, still ripple, quiet and loud levels, the ring). Verified by `test_patrol_sounds.gd`.
- [x] 1.2 `footstep`, `swim_stroke`, `oar_stroke` in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py`, listed in `sound_bank.tres`, `assets/audio/sfx/License.txt` and `assets/CREDITS.md`. Re-pinned on purpose (three more ids): `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`. Verified by those and `test_sound_credits.gd`.
- [x] 1.3 `AudioManager.play_sfx_at` and `sfx_placed`; `AudioBuses.SFX_PAN` and `panner()`. Verified by `test_patrol_sounds.gd`; `test_audio_manager.gd` unchanged.

## 2. Stepped landing warning

- [x] 2.1 `LandingWarning` (step from the row, pan from the landing's side). Verified by `test_patrol_sounds.gd`.
- [x] 2.2 `PatrolCues` plays each step once, louder, from the landing's side; first sight seeds. Verified by `test_patrol_sounds_solo.gd` (exactly 1 player, offline).
- [x] 2.3 `PatrolHorizon`: the chip at the landing's bearing with a pip per step. Verified by `test_patrol_sounds_solo.gd`; `test_patrol_cues.gd` unchanged.

## 3. Pisadas

- [x] 3.1 `PatrolTriggers.movement_reach_tiles`, used by `water_spots`; `StepNoise`. Verified by `test_patrol_sounds.gd` (the ring is the rule, retuning the boat retunes the cue) and `test_patrol_triggers.gd`, `test_patrol_solo.gd` unchanged.
- [x] 3.2 `NoiseRing` and the cadence in `PatrolCues` (stride, stroke, still ripple, silent states). Verified by `test_patrol_sounds_solo.gd`.
- [x] 3.3 The shell attaches `PatrolCues` to the HUD beside `RunSounds` (`game_shell.gd`).

## 4. Checks

- [x] 4.1 No simulation change: `test_patrol_sounds_solo.gd` "the cues write nothing", `test_sound_sim_invariance.gd` and `test_art_sim_invariance.gd` unchanged; the smoke run is clean.
- [ ] 4.2 The full suite on the merged branch (run by the session that merges the parallel slices).
- [ ] 4.3 A host and a client: no net test was added, because the cues read only fields that are already synced and net-tested (`state_id`, `squad_state`, `landing`, `dinghy_t`). Run a host and a client by hand and listen from both.

## 5. After playing (owner)

- [ ] 5.1 Listen with headphones: do four oar strokes read as "closer", is the pan enough, is a 6-tile ring too much on screen, are the quiet land steps welcome or tiring?
- [ ] 5.2 Read how Shattered Pixel Dungeon, Brogue CE and DCSS tell the player about their own noise (`reference/` was not cloned here) and record it in design.md.
- [ ] 5.3 Decide whether steps on land should make noise the patrol hears (a change to the patrol's model; this cue would follow it).
