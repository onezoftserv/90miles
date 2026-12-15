# Proposal: el-faro-apagado

## Why

`docs/ISLANDS.md` "Chain variants" gives every chain a second variant the generator picks per visit; none is built and nothing picks one (`ChainData.variant_weight` is read by nothing). The lighthouse key's Variant B, *the dark lighthouse* (Caridad has died this run; her list, her lamp and a letter remain; Alfredo may be there instead; no well water until it is fixed), is the piece the endings thread waits on for Caridad's absence. This change builds the variant pick and the dark lighthouse's island; the endings thread then lays her list, lamp and letter on it.

## What Changes

- **Chain variants are picked per visit.** A chain lists its variants (`ChainData.variants`, `ChainVariantData`); when the island is generated the variant is drawn from the run seed, the island's index and the chain id, weighted by the chain's own `variant_weight` (the standard) and each variant's `weight`. Seed 0 (an island as drawn, the tests' runs) always gets the standard. The draw uses its own dice, so the island's ground is the same whichever variant comes. The island text names the variant (`variant <id>`), so a client and a joiner read it from the host's text; a standard island's text is unchanged.
- **What a variant may change, for now:** its name and description, the NPCs who are not there (`absent_npc_ids`), the island's fittings that start broken (`broken_poi_ids`), and a line each player says on landing. A variant that swaps the painter, the POIs or the creatures (the blue hole, the quarry, the resort) comes with its own change.
- **The dark lighthouse** (`apagado`, weight 0.35 against the standard's 1.0: about one lighthouse in four): Caridad is not in the keeper's house; the house stands dark and empty (still the island's shelter, with its coil of rope); the well's bucket rope has rotted and the bucket lies at the bottom: no water until a player fixes it.
- **Fixing the well:** with a rope in the pack, holding interact at the well for 6 s ties a new rope to the bucket (the rope is spent) and the well works as on the standard island from then on (one well cup every 20 s, never dry). A companion who mends faster standing near (Papo, REPAIR_SPEED ×2) halves the hold. The host keeps the well's state; every client in the run hears it, and a joiner reads it with the join state. A lone player fixes it the same way.
- **Telling:** on landing on a variant island each peer's own player says the variant's line once in a bubble only that peer sees (or the notice row shows it with no standing player); the map page names the island by the variant's name; the well's prompt says what it needs.
- **The run bot** fixes the well when it would draw from it and carries a rope (it picks up the house's rope as it picks up any), and otherwise drinks as it does on a lighthouse with no well.
- **Left for the endings thread** (told when this lands): Caridad's list, her lamp and the letter in the dark house, Alfredo there instead, and where her charts and compass go when she is not there to give them.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Chain variants" (the per-visit pick and its seed), "Every peer reads the same variant" (the island text), "What a chain variant changes", "The dark lighthouse" and "Fixing the broken well".
- `npcs-dialogue`: ADDED "An NPC a chain variant leaves out".
- `ui-shell`: ADDED "Telling a chain variant" (the landing line, the map page's name) and "The broken well's prompt".

## Impact

- Data: `ChainVariantData` (new class in `game/scripts/data/`); `ChainData.variants`; `chains/lighthouse_caridad.tres` (its variant `apagado`); the well's lines in `hud_text.tres`; the variant's lines.
- Code: `ChainVariants` (the pick, the variant of a layout); `IslandSource.reef_island` and `IslandLayoutWriter` (the draw after the dressing; the `variant` line, read back by the text parser); `NpcKeeper._place_all` (absent NPCs); `PoiFittings` and `Well` (broken, the fix hold, its sync and join state); a landing line watcher on the HUD; the run bot's well rule.
- Tests: `test_el_faro_apagado.gd` (the pick over seeds, seed 0, the weights, the text round trip, the ground unchanged), `test_el_faro_apagado_solo.gd` (1 player, offline, through the shell: land on the dark lighthouse, no Caridad, the line, the well refuses water, a rope fixes it, the cup), `test_el_faro_apagado_net.gd` (host and client: the same variant, the fix seen by the client, a joiner reads the fixed well). The lighthouse's existing tests keep the standard variant where they need Caridad.
- Docs: `docs/ISLANDS.md` (the variants' "Built as"), `TASKS.md`.
- No new autoload. Solo: a lone player lands, finds the well broken and fixes it with a rope; nothing needs a teammate (Papo only shortens the hold).
