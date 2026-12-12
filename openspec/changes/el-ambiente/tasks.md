# Tasks

Built on 2026-12-12 without waiting for owner answers (owner, 2026-12-08 and 2026-12-12). The calls are in proposal.md "Calls made".

## 1. Sounds and data

- [x] 1.1 `birds_day`, `rain`, `music_night`, `music_boss`, `landing_tune`, `lost_tune`, `rooster`, `refuse`, `ui_tick`, `build_done` in `tools/audio/sounds.json`, the bank, both License.txt files and CREDITS.md. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.
- [x] 1.2 `SoundBank` birds and rain levels; `DangerMusicTuning` night-only calm, boss stem, new threat keys. Re-pinned on purpose: `test_audio_cues.gd` (two whole-level checks), `test_danger_music.gd` (calm bed).

## 2. Cues

- [x] 2.1 `RunAmbience` birds and rain. Verified by `test_audio_cues.gd` and `test_el_ambiente_solo.gd`.
- [x] 2.2 `DangerMusic` boss stem and night stem. Verified by `test_el_ambiente_solo.gd`.
- [x] 2.3 Rooster, refusals, ticks, summary tunes; build knocks in `CreatureSounds`. Verified by `test_el_ambiente_solo.gd` (build).

## 3. Mix

- [x] 3.1 `tools/audio/mix.py`, `mix.json`, `test_mix.py`; 15 levels moved by `--apply`.
- [x] 3.2 The Ambiente compressor keyed to Efectos (`AudioBuses`). Verified by `test_el_ambiente_solo.gd`.

## 4. Checks

- [x] 4.1 Smoke run clean; touched suites pass; full suite in CI.
- [ ] 4.2 A host and a client by hand (no synced state added).
- [ ] 4.3 The owner listens and retunes `mix.json` targets if a tier is wrong.
