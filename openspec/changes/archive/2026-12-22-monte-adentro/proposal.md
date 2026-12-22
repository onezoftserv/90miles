# Proposal

## Why

The 2026-12-22 art review looked at all 17 islands and variants in the running game. The two worst things on the ground are the ones that cover the most of it:

- **The mangrove is a flat carpet.** The type is called the mangrove maze and has no mangrove in it: one brown tile with a green weave, repeated over 60% of the island, no tree, no root, no water between them. The river mouth and the lagoon's hammocks are the same.
- **Whole scrub is a grid of identical round bushes.** The lighthouse key, the rocky key and the storm key are covered with rows of the same bush at 16 px, which reads as wallpaper and not as undergrowth.

Both were drawn for the sandbar's small patches (`art-pass`, 2026-11-14) and never looked at again when the islands grew.

## What Changes

- The inside of three grounds gets its own sheet: **thicket** (scrub: low undergrowth with clumps of bushes where the ground says so), **mud** (mangrove: mud with black standing water) and **leaf litter** (hammock). Neighbouring cells share their corners, so a pool or a clump runs over many cells with an outline of its own.
- **Things grow on the ground**: red mangroves on prop roots, a dead one, almácigo and júcaro trees, sea grape, guano palm, hicaco, tall grass, ferns, seedlings, breathing roots, a fallen trunk, boulders and tufts in the rock's cracks. All drawing: nothing blocks, hides, gives or burns.
- Whoever stands behind a tree is seen through a hole in it, players, creatures, people, companions, items and structures alike.
- A player in the undergrowth is covered by tall grass up to the waist, not by the ground's opaque tile.
- The machete's trail takes the tree on its cell with it.
- `tests/manual/capture_islands.tscn`: a picture of any whole island of the running game by its chain, variant, set pieces and hour, for this review and the next.

## Capabilities

### Modified Capabilities

- `art-pass`: "Scrub varies" and "Cover over a crouched body" change; three requirements are added.

## Impact

`scripts/art/` (`terrain_art.gd`, `terrain_paint.gd`, `terrain_art_data.gd`, new `inland_look.gd`, `growth_look.gd`, `growth_rule.gd`), `scenes/art/growth_view.gd` and its shader, one node in `sandbar_island.tscn`, seven sheets in `assets/art/terrain/`, `IslandLayout.taken_cells()` made public. No change to the simulation, the net or the run bot. Tests in `test_monte_adentro.gd` (one offline player).
