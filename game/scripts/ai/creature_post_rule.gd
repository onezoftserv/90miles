class_name CreaturePostRule
extends Resource
## One creature that stands at a post on some islands (noisy-nests, perro-flaco): a row of
## game/resources/creature_posts.tres, read by CreaturePosts.

# Holds this script until the engine's exit sweep reaches it: CreaturePostTable's Array[CreaturePostRule] default would free it out of turn (leak at exit).
const SELF: Script = CreaturePostRule

## CreatureData id.
@export var creature_id: StringName = &""
## Chance that an island it may stand on has it.
@export_range(0.0, 1.0) var chance: float = 0.0
## The first island of the run (1-based) it may stand on.
@export var first_island_index: int = 2
## The terrains its cell may be. la-desembocadura: water nobody walks (brackish, deep) is offered only
## round a POI (`near_poi_id`): the cells of those kinds within `near_tiles`, at least
## `min_landing_tiles` (Chebyshev) from the landing.
@export var terrain: Array[DataEnums.Terrain] = []
## Least walked distance in tiles from the landing.
@export var min_landing_tiles: int = 6
## Least Chebyshev distance in tiles to anything else that stands on the island.
@export var clear_tiles: int = 2
## la-piedra (creatures-ai "Posts round a POI"): only on islands generated from these chains; empty
## means any island.
@export var chain_ids: Array[StringName] = []
## la-piedra: how many posts an island that has it gets (x = min, y = max), each clear of the others.
@export var count: Vector2i = Vector2i(1, 1)
## la-piedra: the posts stand within `near_tiles` (Chebyshev) of this POI's anchor; an island without
## it gets none. Empty means anywhere.
@export var near_poi_id: StringName = &""
@export var near_tiles: int = 0
