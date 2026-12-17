# Tasks

## 1. The hideout on the mangrove key

- [x] 1.1 Draw `tools/art/fixes/structures/escondite.png` (32×16: a blue tarp sagging low between two root arches over a mat of palm leaves) and build it to `game/assets/art/structures/escondite.png` with a temp recipe; add its entry to the full recipe and its licence block to both `License.txt` files; verify `python3 -I -m unittest discover -s tools/art -p 'test_*.py'` passes.
- [x] 1.2 Add `pois/escondite.tres` (NPC_CAMP, INTERIOR, anchor on the roots, 12 tiles apart, stands, rows_behind 0, a can and a jug within 1 tile, features HIDING_SPOT and PATROL_SAFE) and the upright decor look in `decor_art.tres`; list it last in `mangrove_maze`'s guaranteed POIs with `poi_count` (6,6) and a 10–40 s walk band; verify both looks generate on seeds 1–10 with no failure.
- [x] 1.3 Tests in `test_el_escondite.gd`: the hideout on island 3 of both looks, seeds 1–10 (six POIs, a root anchor farther from water than the shore is wide, its centre in its band, the can and the jug within a tile); nothing the key had moves against the key without the hideout when both are accepted on the same attempt (POIs, starters, routes, pick-ups; the hideout placed last after the first build moved the starters, `PoiData.placed_last` and `PoiPlacer.place_last_pois`, with a painted-island test of the order and of a hideout that fits nowhere); re-pin the existing tests that count the key's POIs or the decor looks (dated); verify the touched test files pass.

## 2. El Chino in the roots, crouched

- [x] 2.1 `NpcPlacement.cell_for`: a rule naming terrains stands its NPC on them when dry or in the new `HIDING` list (the roots); a rule naming none stays on `DRY`; test both in `test_el_escondite.gd` on a generated mangrove (a root cell one cell from the hideout's anchor; dry ground with no terrain named).
- [x] 2.2 `el_chino.tres`: `Rule_hideout` after `Rule_coast` (chain `mangrove_maze`, POI `escondite`, terrains the roots) and the place-neutral description; test that the lot rule is still `Rule_coast` and that `rule_for` picks the hideout rule on the mangrove at index 3 and 4 and the coast rule on the coast cay at 2.
- [x] 2.3 `NpcLookData.waits_in` and `waiting_frame_of`, `NpcBody` draws it, El Chino's look waits in `crouch_down`; test that his still is the crouch frame, his portrait and other NPCs' stills are the standing frame; re-pin `test_mono_y_pomo_solo.gd`'s standing figure (dated).
- [x] 2.4 `ConditionCheck`: build `CHAIN_FAMILY_IS` (asked by method name, false with no session or island); unit test it with no session.
- [x] 2.5 Words: the `greet` variant on the mangrove (CHAIN_FAMILY_IS mangrove, priority 1, its own first line, the shared lines 2 and 3) and libreta line 2 made place-neutral; test the data (the variant's condition and lines; no libreta line names the brush).
- [x] 2.6 `test_el_escondite_solo.gd` (1 player, offline, through the shell, the coast cay landed as island 2 and the mangrove as island 3, or 4 for the cap): a seed the lot leaves him out of: he stands crouched on a root cell beside the hideout, `CHAIN_FAMILY_IS` mangrove holds and coast does not, his first line is the roots' line, he joins and walks standing; a seed whose lot stood him on the coast cay: there he is crouched in the scrub with the plain greeting, and on the mangrove nobody stands at the hideout while its stash lies there; on the key as island 4 two companions before leave him room and three keep him away; and `test_el_escondite_net.gd`, a client sees him crouched in the roots at the host's position; verify the files pass.

## 3. Measures, docs and checks

- [x] 3.1 Measure over run seeds 1–400 how often he stands at a mangrove on island 3 and on island 4 (the lot and the cap), and how many mangrove seeds keep every pick-up and starter and how many needed another attempt; write them in design D8.
- [x] 3.2 Bands, paired against main with the mosquitoes (3cc30746) on the same seeds (shipped careful 1–20 and four 1–10, mangrove heading careful 1–20 and four 1–10); write them in design D8; tune nothing unless a shipped band leaves its target.
- [x] 3.3 Capture the hideout with El Chino crouched beside it (a contact sheet at ×4) and check he shows above the tarp.
- [x] 3.4 Docs: `docs/ISLANDS.md` §3 (the "Not yet" line, a "Built as" note), `docs/CHARACTERS.md` (El Chino found in either place), `TASKS.md` (the follow-up struck, an `el-escondite` entry).
- [x] 3.5 Import twice, smoke run and the full GUT suite in three shards on a frozen copy, plus the four Python tool suites; `openspec validate el-escondite` clean.

## Workflow follow-up

- Archive `el-escondite` in the next docs PR with the other merged changes.
