# Tasks: fruta-roja

## 1. Data

- [x] 1.1 `PlantLook` (id, group, `name_es`, `name_en`, `sprite`) and `IdentifyTuning` (looks; `sight_tiles` 3, `show_tiles` 2, `check_s` 0.5, `max_carried` 32; the plants on islands: `per_island` 3-4, `manzanillo_id`, `manzanillo_chance` 0.5, `terrains` DUNE+SCRUB, `fallback_terrains` BEACH, `min_walk_tiles` 6, `apart_tiles` 3); `identify_tuning.tres` with the 15 looks.
- [x] 1.2 The 15 look icons, own work, made by `tools/art/plant_looks.py` into `assets/art/items/looks/` with `License.txt`; master palette, black rim.
- [x] 1.3 `medico.tres` perks `IDENTIFIES_UNKNOWN_PLANTS`; `tabaco_silvestre.tres` `identified_on_sight_by` ex_militar; `hud_text.tres` lines (`plant_named`, `unknown_effect`, `effect_identify`); `item_card_tuning.tres` the unknown tag's note and the word `unknown_does` ("¿?").

## 2. The rules

- [x] 2.1 `PlantLooks`: the run's draw from the seed (SHA-256, fixed looks first, no shared look in a group); `hides`, `shown_name`, `shown_icon` for a node's session.
- [x] 2.2 `IdentifyKeeper`: made by the session on every peer; every peer draws the looks from the run seed (again whenever it changes under it: a joiner, a test, the island playground); `identify(id, said)`, the sight checks (perk, `identified_on_sight_by`, Alfredo), the known list to clients, the joiner's state; `identified` signal.
- [x] 2.3 What names a plant: `ItemUser.use` (a finished use), `WorldItem` (a touch that lands), `TradeKeeper` (a sale), `EffectApplier` (`IDENTIFY_ITEM`); `ItemUser.check` never NOTHING_TO_DO for an unknown plant.
- [x] 2.4 `Matas.furnish` in `SandbarIsland.place_pickups`.
- [x] 2.5 The carry: `Perfil.plants` (section `plantas`), `RecuerdosKeeper.close_run` writes it, `bring` and `CoopSession.ask_carried` bring it, the host identifies silently.

## 3. What the player sees

- [x] 3.1 Readers: `StripSlot`, `InventoryStrip` (item line, tooltip, "¿Qué hará?", no "lo necesita más"; the slots redraw on the keeper's news and an open card turns when the plant is named), `ItemCardText` (title, verbs with "¿?", nothing that tells; the Alfredo special case goes), `WorldItem.prompt_target`, `WorldItemLook`, `CoopSession.draw_take`, `ChangeFloats`, `Jaba`, `CajonPanel`, `Hueco`.
- [x] 3.2 `IdentifyWatch` on the notice row, bound by the run HUD.

## 4. Tests

- [x] 4.1 `test_fruta_roja.gd`: the draw; the keeper; what shows and the card; never "nothing to do"; each thing that names a plant; the line; the carry and the host's bound.
- [x] 4.2 `test_matas.gd`: count, cells, manchineel share over seeds, nothing else moves, none off-graph.
- [x] 4.3 `test_fruta_roja_solo.gd`: exactly 1 player, offline, through the real shell: a plant on the sandbar shows its look on the ground, in the bag, on the card and the line; eating names it; the profile keeps it; the next run starts knowing it; a solo Médico names a plant by sight.
- [x] 4.4 `test_fruta_roja_net.gd`: host and client see the same looks; the host's bite names it on the client; a joiner gets the state; a client's profile brings its plants.
- [x] 4.5 `test_item_sources.gd`: the plants' source is the island table; WAITS_ON loses them, and BENCH_WAITS_ON loses the sleeping bait (the beach mushroom grows on the bench islands now).
- [x] 4.6 The keeper crosses with the party: the island keeper freed every session child but its own list at each crossing, so the named plants were forgotten after island 1 and the HUD stopped hearing the keeper. `IdentifyKeeper` joins `IslandTravel.SESSION_NODES`; `test_fruta_roja_solo.gd` names the noni on the sandbar, crosses to the coast cay and finds it still named, with a plant named there said on the notice row.

## 5. Bot and checks

- [x] 5.1 `RunBot`: careful and veteran use and gather only named plants; the novice eats an unnamed fruit; a meta run's carry knows every plant.
- [x] 5.2 `openspec validate fruta-roja`; import twice with no ERROR; smoke 0 problems; the related test files (37, then 33 after merging main's forks, urchins and looks: 260 tests); `test_run_bot` re-pinned to seed 7.
- [x] 5.3 Run bot against la-medida's bands (careful solo, careful four, veteran, novice), before and after. On main e7713a7 without and with fruta-roja: careful solo 22/40 and 23/40, veteran 21/40 and 18/40, careful four 11/20 with it (9/20 on 10e0342), novice 0/20 and 0/20. The careful bot carries the unknown plants and never eats them, so a seed moves by chance, not by the plants.
- [x] 5.4 Docs: ITEMS.md (looks, what names a plant, the islands), ISLANDS.md resource rules, GAME_DESIGN identification line, TASKS.md.
