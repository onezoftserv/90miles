# Tasks

## 1. A loot row laid last

- [x] 1.1 Add `SpawnEntryData.laid_last` (bool, default false), documented as a generated island's POI loot only. Verify: the class parses and `test_data_classes` passes.
- [x] 1.2 In `PoiPlacer`:
  - `_pieces` skips a marked row, and `_reach` ignores it.
  - `_place_poi` records the taken POI's marked rows with its anchor.
  - `place_starters` records a starter's marked rows the same way.
  - `place_last`, which `IslandGenerator.attempt_island` calls after the starters with the pickups stream, lays them through `_lay_entry`, which accepts a partial (or empty) lay for a marked row and adds no failure.

  Verify with a test: a fixture POI with a marked row that cannot fit generates with no failure and no pick-ups from the row.
- [x] 1.3 Test that a marked row moves nothing. Generate rocky keys for seeds 1 to 40 with the colony's catalog entry carrying the feather row and without it (a fixture catalog copy). Verify that POIs, other pick-ups, routes and attempt counts are equal.
- [x] 1.4 Import twice, smoke run, and the touched GUT files pass.

## 2. Gull feathers

- [x] 2.1 Draw `tools/art/fixes/items/plumas.png` by hand (16×16, master palette, black outline): a fanned pair of gull feathers, white with grey tips and a quill, every part at least 3 px thick. Then:
  - add its licence block to `tools/art/fixes/License.txt`;
  - list it in `tools/art/item_icons.json`;
  - build it into `game/assets/art/items/plumas.png` with `tools/art/items.py`;
  - add its licence block to `game/assets/art/items/License.txt`;
  - re-pin the count in `tools/art/test_items.py` (126 to 127) with a dated comment.

  Verify: the four Python tool suites pass.
- [x] 2.2 Add `items/plumas.tres`: MATERIAL; tags MATERIAL and TINDER; stack 10; weight 0.1; short names "plumas" and "feathers"; the Spanish and English names and texts from the spec; the icon. Verify: the content check passes and `test_item_icons` passes.
- [x] 2.3 Add the colony's second loot row to `pois/colonia_de_aves.tres`: `plumas` ×4, one a cell, cliff or rock, within 4 tiles, 1 apart, group `plumas`, respawn DAILY, `laid_last`. Verify with a probe over seeds 1 to 200: count the keys laying fewer than 4. Widen to 5 tiles only if any do.
- [x] 2.4 Write `test_las_plumas.gd`:
  - the item, its tags and numbers;
  - the colony's row;
  - seeds 1 to 40: 4 feathers within 4 tiles on cliff or rock, on cells of their own, group `plumas`, DAILY;
  - the quarry pinned lays none;
  - a feather counts as the fogatica's tinder and is spent by it;
  - the bench's "Fogata" row reads "1/1 Yesca" with a feather;
  - the stove lights with a stick and a feather.

  Verify: the file passes.
- [x] 2.5 Write `test_las_plumas_solo.gd`: one offline player on a rocky key (a fixture journey, through the shell), with no grass and no lighter and 2 driftwood, picks a feather at the colony and lights a fogatica on rock; the feather is spent. Verify: the file passes.
- [x] 2.6 Run every test that touches the rocky key or pins an island's text or hash. Re-pin with dated comments only those that pin the rocky key's text or pick-up list. Verify: they pass.
- [x] 2.7 Import twice, smoke run, and the touched GUT files pass.

## 3. Docs, bands and the whole suite

- [x] 3.1 Update the docs:
  - `docs/ISLANDS.md` §5: the "Not yet" line, and a "Built as (`las-plumas`)" note.
  - `docs/ITEMS.md` Materials: the feathers' row.
  - `TASKS.md`: the rocky key's follow-ups line, and a `las-plumas` entry.

  Verify: the docs name the item, the colony, the count and the dawn refill.
- [x] 3.2 Measure the bands, paired, same seeds, against the radio branch (D6):
  - the shipped journey, careful 20 and four players 10;
  - `--heading=rock_colony`, careful 20 and four players 10.

  Record them in design.md D6 and `TASKS.md`. Verify: the logs are kept and the numbers recorded, with any lane outside its target named.
- [x] 3.3 Run the full GUT suite on a frozen copy (three shards), and the four Python tool suites. Verify: no failures but main's known pending test.
- [x] 3.4 Import twice and smoke run on the final tree. Verify: both are clean.

## Workflow follow-up

- Open the PR after the radio change (`la-onda-corta`) merges: rebase onto main, squash, push and open the PR. Archive `las-plumas` in the next docs PR.
