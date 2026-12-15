# Tasks: el-canal-68

## 1. Generic pieces

- [x] 1.1 `DISTANCE_BAND_IS` in `ConditionCheck`, through `IslandTravel.distance_band` found by method (D2; content-data "The distance band condition"); verify: unit tests on a generated far island, the coast cay, no keeper
- [x] 1.2 `HudText.flag_lines`; `CoopSession` shows a set flag's line on the host and on a client's live flag, never on a joiner's set (D6); the content check's flag-line report; verify: unit tests of each path
- [x] 1.3 `GeneratorData` words, `stoppable`, `fuel_in_hand`, `night_flag`, `exhaust`, `lamp_offset`; `Generator` reads them (prompts, lines, `usable_by`, the night flag, the look); the resort's generator keeps its defaults (D4, D5); the content check's words reports; verify: `test_el_apagon` still passes, new unit tests for each switch

## 2. The fisherman

- [x] 2.1 `items/vhf.tres` (CALL, the band condition, SET_FLAG) and its icon; the static refusal in the inventory strip (D2); verify: unit tests of a call on island 5, a refusal on the coast cay
- [x] 2.2 The village's glyph `r` in the middle house (D3); verify: the village builds with one handset on a roofed cell
- [x] 2.3 The buoy's lamp: the mast stands, its generator data, its empty decor look, its description; the flag lines (D4, D5, D6); verify: the lamp lit at night with a jug in hand sets `pescador_farol`; the sign without; burnt out
- [x] 2.4 `CrossingBeat.Kind.FISHERMAN`; `EstrechoTuning` fisherman fields and `met_by`; `EstrechoPass` with him; `Crossing.launch` and `_fire`; the crossing HUD's pages and opening (D7, D8, D9); the content check's Strait reports; verify: unit tests of the plan (length, beats, no cutter, same squall and sharks), the pages and the opening

## 3. Tests, bot and docs

- [x] 3.1 `test_el_canal_68.gd` (data, condition, flag lines, the radio, the lamp, the Strait), `_solo.gd` (1 player, offline, through the shell: the call on island 5, the lamp at night on the buoy, the Strait's plan), `_net.gd` (a client calls and both read the answer; a client lights the lamp; a joiner reads no line; the client's Strait has him); verify: all pass
- [x] 3.2 `run_bot_table --flags=`; paired runs: the change without flags against the base, and `--flags=pescador_radio` against none (D11); record the numbers in the design
- [x] 3.3 Docs: `docs/ITEMS.md`, `docs/ISLANDS.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`
- [x] 3.4 Final checks: import twice clean, smoke 0 problems, the art and audio tool tests, `openspec validate el-canal-68`, the affected suites; the full suite in CI's three shards
