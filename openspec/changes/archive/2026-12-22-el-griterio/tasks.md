# Tasks

Built on 2026-12-14 from the owner's go-ahead for the wave-2 and wave-3 sound leftovers. The calls are in proposal.md "Calls made".

## 1. Data and sounds

- [x] 1.1 9 one-shots in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py`, listed in `sound_bank.tres`, `mix.json`, `assets/audio/sfx/License.txt` and `assets/CREDITS.md`. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.
- [x] 1.2 `NpcData` "Sounds" group; voices on fefa, garrido, eusebio, yoyo. `CreatureData.voice_sound_id`; the stray barks. Swarm sounds on gull_colony and fisherman_dog. Verified by `test_el_griterio.gd`.
- [x] 1.3 "Crossing" and "People" groups in `CreatureSoundTuning`. Verified by `test_el_griterio.gd`.

## 2. Cues

- [x] 2.1 `WorldSounds` (swell, calls, motors, rites, smoke, trade), attached by the shell beside `CreatureSounds`; `CreatureSounds` plays a creature's voice. Verified by `test_el_griterio_solo.gd` and `test_el_griterio_swell_solo.gd` (exactly 1 player, offline).

## 3. Checks

- [x] 3.1 Import twice and the smoke run clean; the touched suites pass.
- [x] 3.2 The full suite in CI. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
- [ ] 3.3 A host and a client by hand: no net test was added, because the cues read only fields that are already synced and net-tested and signals every peer already gets.

## 4. After playing (owner)

- [ ] 4.1 Listen in a solo run and retune levels in `sound_bank.tres` or swap in recordings.
