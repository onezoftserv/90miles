# Design

## Context

`InlandLook` (`monte-adentro`) draws the inside of a ground from 16 tiles, one for each set of corners that hold the ground's feature, and picks the corners by a smooth noise. Rock, shingle and cliff are kin (`la-piedra`): each counts the others' corners as whole, so all their land cells are inside cells.

## Decisions

- **D1 Rock takes an inland look as it is**, its feature a patch of soil and grass on about a quarter of the corners. The grass of the reefs' rock comes with it.
- **D2 Cliff and shingle use the same sheets with another rule for the corner** (`InlandLook.of_its_kind`): the feature is the ground itself, and a corner holds it when no land of another kind touches it. Water does not count as another kind, so the teeth run whole to the sea. The ground therefore ends in the middle of the cells that border other ground, in a ragged line, over the same bare rock both sides draw. It costs four lookups a corner and rolls nothing.
- **D3 The bare rock under all three is the same tile set**, so nothing shows where one sheet ends and the next begins.
- **D4 Cells with a shore keep `plain_shore.png`**, whose rock, shingle and cliff rows are cut from new full tiles. Such a cell shows its ground whole; at the two ends of the cliff that leaves a corner or two square, too small to be worth a second sheet of 256 tiles.
- **D5 The chamber's cell is chosen by the sides on which the chamber goes on**, so any shape of hollow gets one rim. It is ground and not a thing, so it moves from `structures/`, where every frame must have a dark outline, to `terrain/`.
- **D6 The turn is told in the hollow itself**: the flooded tile is laid over the dry one, clearer to denser with the warning steps, instead of a blue rectangle that grew from the bottom of each cell. At high tide the keeper draws nothing there: the live ground is deep water and `TerrainView` draws it with its surf.
- **D7 The old variants are removed**, not kept beside the look: no cell could reach them any more.

## Rejected

- A noise-made edge between rock and cliff that ignores the cells: the brink is where a step costs health, so what is drawn must stay within half a tile of what is true.
- Lifting the cliff as a wall with height: the sea is seen from above at the same scale, and a wall would hide the cells behind it.

## Reference games

The clones in `reference/` are not on the machine this was built on: the first three are taken from what earlier changes read there (`art-rampas`, `la-piedra`), and the line marked so is from memory.

- **Shattered Pixel Dungeon**: `DungeonTileSheet.stitchWaterTile()` changes the water cell alone by its four sides and leaves the ground beside it whole. Borrowed: only the cliff and the pebbles change at a border, the bare rock never does (D3). Its chasm gets its top row from the floor above it (from memory, not checked): the lip belongs to the ground that breaks off, as in D2.
- **Brogue CE**: `CHASM_EDGE` is safe ground round a chasm that warns of it. Borrowed: the brink is a band one can see and stand on; here the cliff's own cells are it.
- **DCSS**: `tileview.cc` `tile_floor_halo()` gives a cell one of eight edge tiles by which neighbours are the feature. Same idea as D2 and D5, with corners in place of sides for the ground.
- **Don't Starve Together**: nothing looked up for this change; it is ground art, and no rule moves.

## Measured

The look is worked out with the rest of the ground on the worker thread; the rule reads 16 cells for a cliff or shingle cell, against 25 for the noise.
