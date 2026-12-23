## Why

Playing the ways out of a run by hand (2026-12-23, real window, one player): caught on the beach and rowed away, the player opens the menu while Captain Rodríguez talks and picks "Guardar y salir". The menu answers "En alta mar no hay dónde parar. En tierra sí." There is no open sea: they are under arrest, and there are words for that, "Con la patrulla encima no se puede.", which nobody rowed away ever read.

## What Changes

- While anybody is in the patrol's hands, the menu says so, also when the patrol has already taken them off the island. The open sea is the reason only when nobody is caught.
- Nobody holds the dead: a friend who died in the patrol's hands keeps the mark until the next landing, and the host could not keep the run for the rest of that island, with "Con la patrulla encima de alguien no se puede." and nobody held.
- With friends, a rider whom the cutter rammed reads "Te tiene la patrulla. Esperando a: Papo" while the others finish the island, and not that they wait on a shore they never reached.

## Capabilities

### Modified Capabilities

- `ui-shell`: which reason comes first when a run can't be left for later.
- `escape-routes`: what a rider in the patrol's hands reads while the rest of the party plays on ("Split parties").

## Impact

`run_save_keeper.gd` and `party_save_keeper.gd`: two questions change places, and the dead are not asked about. `game_shell.gd`: one new line, in Spanish and English. Nothing goes on the wire.
