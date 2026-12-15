# Tasks: la-musica-callada

- [x] 1 Tests: `test_la_musica_callada.gd` (the title loop's stream has no path and the same length; one copy per id; every loop freed as the manager leaves the tree)
- [x] 2 `AudioManager._loop_stream` in `set_loop_level`
- [x] 3 Audio suites locally; the main-scene launch with `--verbose --quit-after 300` six times: no error
- [x] 4 CI's "Run the game headless" stays green (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)
