# Proposal: el-pescador-crudo

## Why

Content-batch-9 left one line for the Pescador: raw crab and raw fish should never poison him. The raw fish's own description already says so ("Dicen que los pescadores lo comen así y no les pasa na'"), but every background is poisoned the same today.

## What changes

- The poison effect on `fish_raw` and `crab_raw` gets a condition: the actor is not the Pescador (`BACKGROUND_PRESENT pescador`, scope ACTOR, negated). Everyone else keeps the 30% chance of poison; the Pescador eats them raw and is fed.

## Capabilities

### Modified
- `crafting-inventory`: "The Pescador eats raw seafood unharmed".

## Impact

Two item files. No code: the applier already checks an effect's conditions.
