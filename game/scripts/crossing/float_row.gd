class_name FloatRow
extends Resource
## relleno-de-goma: one thing that keeps a player afloat while it is the item in their hand (an inner
## tube slung across the chest): a row of game/resources/floats.tres, read by Flotador.

# Holds this script until the engine's exit sweep reaches it (FloatTable's typed array default).
const SELF: Script = FloatRow

## The item, worn while it is the one in the player's hand.
@export var item_id: StringName = &""
## The wearer's own speed in water is multiplied by this (below 1: slower).
@export var swim_speed_factor: float = 1.0
## The energy a swimmer pays to keep up with the vessel at sea is multiplied by this.
@export var sea_drain_factor: float = 1.0
## The health a swimmer with no energy loses at sea is multiplied by this.
@export var drown_factor: float = 1.0
## The hold to climb aboard, and to pull the wearer aboard, is multiplied by this.
@export var board_hold_factor: float = 1.0
