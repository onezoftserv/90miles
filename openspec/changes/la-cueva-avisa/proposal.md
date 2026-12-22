## Why

On most reefs the back of the cave opens only at low tide, and a crevice there holds one of the better finds: fins, a compass, a machete. Nothing says so. The one sign is a 13-pixel mark beside the clock that no page explains. Whoever finds it and stays past the turn loses energy, morale and maybe what is in their hand, and the game does not say that either: no code listens to the signal that announces it.

## What Changes

- Near the cave's back, the player says once an island that it is full of water and to come back at low tide, or that the tide has opened it.
- Inside it, as the turn nears, the player says the water is coming in.
- Caught by the flood, the player says so, and what the sea took from their hand. A client's player is told by the host.

## Impact

- Specs: `weather-daynight`.
- Code: `marea_watch.gd`, `tide_keeper.gd` (a signal, and one message to the caught client), `hud_text.tres`. No cost, chance, time or find changes.
