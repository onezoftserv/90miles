## Why

The next island is made on a worker thread while the party is still on this one, and that thread is meant to read its own copy of the catalog. Reading the island it made, to choose the look of each standing POI, it fell back to the game's catalog and filled its cache while the main thread was using it.

## What Changes

- **A reading takes a catalog** (`IslandLayout.build`), and every reading a worker reaches passes the thread's own.
- **The dressing thread has the POIs loaded first**, as the chain's thread already has.
- **Solo:** the same for one player offline; co-op: every peer prepares the same way. Nothing new is sent.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: "The next island is ready before the travel".

## Impact

- `scripts/levels/island_layout.gd`, `scripts/levels/generation/{island_source,island_generator,island_layout_writer,paraje_dresser,paraje_text}.gd`.
- Test: `test_cada_hilo_con_lo_suyo.gd`.
