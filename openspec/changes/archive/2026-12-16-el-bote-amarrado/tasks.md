# Tasks

## 1. The tie against the storm, and a variant that leaves a route out

- [x] 1.1 `RouteData.storm_tie` (D1); `RouteSighting` offers the FREE stage of a storm-tie carrier only while the island's hurricane's ties are open on that peer, and on the host a completed hold ties it only if they still are; `IslandRoutes.storm_tie_open()`, `IslandRoutes.storm_came_in()` (host: loses every untied storm-tie carrier with `share_care`, sets `<route>_perdido`) and the tie's flag `<route>_amarrado` (D2); `SandbarIsland._on_hurricane_came_in` calls it on the host before the raft's smash; verify: unit cases for the window, a hold inside the 2 s margin, the loss, the flags, and a plain tended carrier (the rowboat) unchanged
- [x] 1.2 `ChainVariantData.absent_route_ids` (reference field to routes, `changes_generation`), `ChainVariants.generating` drops the rows before the variant's own join (D5); `test_data_classes` and the content check; verify: unit cases on a copy, and the hotel's table and its 20 seeds' text unchanged
- [x] 1.3 `InteractPrompt`: a carrier ready to ride under a closed sea adds the rough-sea line (D8); verify: a unit case on the prompt's lines
- [x] 1.4 Import twice, smoke run, the route, storm key and hotel tests; verify: clean

## 2. The family's boat

- [x] 2.1 `routes/bote_familia.tres` (SIGHTING `bote_familia`, `free_hold_s` 8, `storm_tie`, BOAT 160, 60–75 s, threats, sharks and squalls 0.5, board 6, reveal 12, not kept, seen at launch) (D1, D6); verify: `test_el_bote_amarrado.gd` reads every number
- [x] 2.2 `chains/storm_family.tres`: the boat's row (guaranteed, starter `casa_de_la_familia`, required, hints), route count 3–4, the hotel's `absent_route_ids` (D3, D4, D5); verify: over 100 seeds the standard offers the raft, the sail and the boat (the start on the house's cell) and the same rows, POIs and pick-ups as without the row; how often Papo's launch moves is recorded in the design
- [x] 2.3 Words: `hud_text.tres` prompts and flag lines; `rosita_talk.tres` lines and states (D7); two arrival lines in `survivor_one_liners.tres` and the state in `test_survivor_lines.gd`; verify: the speech tests, Rosita's lines check
- [x] 2.4 Art (D11): `bote_familia.png` hand source, recipe, build, `bote_familia_frames.tres` in `sighting_art.tres` `route_frames`, both `License.txt`, `docs/ASSETS.md`; verify: the art tests pass and a capture shows the boat loose and tied
- [x] 2.5 Existing tests that count the storm key's routes or rows (`test_el_hotel`, `test_el_ciclon`, others found); verify: they pass, each change commented
- [x] 2.6 `test_el_bote_amarrado_solo.gd` (1 player, offline, through the shell: find the boat, tie it 8 s, the flag line, the storm, the ride refused then allowed, a boat of 160, land on the bar with the leftover parts; an untied boat lost; Rosita's after line) and `test_el_bote_amarrado_net.gd` (host and client: the client ties through the host, the line on both, a joiner sees it tied; the loss on both); verify: both pass
- [x] 2.7 The oar pit (D10): a solo test digs `hueco` with the shovel oar on the dune while the storm is warned and sits it out unharmed; verify: it passes
- [x] 2.8 Import twice, smoke run, the tests touched; verify: clean

## 3. Bands and docs

- [x] 3.1 Bands: heading `storm_family`, this tree against main, the same seeds (careful 20, veteran 10, four players 10, novice 10); record in the design (D12)
- [x] 3.2 Docs: `docs/ISLANDS.md` (the storm key's "Built as", "Not yet"), `docs/CHARACTERS.md` if Rosita is listed, `TASKS.md` (the follow-up struck for the boat and the oar, this change)
- [x] 3.3 Final checks: import twice clean, smoke 0 problems, `openspec validate el-bote-amarrado`, the affected suites; the full suite in CI's three shards (ticked at the archive, 2026-12-16: the change is on main, merged through its pull request's CI, #294)
