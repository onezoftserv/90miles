## Why

Two real windows, 2026-12-23: a co-op run left on the second island was picked up again, and both screens opened on "Día 1 · Milla 0 [...] Son noventa millas." over a phase window that said mile 6. The libreta's card opens on the promise whenever a HUD goes up, and it did not know that this run was already on its way. Alone it is the same, and so for a guest whose line dropped and who comes back an hour later: they are sent back to the first page.

## What Changes

- A run that is gone on with opens its card on the last page written in that player's libreta: the island they are on, with its day and mile. The promise is read once, when the run starts.
- A run left before any page was written (the first island) still opens on the promise, which is the only page there is.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `libreta`: "The promise": when a run starts, not when it is picked up again.

## Impact

`libreta_keeper.gd`, `run_snapshot.gd`. Each player's own card; nothing is sent and nothing the simulation reads changes.
