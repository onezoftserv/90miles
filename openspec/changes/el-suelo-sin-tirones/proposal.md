# Proposal

## Why

Measured with `perf_probe` on 2026-12-21: the whole ground was drawn again, tile by tile, each time the tide turned: 0.8 to 1.1 s on the biggest reef and 0.4 s on the mangrove, four times a day, with the game frozen for everyone. The king tide, the hurricane's surge and the final bar's flood did the same at each step. A landing drew the ground twice, once as built and once with the tide on it, about 60% of a 1.4 to 2.4 s freeze.

## What Changes

No tile, mask or rule changes: the same ground is drawn, and the ground the bodies walk on still turns at once.

- What TerrainView draws is worked out as plain data (`TerrainPaint`) that any thread can make.
- A change of the same ground is worked out only where it reaches, on a worker thread, and only the tiles that changed are set. The old ground stays on screen meanwhile (a fraction of a second).
- The next island's drawing is worked out with the island, on its thread, while the party is still on this one.

## Capabilities

### Modified Capabilities

- `art-pass`: a changing ground is drawn without holding the game.

## Impact

`scripts/art/terrain_paint.gd` (new), `scenes/art/terrain_view.gd`, `scripts/art/sea_mask.gd`, `scripts/levels/generation/island_source.gd`; tests in `test_el_suelo_sin_tirones.gd`. Solo: one offline player sees the same ground (tested).
