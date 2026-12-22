## Why

The Caridad medal is the only keepsake that saves a life: once a run it stands its holder up when their health hits zero. When it does, the game says nothing. Health jumps from 0 to 30 in the middle of a bite, and the player neither learns that the medal worked nor that it will not work again.

## What Changes

- The moment the medal raises them, the player reads that it did and that it will not again this run, with a sound. In co-op the host tells the client it happened to.

## Impact

- Specs: `survival-meters`.
- Code: `run_hud.gd`, `coop_session.gd` (one message to that client), `hud_text.tres`. What the medal does is unchanged.
