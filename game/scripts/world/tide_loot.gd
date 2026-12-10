class_name TideLoot
extends Resource
## One thing the low-tide chamber's cache may hold (mareas "The low-tide chamber"): a row of
## game/resources/tide_tuning.tres.

# Holds this script until the engine's exit sweep reaches it: TideTuning's Array[TideLoot] would free it out of turn (leak at exit).
const SELF: Script = TideLoot

## The item laid beside the cache when it is rolled.
@export var item_id: StringName = &""
## Units laid.
@export var count: int = 1
## Its weight among the rows in each roll.
@export var weight: float = 1.0
