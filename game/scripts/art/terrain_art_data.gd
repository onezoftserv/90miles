class_name TerrainArtData
extends Resource
## Which tile each terrain kind gets, only in res://assets/art/terrain/terrain_art.tres (the script
## has no defaults, like ArtTuning): the layer of every land kind, the source ids of the layers'
## tile sets, the picks that replace a corner set's tile and the depth step of each water kind.
## A new terrain kind is an edit of this file and of the sheets, never of a script (design.md D11).

const STANDARD_PATH: String = "res://assets/art/terrain/terrain_art.tres"

## The corner-set layers from the bottom up: a layer counts its own kinds and those of the layers
## after it as land, so each lies whole on the one below.
@export var set_layers: Array[StringName]
## The layer of the kinds that have one tile each (a row of `plain.png`).
@export var plain_layer: StringName
## The layer each land kind is drawn on. A kind on a set layer also lies on every layer before it;
## every land kind lies on the first one.
@export var layer_of: Dictionary[DataEnums.Terrain, StringName]
## The row of `plain.png` of each kind on the plain layer.
@export var plain_row: Dictionary[DataEnums.Terrain, int]
## la-piedra: kin of the plain terrains (a group number above 0). Two plain terrains of the same kin
## meet with a hard edge, each counting the other's corners as its own (the rocky key's bedrock, cliff
## tops and drawn shingle); any other two keep the sand between them (the mangrove's hammock).
@export var plain_kin: Dictionary[DataEnums.Terrain, int] = {}
## The atlas source of each layer's own sheet, and of the sheet a layer uses where its cell has a
## shore (the sand layer has none: its sheet already holds the shore shapes).
@export var source_of: Dictionary[StringName, int]
@export var shore_source_of: Dictionary[StringName, int]
## Rows of a shore sheet per terrain: the tile is at (sand mask, stride x row + own mask).
@export var shore_row_stride: int
## Per layer, the corner mask whose tile the picks replace and how many picks there are (row 4 of
## the sheet). A layer with none has no entry.
@export var variant_mask: Dictionary[StringName, int]
@export var variant_count: Dictionary[StringName, int]
## Per layer whose picks replace more than one mask (art-terrain-polish D5), the masks in pick-row
## order: the picks of mask masks[i] are on row 4 + i. A layer with none uses `variant_mask`.
@export var variant_masks: Dictionary[StringName, PackedInt32Array]
## Per layer whose shore sheet holds more than one whole shore piece (art-terrain-polish D5), how
## many: a shore cell takes the block of 16 rows of one of them by its hash. A layer with none has one.
@export var shore_variants: Dictionary[StringName, int]
## Per layer, a weight for each pick (art-terrain-polish D4): a cell takes pick i with weight i
## over their sum, by its hash. A layer with no entry picks evenly.
@export var variant_weights: Dictionary[StringName, PackedInt32Array]
## Per `plain.png` row, how many full-tile variants follow its full tile (columns 16 and after).
## An inland whole tile takes the full tile or one of them; a row with none has no entry.
@export var plain_variants: Dictionary[int, int]
## art-rampas: the layers whose sheets hold the eight 45° slope pieces, and the first of their two
## rows. Piece k (0 to 3: the land corner NW, NE, SW, SE; 4 to 7: the water corner, same order) is
## at column k % 4, row slope_row + k / 4. A layer with none keeps its square corners.
@export var slope_layers: Array[StringName] = []
@export var slope_row: int
## monte-adentro: how the inside of some grounds is drawn, one entry a ground at most; a ground with
## none keeps its layer's full tile.
@export var inland: Array[InlandLook] = []
## monte-adentro: the trees, shrubs and low plants of each ground, the first look that takes a cell
## keeping it.
@export var growth: Array[GrowthLook] = []
## The depth-mask step of each water kind: deep, shallows and brackish all differ.
@export var depth_steps: Dictionary[DataEnums.Terrain, int]
## What a land cell with no water beside it holds in the depth mask (its sea is never seen).
@export var land_step: int


static func standard() -> TerrainArtData:
	return load(STANDARD_PATH) as TerrainArtData


## The inland look of `kind`, or null.
func inland_of(kind: DataEnums.Terrain) -> InlandLook:
	for look: InlandLook in inland:
		if look.terrain == kind:
			return look
	return null


## The sheet that stands before a body on a tile of `source`: an inland look's front, else `sheet`, the
## tile's own.
func front_sheet(source: int, sheet: Texture2D) -> Texture2D:
	for look: InlandLook in inland:
		if look.source == source and look.front != null:
			return look.front
	return sheet
