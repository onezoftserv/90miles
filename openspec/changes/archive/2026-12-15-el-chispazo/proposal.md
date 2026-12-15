# Proposal: el-chispazo

## Why

The owner asked for Don't Starve Together's animation patterns. A blow on a creature flashes it white (la-pelea) and squashes it (el-rebote), but nothing marks the contact itself. DST puts a small spark where a hit lands, which makes a blow read as a blow even when the flash is lost in a crowd or at night.

## What Changes

- Each new blow on a creature shows a small four-ray star over its body: a cream plus with a dark 1 px edge, 4 px rays for 0.07 s, then 2 px rays, gone at 0.14 s.
- Sparks alternate 3 px to either side, so two quick blows do not stack in one spot.
- The count of blows a joining peer first reads makes no spark.

## Solo

Drawing only, from the synced `hit_serial` HitFlash already reads, on every peer. `test_el_chispazo.gd` runs with no session, the offline case.

## Calls made without the owner

1. Over the body (7 px above the feet), not at the attacker's side: the blow's direction is not synced, and adding it for a spark is not worth the bandwidth.
2. Creatures only: a struck player already blinks, squashes, shakes the HUD bar and flashes the screen edge.

## Impact

Drawing only; nothing in the simulation changes and nothing new is synced.
