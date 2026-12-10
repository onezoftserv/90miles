class_name FloatTable
extends Resource
## relleno-de-goma: the things that keep a player afloat when worn, in game/resources/floats.tres.

const PATH: String = "res://resources/floats.tres"

@export var rows: Array[FloatRow] = []

static var _standard: FloatTable = null


## The shipped table.
static func standard() -> FloatTable:
	if _standard == null:
		_standard = load(PATH) as FloatTable
	return _standard


## The row of `item_id`, or null.
func row_for(item_id: StringName) -> FloatRow:
	if item_id.is_empty():
		return null
	for row: FloatRow in rows:
		if row != null and row.item_id == item_id:
			return row
	return null
