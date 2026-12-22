# Tasks

Built on 2026-12-15 from the owner's go-ahead ("start all five", the tide sounds held back from PR 254). The calls are in proposal.md "Calls made".

## 1. Data and sounds

- [x] 1.1 3 one-shots in `tools/audio/sounds.json` (`tide_flood`, `tide_ebb`, `tide_surge`), rendered by `tools/audio/sfx.py`, listed in `sound_bank.tres`, `mix.json`, `assets/audio/sfx/License.txt` and `assets/CREDITS.md`. Re-pinned on purpose: `test_sound_bank.gd`, `tools/audio/test_sfx.py`, `tools/audio/test_recordings.py`.
- [x] 1.2 "Tide" group in `CreatureSoundTuning`. Verified by `test_el_repunte_solo.gd`.

## 2. Cues

- [x] 2.1 `WorldSounds` reads the island's `TideKeeper`: the turn (placed at the nearest tidal ground), the chamber splash, the king tide in and out, the last tide's steps (the last louder) and the hurricane's surge. Verified by `test_el_repunte_solo.gd` (exactly 1 player, offline).

## 3. Checks

- [x] 3.1 Import twice and the smoke run clean; `pytest tools/audio` and `mix.py --check` clean; the touched suites pass.
- [x] 3.2 The full suite in CI. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
- [ ] 3.3 A host and a client by hand: no net test was added, because the cues read only keeper fields that are already synced and net-tested (`test_mareas_net.gd`, `test_las_noventa_millas_net.gd`, `test_el_ciclon_net.gd`).

## 4. After playing (owner)

- [ ] 4.1 Listen in a solo run and retune levels in `sound_bank.tres` or swap in recordings.
