# Tasks: los-parajes

## 1. Data

- [x] 1.1 `ParajeData` (`game/scripts/data/paraje_data.gd`) and the `parajes` content folder in `ContentCatalog.DEFAULT_TYPES`
- [x] 1.2 `ParajeRulesData` on `IslandLayoutData.parajes` (zones 3-4, empty 10, apart 12, keep 5, site 6) and `IslandLayoutData.creature_glyphs`
- [x] 1.3 Six parajes in `game/resources/parajes/`: `se_vende_balsa`, `bote_varado`, `campamento`, `diente_de_perro`, `monte`, `colonia` (coast cay only), signs in Cuban Spanish first
- [x] 1.4 Rules on `islands/sandbar.tres` and `islands/coast_cay.tres`

## 2. Dressing

- [x] 2.1 `ParajeDresser.dress` and `ParajeDresser.island`: zones by weight on the emptiest ground, a paraje per zone by weight, laid from its own SHA-256 stream, put back whole when anything stops being reachable
- [x] 2.2 `ParajeText`: canonical text, digest (the island hash and the art key), parse with its refusals
- [x] 2.3 `IslandSource.resolve` dresses a layout with rules when the run seed is not 0; `prepare` dresses on a worker thread; `text_of` and `layout_from_text` read both texts
- [x] 2.4 `GameShell` rolls the seed before it builds island 1 and never rolls 0

## 3. Co-op

- [x] 3.1 `CoopSession.is_travel` accepts a hash for a dressable handmade layout; `request_island` serves dressed text (`has_island_text`)
- [x] 3.2 `IslandTravel.follow` rebuilds when the host's hash is not the island's own; `_load` checks the hash for every island

## 4. What the island stands

- [x] 4.1 `IslandLayout.creature_posts`, spawned by `CreaturePosts.place` and kept clear by `RaidDirector._taken`
- [x] 4.2 `IslandLayout.shelter_cells` (`SHELTER_META`): the hut's and the post's shelter art stand on the drawn shade only (`SandbarIsland._place_shelter`)
- [x] 4.3 `TerrainView.layout_name`: the hut shade is looked up by the layout's own id, not the art key, so a dressed sandbar keeps its darker shade under the roof
- [x] 4.4 Art: `rancho.png` (tarp lean-to, hand source in `tools/art/fixes/structures/`, recipe in `structure_sheets.json`); looks `balsa_a_medias`, `bote_varado` and `rancho` in `decor_art.tres`

## 5. Tests

- [x] 5.1 `test_los_parajes.gd` (18): same seed same island, other seeds other islands with 3-4 parajes, seed 0 as drawn, the drawn places kept, reach from the solo spawn, shallows round new land, empty share, every kind laid, the hutía on scrub, text round trip and refusals, prepare on a thread, solo shell runs (seed 9, seed 0, "Otra vez"), host and client on the same dressed sandbar and coast cay
- [x] 5.2 Older tests that read the first islands through the shell: the hut is `shelter_cells`, counts read what the run's parajes laid, the travesía test chooses its seed before the run starts, the prepare test expects handmade dressing
- [x] 5.3 `tests/hooks/pre_run.gd`: every script and test starts with the global generator seeded, so a test that does not choose a run seed lands on the same dressed sandbar every time
- [x] 5.4 Full GUT suite (4,904 tests, main merged in), smoke, art tool tests and the headless game run: clean but for the known local-only settings-scene failure (test_game_shell reduce-flashes, and test_run_menu's Ajustes in the same process) and an input-order flake in test_libreta; both pass alone

## 6. Measured with the run bot

- [x] 6.1 Careful (attentive, sight 11), solo and four, seeds 1-20, dressed against as drawn (`--set=...:parajes/zones=Vector2i(0,0)`): solo 9 and 9 wins, four 7 and 6
- [x] 6.2 Novice and veteran (`--meta=0`), solo, seeds 1-20: novice 0 and 0 wins, veteran 10 and 8 (design.md D8)
- [x] 6.3 `test_run_bot` seed re-picked: seed 20 still wins but leaves islands 3 to 5 within 3 minutes (3 long stays); seed 14 wins with 6 islands in 3,119 game s, 4 long stays, 7 mends, 2 builds, and every case of the file passes

## 7. Shots

- [x] 7.1 Before (seed 0) and after (seeds 1-3) for both islands, with pick-ups and creature posts marked: `/mnt/project-files/los-parajes/`

## 8. Left for later

- [ ] 8.1 Hand playtest of a dressed sandbar and coast cay
