# Tasks: el-concurso

## 1. Data

- [x] 1.1 `set_pieces/radio_contest.tres` (the rocky key, the radio cave, the night trigger, 0.5, once a run, 150 s, the choice `llamar` with its needs and effects), `ConcursoTuning` and `concurso_tuning.tres`; `estrecho_tuning.tres` gains `pescador_concurso`; HUD text: the prompt `call_station`, the lines `concurso_on_air` and `concurso_lost`, the flag line (D1, D2, D3, D5, D6); the contest's checks are the tests' (D12); verify: unit tests of the data

## 2. The contest

- [x] 2.1 `ConcursoKeeper`: furnished by the island when the piece fits, the cave stands and its roll holds (never after it was won); the host's moment on the clock with a player on the island, once a stay; on the air for 150 s; `receive_on_air`, `receive_over`, `receive_on_air_state` on a join; the lines (D1, D2, D3, D6, D7); verify: unit tests of the furnish, the moment, the end and the lines
- [x] 2.2 `ConcursoRadio`: at the cave mouth, priority 1, hold 3 s; `usable_by` (on the air, not won, can act, carries the VHF); the host decides a completed hold and applies the choice's effects, the choice flag, the end (D4, D5); verify: unit tests of each rule, the prize once and nothing for a second call
- [x] 2.3 `ConcursoView`: the dial's glow and the rising notes on a sky layer; the music by distance and side (D8, D9); the `radio_concurso` loop (recipe, bank, mix tier, licences); verify: the audio tool tests, a unit test of the music's levels

## 3. Tests, bot and docs

- [x] 3.1 `test_el_concurso.gd`, `test_el_concurso_solo.gd` (1 player, offline, through the shell on the rocky key: the show at 21:00, the call with the VHF, no call without it, the Strait with him), `test_el_concurso_net.gd` (a client's call, a joiner during the show); verify: all pass
- [x] 3.2 The run bot reports the shows; paired runs with the contest pinned on and off on the rocky key's heading (D11); record the numbers in the design
- [x] 3.3 Docs: `docs/ISLANDS.md` (set piece 11), `docs/CHARACTERS.md` (the fisherman, El Loco), `docs/CONTENT_MANIFEST.md`, `TASKS.md`
- [x] 3.4 Final checks: import twice clean, smoke 0 problems, the audio tool tests, `openspec validate el-concurso`, the affected suites; the full suite in CI's three shards
