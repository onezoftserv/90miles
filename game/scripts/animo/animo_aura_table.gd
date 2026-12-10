class_name AnimoAuraTable
extends Resource
## animo-auras: every Ánimo aura of the game as data (res://resources/animo_auras.tres), and which
## of them the two old hard-coded sources carry: a living teammate and a lit fire. The numbers of
## those two are the survival tuning's own (company +2 a minute within 5 tiles; a fire only stops
## the night's drain), so nothing that was true before changes.

const PATH: String = "res://resources/animo_auras.tres"

@export var auras: Array[AnimoAura] = []
## The aura every living teammate carries.
@export var company_id: StringName = &""
## The aura of a lit fire whose recipe names none.
@export var fire_id: StringName = &""

@export_group("Places")
## A set piece with an aura stands on a free sand cell at least this much walking from the landing
## and this many tiles clear of everything else that stands on the island.
@export var place_min_walk_tiles: int
@export var place_clear_tiles: int

static var _standard: AnimoAuraTable


static func standard() -> AnimoAuraTable:
	if _standard == null:
		_standard = load(PATH) as AnimoAuraTable
	return _standard


## The aura `aura_id` names, or null.
func aura(aura_id: StringName) -> AnimoAura:
	if aura_id.is_empty():
		return null
	for row: AnimoAura in auras:
		if row != null and row.id == aura_id:
			return row
	return null
