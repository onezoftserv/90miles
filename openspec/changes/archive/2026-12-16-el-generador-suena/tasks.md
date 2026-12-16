# Tasks

Built 2026-12-16 without waiting for owner answers (the owner's standing word: build, merge once checks pass).

## 1. Sounds

- [x] 1.1 `generator_hum` (loop) and `generator_cough` (one-shot): recipes in `tools/audio/sounds.json`, rendered with `tools/audio/sfx.py`, imported, credited (`CREDITS.md`, the folders' `License.txt`), in `sound_bank.tres` and `tools/audio/mix.json` (cue tier); the tool's tests list them.
- [x] 1.2 `GeneratorData` "Sounds" group; the resort's shed names both; the content check reads them.
- [x] 1.3 `WorldSounds._step_generators`: the hum while it runs, the cough on every change of running.

## 2. Tests

- [x] 2.1 `test_el_generador_suena.gd`: the sounds are data (and the lamp's silent, a bad id reported); 1 player, offline, through the shell: the generator coughs as it starts, hums near and from its side, is silent out of earshot and softer farther off, coughs as it runs dry and the hum stops; the sounds never change it.
- [x] 2.2 `test_sound_bank.gd` re-pinned; `tools/audio` tests and `mix.py --check` pass.
- [x] 2.3 Import, smoke run and GUT (CI).
