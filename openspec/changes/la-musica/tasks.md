# Tasks: la-musica

Milestone G "Music: Músico songs, ending themes", built 2026-12-13. The calls are in design.md.

## 1. The generator and the score

- [x] 1.1 `tools/audio/music.py`: notation, voices, render with wrapped tails, check, build, `--check`/`--only` (D1, D3).
- [x] 1.2 `tools/audio/music.json`: seven original pieces (D2).
- [x] 1.3 `tools/audio/test_music.py`: notation, every piece well formed, length, level, seam, tracked files match.

## 2. The game

- [x] 2.1 Bank entries, `Music` group, `shell_music`, `ending_theme`; mix tiers; loop imports; License.txt and CREDITS.md (D6, D7).
- [x] 2.2 `SaborSong.loop_id`; `SaborMusic` under the run HUD (D4).
- [x] 2.3 Title loop in the shell, the ending's theme in the summary, `AudioManager.stop_run_loops` (D5).

## 3. Tests and checks

- [x] 3.1 `test_la_musica.gd`; `test_sound_bank.gd` re-pinned.
- [x] 3.2 `test_la_musica_solo.gd`: exactly 1 player, offline, through the shell.
- [x] 3.3 Related GUT files one at a time; import clean; `mix.py --check`.
- [ ] 3.4 Hand playtest: listen to the seven pieces in game and retune `mix.json` or the score.
