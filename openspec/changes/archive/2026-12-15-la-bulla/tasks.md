# Tasks

Built on 2026-12-12 without waiting for owner answers (owner, 2026-12-08 and 2026-12-12). The calls are in proposal.md "Calls made".

## 1. Data and sounds

- [x] 1.1 `CreatureData` "Sounds" group; voices on land_crab, raid_crab, reef_shark, el_tigre, morena, aguaviva, picua, seagull, hutia. Verified by `test_creature_sounds.gd`.
- [x] 1.2 `CreatureSoundTuning` and `game/resources/creature_sounds.tres`. Verified by `test_creature_sounds.gd`.
- [x] 1.3 23 one-shots in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py`, listed in `sound_bank.tres`, `assets/audio/sfx/License.txt` and `assets/CREDITS.md`. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.

## 2. Cues

- [x] 2.1 `CreatureSounds` (creatures, swing, puff and death match, boss, sightings, turtle care, stove), attached by the shell beside `PatrolCues`. Verified by `test_creature_sounds_solo.gd` (exactly 1 player, offline).
- [x] 2.2 Locker open (`CajonPanel`), Recuerdos page and chime (`RecuerdosScreen`), summary page (`SummaryScreen`).

## 3. Checks

- [x] 3.1 Smoke run clean; the touched suites pass.
- [x] 3.2 The full suite in CI.
- [ ] 3.3 A host and a client by hand: no net test was added, because the cues read only fields that are already synced and net-tested (`state_id`, `windup`, `hit_serial`, sightings' care, stove `lit`) and RPC-drawn nodes.

## 4. After playing (owner)

- [ ] 4.1 Listen in a solo run and retune levels in `sound_bank.tres` or swap in recordings.
