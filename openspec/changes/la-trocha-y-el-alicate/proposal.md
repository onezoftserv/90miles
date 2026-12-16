# Proposal: la-trocha-y-el-alicate

## Why

`docs/ITEMS.md` promises two tools more than they do. The machete "cuts mangrove paths", and the pliers "pull nails, open cans, repair". In the game, the machete knocks coconuts down, cuts harvests and forces a lock, and the pliers open cans, force a lock and loosen the almendrón's shaft. Nothing reads CUT_PATH in the mangrove, nothing reads PRY_NAILS at all, and REPAIR only reads at the almendrón. `TASKS.md` lists all three as "Gear capabilities nothing reads yet", for the islands thread, with `el-manglar` (the mangrove key) and `wreck_freighter` (the shipwreck reef, `el-carguero`), both built now.

Both places were built with these tools in mind. The mangrove halves a player's walk, which is its point as a hiding place and its cost as a crossing. `docs/ISLANDS.md` §8 says thirty years of balseros have slept in the freighter's hull, and its galley already lays eight loose nails, the one place on the reef where nails come from.

## What Changes

- **The trail (CUT_PATH).** A player who wades the mangrove with a machete in hand cuts the cell they stand on. They and anyone after them wade a cut cell at 0.8 of their speed instead of the roots' 0.5. With the machete in hand, the uncut roots give way at 0.8 too. The machete loses a use for every 10 new cells it cuts. A cut cell still hides a player and still shades, and the tide still floods it. The trail lasts the stay. Each peer draws it as trampled mud and stumps.
- **The freighter's nails (PRY_NAILS).** The freighter's hull has a row of nailed deck plates at its cell. With pliers in hand, a 4 s hold pries two nails out, up to four pulls a stay (eight nails). Each pull wears the pliers one use. Bare hands, or any other tool, read that it takes pliers, and a press does nothing. A pull gives only what fits in the bag, and the rest stays in the plates.
- **Quicker repairs (REPAIR).** Pliers in hand halve a repair hold: an escape route's repair (bailing the wreck or the skiff, and the rowboat's oar steps, the same holds a mending companion shortens), a broken well's fix and a cut generator's fix. They never wear for it. Where a stage's own tool already sets its hold (the almendrón's shaft), the pliers don't halve it a second time.
- **The run bot.** No rule. It never holds a machete or pliers in the roots or at a repair, so its bands do not move.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `player-movement`: ADDED "A trail cut through the mangrove".
- `island-generation`: ADDED "Nails pried from the freighter".
- `escape-routes`: ADDED "Pliers make repairs quicker".
- `coop-networking`: ADDED "The trail on every peer" and "The freighter's nails on every peer".
- `content-data`: ADDED "Pry data" and "The trail's data".

## Impact

- Code:
  - New `TrochaKeeper` (a session child, furnished with the island where it has mangrove) and `TrochaTuning`.
  - New `PryData` (a `DataPart`, `PoiData.pry`) and `PrySpot` (an `Interactable` fitting), which `PoiFittings.furnish` stands.
  - `PlayerBody`: its step's speed factor reads the trail.
  - `ToolVerbs.repair_share`, read by `RouteSighting`, `Well` and `Generator`.
  - `ContentValidator`: checks a POI's pry data.
- Data: `tool_verbs.tres` (the pliers on the plates, the pliers on repairs), `trocha_tuning.tres`, `pois/casco_carguero.tres` (its pry data), `hud_text.tres` (three prompts and their labels), `item_card_tuning.tres` (two tool phrases).
- Tests: new `test_la_trocha_y_el_alicate.gd`, `test_la_trocha_y_el_alicate_solo.gd` and `test_la_trocha_y_el_alicate_net.gd`; `test_data_classes.gd` and `test_tool_verbs.gd` re-pinned with dated comments.
- Docs: `docs/ITEMS.md`, `docs/ISLANDS.md` §3 and §8, `TASKS.md`.
- No new autoload, no new art (the trail and the plates are drawn in code), nothing in `backend/`.
