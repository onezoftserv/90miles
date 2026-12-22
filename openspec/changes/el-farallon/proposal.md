# Proposal

## Why

The 2026-12-22 art review put the rocky key third and its tide chamber fourth among what looks worst:

- **The rock is one grey mass.** One crack tile (and three near copies) repeats over the whole island.
- **The cliff does not read as a drop.** Each cell draws its own lit lip and dark foot, so the band looks like a stair of dark bricks. A step off it costs 10 health; it should look like it.
- **Rock, stones and cliff meet along the grid's squares.** They are kin, with no sand between them, and nothing softens the change.
- **The cave's low-tide chamber is a row of black-bordered squares**, one a cell, and at high tide the same squares lie on top of the sea the island already draws there.

## What Changes

- The bare rock is smooth limestone with a crack or a pit here and there and patches of soil and grass, six variants a shape.
- The cliff is dog's-tooth limestone, lit from the upper left, with a lit lip where the flat rock breaks off. It ends halfway over the cells beside other ground and runs on to the sea.
- The stony beach is round pebbles that thin out over the bare rock the same way.
- The chamber is one hollow with one rim, its floor wet; before the turn the water shows through more and more, and at high tide the island's own sea is all there is.
- The rock's three old full-tile variants go, with the rule that picked them.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added.

## Impact

`scripts/art/` (`inland_look.gd`, `terrain_art.gd`, `terrain_art_data.gd`), the chamber's drawing in `scripts/world/tide_keeper.gd`, three sheets and the chamber's in `assets/art/terrain/`, three rows of `plain.png` and `plain_shore.png`. Every island with rock changes with it (the reefs, the lagoon). No change to the simulation, the net or the run bot. Tests in `test_el_farallon.gd` (one offline player).
