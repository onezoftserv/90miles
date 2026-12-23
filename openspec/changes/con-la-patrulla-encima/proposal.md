## Why

Playing the ways out of a run by hand (2026-12-23, real window, one player): caught on the beach and rowed away, the player opens the menu while Captain Rodríguez talks and picks "Guardar y salir". The menu answers "En alta mar no hay dónde parar. En tierra sí." There is no open sea: they are under arrest, and there are words for that, "Con la patrulla encima no se puede.", which nobody rowed away ever read.

## What Changes

- While anybody is in the patrol's hands, the menu says so, also when the patrol has already taken them off the island. The open sea is the reason only when nobody is caught.

## Capabilities

### Modified Capabilities

- `ui-shell`: which reason comes first when a run can't be left for later.

## Impact

`run_save_keeper.gd` and `party_save_keeper.gd`: two questions change places. No line is new, and nothing goes on the wire.
