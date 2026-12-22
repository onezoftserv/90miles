# Proposal

## Why

The second finding of the 2026-12-22 afternoon review. The signal mirror calls the fishing boat at noon, and the hail is a ring filling over a player who does nothing: no glass, no light, at the one moment the item exists for.

Photographing it showed a second thing. The boat is called from a shore cell and is drawn on that cell, 48 px wide, so half of it lies on the sand, over the player who hails it and often over the raft's stakes. The dolphins lie on the wet sand the same way.

## What Changes

- While a player holds the hail with the mirror by day, the glass shows over their head, catches the sun, and throws a beam and a patch of light on the boat, on and off as the wrist turns.
- The fishing boat and the dolphins are drawn out on the water, as far as it takes to clear the beach. They are called from the same cell as before.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added.

## Impact

`espejo_senas.png` (own work), `mirror_hail_look.gd` (new, a child of every route sighting), `route_sighting_look.gd`, `sighting_art.gd` and its `.tres`. When the boat shows, who may call it, from where, whether it stops and what a patrol sees are the same. `capture_islands` gains `--hail` and `--give`. Tests in `test_el_espejo_brilla.gd` (one offline player).
