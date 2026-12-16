## 1. Kinds of bundle

- [x] 1.1 `JabaTuning`: the put, tie and no-room word ids, with the jaba's as defaults (`jaba_put`, `jaba_tie`, `jaba_no_room`).
- [x] 1.2 `ItemData.bundle_kind` (Container group); `Jaba.kind_of(item)` and `Jaba.kind_for(id, inventory)`, where none is the jaba's.
- [x] 1.3 `Jaba.open` leaves the bundle's own kind's item. `Inventory.spoil` turns each bundle at its kind's pace. `Spoilage.advance` is one stack's clock, shared.
- [x] 1.4 `JabaAbierta`:
  - exported `tuning` and `art`;
  - prompts and the hold from its kind;
  - the stacks lying on it turn on the host at the carried pace.
- [x] 1.5 The strip's refusal reads the bundle's kind; a lost raft's salvage lays the kind's left item.
- [x] 1.6 `RecipeData.dismantle_prompt_id`, read by `Dismantle.prompt_id_for`.
- [x] 1.7 The content check of a kind (`ContentValidator`): its item, recipe, left item, stacks, pace and words.
- [x] 1.8 `SpawnEntryData.own_dice`: `PoiPlacer.place_last` lays the rows on the shared dice, then each row on its own dice from `PoiPlacer.own_dice(pick-up seed, POI id, row index)` (seeded by `IslandSeeds.row_seed`, SHA-256); the content check refuses own dice on a row not laid last.

## 2. The cooler's data and art

- [x] 2.1 `resources/nevera_tuning.tres`.
- [x] 2.2 `items/nevera.tres` and `items/nevera_cerrada.tres`.
- [x] 2.3 `recipes/nevera_abierta.tres`.
- [x] 2.4 `scenes/structures/nevera_abierta.tscn`.
- [x] 2.5 The HUD words: `nevera_open`, `nevera_put`, `nevera_close` (verb and label) and `nevera_no_room`.
- [x] 2.6 Own-work art, built into `game/assets/art/`; `item_icons.json`, `structure_sheets.json`, the licences, and the icon count 133 → 135:
  - the two icons;
  - the open cooler's sheet.
- [x] 2.7 The tour boat's row: one `nevera` within 3, group `lancha`, `laid_last` and `own_dice`.

## 3. Tests

- [x] 3.1 `test_la_nevera.gd`:
  - the kind's data and the content check;
  - setting down, filling to 4, closing, the take-down word;
  - half pace closed, carried pace open, the open jaba too;
  - opening leaves the cooler;
  - thieves and the overboard rule;
  - the cajón's pace;
  - the tour boat's cooler on seeds 1–40, moving nothing, and none at the river mouth.
- [x] 3.2 `test_la_nevera_solo.gd`: 1 player, offline, through the shell on the mangrove key.
  - Finds the cooler by the tour boat.
  - Sets it down, fills it, closes it, carries it.
  - Lets 100 s pass at half pace, then opens it and sets it down again.
  - A raft worn through by the landing brings a closed cooler ashore opened, beside what it held.
- [x] 3.3 `test_la_nevera_net.gd`:
  - the open cooler's count and prompt on a client;
  - the closed cooler reaches its carrier with its contents;
  - the client's ask opens it on the host and leaves the cooler.
- [x] 3.4 The jaba, cajón, salvage, item-source, content and icon tests green; import twice, smoke, the whole GUT suite, the Python tool suites.

## 4. Docs and measures

- [x] 4.1 `docs/ITEMS.md`: the cooler's line and the open bundle's spoiling.
- [x] 4.2 `docs/ISLANDS.md`:
  - the tour boat's row;
  - the mangrove's "Not yet" list;
  - a "Built as" paragraph.
- [x] 4.3 `TASKS.md`: the el-manglar follow-up struck, and the change's entry.
- [x] 4.4 Bands paired against main, written into design D11.
