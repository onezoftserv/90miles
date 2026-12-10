class_name HeavyRow
extends Resource
## One heavy find (lo-pesao, player-movement "Heavy loads"): a row of game/resources/heavy_loads.tres.

## The item it is (its name and icon; it never goes in an inventory).
@export var item_id: StringName = &""
## Its weight in the roll of what lies on a reef.
@export var weight: float = 1.0
## How fast a lone player moves it, as a share of their own speed (rolling or dragging it).
@export_range(0.05, 1.0) var solo_speed_factor: float = 0.4
