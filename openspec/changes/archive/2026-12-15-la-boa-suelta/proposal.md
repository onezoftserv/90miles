# Proposal: la-boa-suelta

## Why

The islands thread's lighthouse bands (2026-12-14) had the careful solo bot die to the boa on 3 of 40 lighthouse runs (seeds 9, 26, 54). Seed 26 on main: the bot walked into the old garden at full health and was dead 60 s later. A hold without mashing squeezes 50 (10 a second for 5 s), the boa rises again after its 30 s retreat, and two holds take 100. The bot never mashed (it did not know about `pinned`) and walked straight back into reach. The bestiary's majá is a scare in the garden, and Cubans say it does nobody harm: it should hurt, never kill on its own.

## What changes

- `GrabData.spare_health` (default 0, which keeps every other grab as it is): the hold lets go in place of a squeeze that would leave the held player at or below it. The boa's is 15. `HiddenAmbush.spared` counts those let-gos for tests.
- The run bot (tests/helpers/run_bot.gd): a pinned body mashes interact (every policy but idle, as the hint says), and the evade step backs away from a boa once it has shown itself (rising, or after a hold).

## Capabilities

### Modified
- `creatures-ai`: "The boa" (it never squeezes anyone to death).

## Impact

One exported field on `GrabData`, one check in `HiddenAmbush._hold`, one line in `boa.tres`, and the bot. No new sync. Shared difficulty is untouched: no meter, stage or crossing number moves.
