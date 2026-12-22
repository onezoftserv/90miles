# Tasks

Built on 2026-12-16 from the owner's sound pass ("Both": levels and missing sounds). The calls are in proposal.md "Calls made".

## 1. The check

- [x] 1.1 `mix.py` measures what each sound holds (`sustain_db`), reports it, fails a sound above its tier's `sustain_max_db` and lowers it on `--apply`. Verified by `tools/audio/test_mix.py` (`SustainTest`).
- [x] 1.2 `mix.json`: `sustain_window_s` 0.4 and the four one-shot tiers' ceilings.

## 2. The levels

- [x] 2.1 `mix.py --apply` on `sound_bank.tres`: 14 sounds lowered 0.5 to 4 dB; `mix.py --check` clean.

## 3. Checks

- [x] 3.1 `python3 -I -m unittest discover -s tools/audio`; import, smoke and the sound GUT suites pass.
- [x] 3.2 The full suite in CI. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)

## 4. After playing (owner)

- [ ] 4.1 Listen in a solo run and retune the targets in `mix.json`.
