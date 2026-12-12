# Proposal: el-pop

## Why

The owner asked for Don't Starve Together's HUD and animation patterns. When something goes into the bag, the strip changes without a sign: a count goes from 2 to 3 in 3×5 digits, which the eye misses while it watches the beach. el-recogido already flies the item to the hands; the HUD half of that moment is missing.

## What Changes

- A strip slot that gains (a new item, or more of the one it holds: a take, a craft, a hand-over, a catch) hops its icon (or its letters) 3 px up and back down over 0.2 s, in whole pixels.
- A slot that loses, or one shown for the first time after the strip is bound to a body, does not hop.

## Solo

The local strip only. `test_el_pop.gd` has exactly one player, offline.

## Calls made without the owner

1. A hop, not a scale-up: the strip is drawn at native resolution, and a 16 px icon scaled by 1.2 smears rows.
2. No sound of its own: the pick-up sound already plays.
3. Meters are left alone: damage-feedback already lights the gained slice of a bar.

## Added later (la-mano)

Choosing a slot that holds an item hops its icon once, the same hop as a gain: in DST the chosen inventory item pops up, so the eye follows the selection along the strip. An empty slot has nothing to hop.

## Impact

Drawing only on the local HUD.
