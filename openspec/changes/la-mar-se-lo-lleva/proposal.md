## Why

On one run in four the full-moon tide floods the first island from midday to dusk. Everything the sea covered stayed drawn on top of it: gulls stood on the water with their shadows, tufts of dry grass grew out of it, a track in the sand and the mound of a buried cache lay on it, and both could be followed and dug. A new player can meet this in their first five minutes.

## What Changes

- The gulls and the small crabs leave when the sea comes over their spot, as before any other threat, and come back once it is dry.
- Low plants are not drawn while their cell is under water. Whatever is taller than its cell stands out of it, and the mangrove's own shoots live in it.
- A track or a buried cache under water is not seen, followed or dug, and is there again when the water leaves.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `art-pass`: the ambient wildlife and the low plants under a tide.
- `island-generation`: the tracks and the buried caches under a tide.

## Impact

`wildlife_view.gd`, `growth_view.gd`, `trail_keeper.gd`, `buried_cache.gd`, `buried_caches.gd`. No number changes, and nothing new is sent: every peer reads its own ground.
