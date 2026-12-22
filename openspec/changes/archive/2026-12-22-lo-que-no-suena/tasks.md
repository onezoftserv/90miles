# Tasks

Built on 2026-12-16 from the owner's sound pass ("Both": levels and missing sounds). Stacked after el-volumen. The calls are in proposal.md "Calls made".

## 1. Sounds

- [x] 1.1 8 one-shots and 1 loop in `tools/audio/sounds.json`, rendered by `sfx.py`, listed in `sound_bank.tres`, `mix.json` (`mix.py --apply`), both `License.txt` files and `assets/CREDITS.md`. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.

## 2. Creatures (data)

- [x] 2.1 Whale, remora, boa, iguana, feral dogs, mosquitoes and jejenes. Verified by `test_lo_que_no_suena_solo.gd`.

## 3. Readers

- [x] 3.1 `PatrolData.motor_sound_id`; `RunSounds` hears each patrol on its own motor loop (the jet-ski). Verified by `test_lo_que_no_suena_solo.gd`.
- [x] 3.2 `WorldSounds`: the go-fast boat and the stern line. Verified by `test_lo_que_no_suena_lancha_solo.gd` and `test_lo_que_no_suena_line_solo.gd` (exactly 1 player, offline).

## 4. Checks

- [x] 4.1 Import twice and the smoke run clean; `tools/audio` tests and `mix.py --check` clean; the touched suites pass.
- [x] 4.2 The full suite in CI. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
- [ ] 4.3 A host and a client by hand: no net test was added, because the cues read only fields that are already synced and net-tested (`test_sound_pass_net.gd`, `test_la_jauria_net.gd`, the crossing's play state).

## 5. After playing (owner)

- [ ] 5.1 Listen in a solo run and retune levels or recipes.
