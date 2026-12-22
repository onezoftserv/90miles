class_name GrowthLook
extends Resource
## monte-adentro (art-pass "Trees and plants on the ground"): one kind of growth standing on a ground:
## which pieces, how often and how much room it needs. GrowthRule picks the cells; GrowthView draws
## them. Drawing only: nothing here blocks, hides or feeds anybody.

@export var terrain: DataEnums.Terrain = DataEnums.Terrain.SCRUB
## The source in growth_tiles.tres and the pieces (columns of its one row); a piece listed twice comes
## up twice as often.
@export var source: int = 0
@export var picks: PackedInt32Array = PackedInt32Array()
## One piece at most in each block of this many cells, at a cell of the block picked by its hash that
## never touches the next block's east or south edge; (1, 1) lets every cell hold one.
@export var block: Vector2i = Vector2i.ONE
## The share of the blocks that hold one.
@export_range(0.0, 1.0) var share: float = 0.5
## A tall piece covers what stands behind it: it keeps clear of everything the island was drawn with.
@export var tall: bool = false
