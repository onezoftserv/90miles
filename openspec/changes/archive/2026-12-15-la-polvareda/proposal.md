# Proposal: la-polvareda

## Why

The owner asked for Don't Starve Together's animation patterns. Running and walking look the same apart from the frame rate: nothing at the feet says the body is pushing hard. In DST a running character leaves small dust puffs behind its feet, which makes speed readable at a glance and gives sprinting a cost you can see (noise, in our stealth game).

## What Changes

- `RunDust`, a child of the player's look drawn behind the body, kicks up small sand puffs at the heels while the pose is RUN and the body moves: two as it sets off, then one every 0.15 s, alternating heels. Each puff rises 3 px, shrinks from 3 px to 1 px in whole-pixel steps and fades out over 0.5 s.
- Puffs keep the world position where they were kicked up, so they trail behind the runner.
- Walking, crouching, crawling, swimming and standing kick up none.

## Solo

Drawing only on every peer, from the pose each peer already picks from synced states. `test_la_polvareda.gd` has exactly one player, offline.

## Calls made without the owner

1. Dust only on RUN, not WALK: it should read as "this body is loud", which matches the stealth rule that running is the noisy gait.
2. One pale cream on every ground (beach, grass, rock), lighter than the dry sand: a per-tile colour needs a terrain lookup in the look, and the first capture showed a sand-coloured puff vanishing on the beach.

## Impact

Drawing only; nothing in the simulation changes and nothing is synced.
