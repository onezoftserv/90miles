## Why

A review of 2026-12-22 found, by running them, five faults in what an item carries with it:

- A tied jaba or closed cooler could not be opened while the military belt was worn.
- The chamber's flood emptied a jaba in hand, renewed tools and food, and took worn gear.
- An ánima's nudge disarmed a set snare and made rotten food fresh.
- What fell when a worn belt left lost its uses, its rot and the jaba's contents.
- A bench craft under way finished while the player was downed.

## What Changes

- Opening a bundle counts the belt's pockets.
- The flood leaves in hand a sealed bundle and anything worn; what it takes floats as it was.
- A nudged item keeps its uses and freshness, and a trap its night.
- A bundle stays carried when a belt's pocket goes; what falls keeps its uses and freshness.
- A downed, captive or dead body finishes no bench craft.
- **Solo:** all but the nudge are solo faults too, and are tested with 1 player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: MODIFIED host-authoritative crafting and gear that adds slots.
- `coop-networking`: MODIFIED the ánima.
- `island-generation`: MODIFIED the low-tide chamber.

## Impact

`scripts/components/inventory.gd`, `scripts/world/tide_keeper.gd`, `scripts/animo/anima.gd`, `scripts/crafting/{trap_keeper,crafter,effect_applier}.gd`, `scenes/player/player.gd`. Nothing new is sent between peers.
