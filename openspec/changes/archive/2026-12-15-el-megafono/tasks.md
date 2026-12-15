# Tasks

Built on 2026-12-12 without waiting for owner answers (owner, 2026-12-08 and 2026-12-12). The calls are in proposal.md "Calls made".

## 1. Sound and data

- [x] 1.1 `cutter_siren` in `tools/audio/sounds.json`, rendered by `sfx.py --only cutter_siren`; the bank entry, the alarm tier of `mix.json` (at -14 dB; `mix.py --apply` moves nothing), `assets/audio/sfx/License.txt` and `CREDITS.md`. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.
- [x] 1.2 `SoundBank.cutter_fade_s` and `cutter_pan`, set in `sound_bank.tres`.

## 2. Cues

- [x] 2.1 `CutterSwell`: the engine's level by phase, the loudhailer lines counted as `line_for` shows them, the spot, the side. Verified by `test_el_megafono.gd`.
- [x] 2.2 `RunSounds`: the motor takes the louder of the boats and the cutter, panned to the cutter while it is the louder; the loudhailer on each line and the siren at the spot from its side; the arrest from a caught result in place of the arrival. Verified by `test_el_megafono.gd`, `test_el_megafono_solo.gd` (1 player, offline) and `test_el_megafono_net.gd` (host and client hear the same).

## 3. Checks

- [x] 3.1 The sound never changes the pass (`test_el_megafono.gd`).
- [x] 3.2 Import twice clean, smoke run clean, the touched suites pass; the full suite runs in CI.
- [ ] 3.3 A host and a client by hand (no synced state added), with the hand playtest.
- [ ] 3.4 The owner listens to the siren and the motor's side and retunes `cutter_pan`, `cutter_fade_s` or the recipe.
