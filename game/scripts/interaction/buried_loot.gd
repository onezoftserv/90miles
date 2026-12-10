class_name BuriedLoot
extends Resource
## One thing a buried cache may hold (tool-verbs, island-generation "Buried caches"): a row of
## game/resources/buried_caches.tres.

## The item laid on the sand when it is rolled.
@export var item_id: StringName = &""
## Units laid.
@export var count: int = 1
## Its weight among the rows in each roll.
@export var weight: float = 1.0
