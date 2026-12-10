class_name IslandGrowthData
extends Resource
## reef-growth: the growth table, `res://resources/island_growth.tres`: how a generated island
## changes along the journey. Rows of one chain are read by `from_stage`; a chain with no row, or a
## stage under its first row, is generated from its template alone.

@export var rows: Array[IslandGrowthRow] = []
