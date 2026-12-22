class_name IslandShapeRow
extends Resource
## reef-shapes: one shape family of a generated chain (`res://resources/island_shapes.tres`). A run
## deals a chain's families to its islands like cards, so the reefs of one run are of different
## kinds. A row changes how the painter's spine turns and scales the stage's own numbers, so one
## row serves every size of the growth table.

## The chain (ChainData id) this family belongs to.
@export var chain_id: StringName = &""
## The family's name (reports, tests and captures).
@export var id: StringName = &""
## cada-cayo-su-nombre: what the map calls an island of this family; empty keeps the chain's name.
@export var name_es: String = ""
@export var name_en: String = ""
## cada-cayo-su-nombre: what each player says once on landing on a standard island of this family (a
## variant has a line of its own); empty keeps the chain's. `{rumbo}` is the way to `landing_poi_id`.
@export_multiline var landing_line_es: String = ""
@export_multiline var landing_line_en: String = ""
## The standing POI the landing line points at; empty for the island's signature POI.
@export var landing_poi_id: StringName = &""
## How the spine turns: ChainData.ShapeTurns (one arc, a hook at one end, an S).
@export var turns: int = 0
## Total bend of the spine in degrees (min, max); for an S, of each of its two curves. (0, 0)
## keeps the stage's own bend.
@export var bend_degrees: Vector2i = Vector2i.ZERO
## The spine's length as a share of the grid's long side inside its margins (the seed moves it 6%
## either way). 0 keeps every number of the stage (its length, half-width and shortest spine).
@export var span: float = 0.0
## The land's half-width follows from the stage's land and the spine's length; this many tiles are
## taken off it (the painter's caps reach past the half-width).
@export var width_trim: int = 3
## The ramp stages (Journey.stage) the family is dealt at, first and last; (0, 0) is every stage.
@export var stages: Vector2i = Vector2i.ZERO
## Times the stage's shortest walks to the far end and between the two farthest zones (a shorter,
## fatter island has less to walk).
@export var walk_scale: float = 1.0
## The family may be turned a quarter where the grid is near enough square (a long bar is not).
@export var quarter: bool = true


## cada-cayo-su-nombre: the landing line in `locale`.
func landing_line(locale: String) -> String:
	return landing_line_en if locale.begins_with("en") and not landing_line_en.is_empty() else landing_line_es
