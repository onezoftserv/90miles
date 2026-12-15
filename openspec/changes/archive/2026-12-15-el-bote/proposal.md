# Proposal: el-bote

## Why

The owner asked for Don't Starve Together's animation patterns. Loot already flies out of a kill or a dismantled structure (loot-fling), but it stops dead where it lands, and a remainder with no room in the bag just appears at the player's feet. In DST loot pops out and bounces once, which tells you where it fell and that it is new.

## What Changes

- A thrown `WorldItem` hops once more as it lands: 3 px high over 0.14 s, in whole pixels, then lies still.
- A remainder with no room in the bag is drawn dropping from the player's hands (10 px up) to the feet, and bounces there.
- Where the item lies and when it can be taken do not change.

## Solo

Drawing only, on every peer, from the spawn message's `from` that loot-fling already sends. `test_el_bote.gd` has exactly one player, offline.

## Calls made without the owner

1. One bounce, not two: at 3 px, a second hop would be a single pixel and read as jitter.
2. Only items that were thrown bounce; items laid by the island at load (finds, caches, pages) lie still, so a new island does not wobble everywhere on arrival.

## Impact

Drawing only; the item's position, the take and the spawn message are unchanged.
