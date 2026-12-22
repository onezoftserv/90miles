class_name InlandLook
extends Resource
## monte-adentro (art-pass "Ground that does not repeat"): how the inside of one kind of ground is
## drawn. Its sheet has 16 columns, the mask of the cell's corners that hold the ground's feature
## (NW 1, NE 2, SW 4, SE 8: a bush in the scrub, black water in the mangrove, fallen leaves in the
## hammock), by one row per variant. TerrainArt.inland_mask picks the corners from the island's art
## key alone, in patches, so every peer draws the same ground.

## The ground, and its sheet's source in terrain_tiles.tres.
@export var terrain: DataEnums.Terrain = DataEnums.Terrain.SCRUB
@export var source: int = -1
## Rows of the sheet.
@export_range(1, 16) var variants: int = 1
## The share of the corners that hold the feature, about, and how many cells wide its patches run.
@export_range(0.0, 1.0) var share: float = 0.4
@export_range(1.0, 16.0) var patch_cells: float = 3.0
## Whether a corner on the ground's edge holds the feature (the scrub's bushes line its edge) or never
## does (the black water keeps to the inside).
@export var on_edges: bool = false
## Whether a cell with the feature on all its corners keeps its layer's own tile (the thick scrub).
@export var full_keeps_own: bool = false
## el-farallon: the feature is the ground itself (the cliff's broken teeth, the beach's pebbles) over the
## bare rock of its kin: a corner holds it when no land of another kind touches it. `share`,
## `patch_cells` and `on_edges` are not read.
@export var of_its_kind: bool = false
## The same tiles as they stand before a body on them, clear where it shows (art-sprite-polish D5, the
## bush front): null for a ground that covers nobody.
@export var front: Texture2D = null
