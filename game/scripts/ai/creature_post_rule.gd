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
## The terrains its cell may be.
@export var terrain: Array[DataEnums.Terrain] = []
## Least walked distance in tiles from the landing.
@export var min_landing_tiles: int = 6
## Least Chebyshev distance in tiles to anything else that stands on the island.
@export var clear_tiles: int = 2
